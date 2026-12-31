@tool
extends Node
## Real-time polyphonic PS1 SPU wavetable BGM sequencer.
## Drives pooled AudioStreamPlayer voices directly from SpuBgmBank PCM loops and
## hardware-accurate ADSR envelopes so tempo changes never alter pitch or rely on
## FFT time-stretching.

const SPU_SAMPLE_RATE: float = 44100.0
const SPU_MAX_PITCH_STEP: float = 16383.0 / 4096.0
const BASE_VOICE_GAIN: float = 0.42 * 0.70710678
const ATTACK_PRESTEP_SAMPLES: float = 0.008 * SPU_SAMPLE_RATE
const MIN_SEEK_HOLD_SEC: float = 0.1
const MIN_LINEAR_GAIN: float = 0.0001
const ENV_RELEASE_CUTOFF: float = 16.0
const MAX_FRAME_DELTA: float = 0.05
# Extra guard frames appended after loop_end / sample end to avoid a Godot 4
# AudioStreamWAV resampler overread (SIGSEGV on Android Scudo guard pages).
const WAV_TAIL_PAD_SAMPLES: int = 64

var _pan_buses: Array[String] = []
var _voices: Array[Dictionary] = []
var _allow_headless_playback: bool = false

var _playing: bool = false
var _paused: bool = false
var _bank: Resource = null
var _bank_streams_cache: Dictionary = {}
var _streams: Dictionary = {}
var _vag_meta: Dictionary = {}
var _programs: Dictionary = {}
var _events: Array = []
var _adsr_cache: Dictionary = {}

var _duration_sec: float = 0.0
var _loop_start_sec: float = -1.0
var _loop_end_sec: float = -1.0
var _norm_gain: float = 1.0
var _tempo_rate: float = 1.0
var _global_pitch_scale: float = 1.0
var _seq_time: float = 0.0
var _event_idx: int = 0
var _voice_serial: int = 0


func configure(pan_buses: Array[String], max_voices: int = 36) -> void:
	_pan_buses = pan_buses.duplicate()
	if _pan_buses.is_empty():
		_pan_buses.append("Master")
	for v in _voices:
		var old_pl: AudioStreamPlayer = v.get("player")
		if old_pl != null and is_instance_valid(old_pl):
			old_pl.stop()
			old_pl.queue_free()
	_voices.clear()
	var count := maxi(1, max_voices)
	for i in range(count):
		var pl := AudioStreamPlayer.new()
		pl.name = "SPUVoice_%02d" % i
		pl.bus = _pan_buses[0]
		add_child(pl)
		_voices.append(_make_voice_state(pl))


func _make_voice_state(pl: AudioStreamPlayer) -> Dictionary:
	return {
		"player": pl,
		"active": false,
		"serial": 0,
		"has_loop": false,
		"note": 60,
		"center": 60,
		"shift": 0,
		"pbmin": 0,
		"pbmax": 0,
		"base_pitch_step": 1.0,
		"gain": 0.0,
		"remaining_hold": 0.0,
		"elapsed_song_sec": 0.0,
		"bend_events": [],
		"bend_idx": 0,
		"phase": 3,
		"env_vol": 0.0,
		"adsr": {},
	}


func _exit_tree() -> void:
	stop()
	for v in _voices:
		var pl: AudioStreamPlayer = v.get("player")
		if pl != null and is_instance_valid(pl):
			pl.stream = null
	_voices.clear()
	_streams.clear()
	_bank_streams_cache.clear()
	_vag_meta.clear()
	_adsr_cache.clear()


func _build_padded_wav(raw_pcm: PackedByteArray, off_bytes: int, len_samps: int, is_loop: bool, ls_in: int, le_in: int) -> AudioStreamWAV:
	var base := raw_pcm.slice(off_bytes, off_bytes + len_samps * 2)
	var pad := PackedByteArray()
	pad.resize(WAV_TAIL_PAD_SAMPLES * 2)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = int(SPU_SAMPLE_RATE)
	wav.stereo = false
	if is_loop and len_samps >= 2:
		var ls := clampi(ls_in, 0, len_samps - 2)
		var le := clampi(le_in, ls + 1, len_samps)
		var span := le - ls
		for k in range(WAV_TAIL_PAD_SAMPLES):
			var src_i := ls + (k % span)
			pad[k * 2] = base[src_i * 2]
			pad[k * 2 + 1] = base[src_i * 2 + 1]
		base.append_array(pad)
		wav.data = base
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = ls
		wav.loop_end = le
	else:
		base.append_array(pad)
		wav.data = base
		wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	return wav


func play_bank(bank: Resource, start_pos: float = 0.0, tempo_rate: float = 1.0, pitch_scale: float = 1.0) -> void:
	stop()
	if bank == null:
		return
	_bank = bank
	_tempo_rate = clampf(tempo_rate, 0.05, 4.0)
	_global_pitch_scale = clampf(pitch_scale, 0.1, 4.0)
	_duration_sec = maxf(0.1, float(bank.get("duration_sec")))
	_loop_start_sec = float(bank.get("loop_start_sec"))
	_loop_end_sec = float(bank.get("loop_end_sec"))
	_norm_gain = clampf(float(bank.get("norm_gain")), 0.2, 2.0)
	_programs = bank.get("programs") as Dictionary
	_events = bank.get("events") as Array
	_vag_meta = bank.get("vags") as Dictionary
	var bank_key := bank.get_instance_id()
	if _bank_streams_cache.has(bank_key):
		_streams = _bank_streams_cache[bank_key] as Dictionary
	else:
		var built: Dictionary = {}
		var pcm_b64 := String(bank.get("pcm_b64"))
		if not pcm_b64.is_empty():
			var raw_pcm := Marshalls.base64_to_raw(pcm_b64)
			var total_bytes := raw_pcm.size()
			for vid_key in _vag_meta.keys():
				var meta_var: Variant = _vag_meta[vid_key]
				if typeof(meta_var) != TYPE_DICTIONARY:
					continue
				var meta := meta_var as Dictionary
				var off_bytes := int(meta.get("off", 0)) * 2
				var len_samps := int(meta.get("len", 0))
				var len_bytes := len_samps * 2
				if len_samps <= 0 or off_bytes < 0 or off_bytes + len_bytes > total_bytes:
					continue
				var is_loop := bool(meta.get("loop", false))
				built[str(vid_key)] = _build_padded_wav(
					raw_pcm,
					off_bytes,
					len_samps,
					is_loop,
					int(meta.get("ls", 0)),
					int(meta.get("le", len_samps))
				)
		_bank_streams_cache[bank_key] = built
		_streams = built

	var seek_t := maxf(0.0, start_pos)
	var span_end := _loop_end_sec if _loop_end_sec > 0.25 else _duration_sec
	if seek_t >= span_end:
		if _loop_end_sec > 0.25 and _loop_end_sec > maxf(0.0, _loop_start_sec):
			var lstart := maxf(0.0, _loop_start_sec)
			seek_t = lstart + fmod(seek_t - lstart, _loop_end_sec - lstart)
		else:
			seek_t = fmod(seek_t, _duration_sec)
	_seq_time = seek_t
	_event_idx = 0
	_paused = false
	_playing = true

	var ev_count := _events.size()
	while _event_idx < ev_count:
		var ev_var: Variant = _events[_event_idx]
		if typeof(ev_var) != TYPE_ARRAY:
			_event_idx += 1
			continue
		var ev := ev_var as Array
		if ev.size() < 9:
			_event_idx += 1
			continue
		var ev_t := float(ev[0])
		if ev_t > seek_t:
			break
		var ev_dur := float(ev[1])
		var rem_hold := (ev_t + ev_dur) - seek_t
		if rem_hold > MIN_SEEK_HOLD_SEC:
			_trigger_event(ev, seek_t - ev_t)
		_event_idx += 1


func stop() -> void:
	_playing = false
	_paused = false
	_seq_time = 0.0
	_event_idx = 0
	for v in _voices:
		_silence_voice(v)


func set_paused(paused: bool) -> void:
	if _paused == paused:
		return
	_paused = paused
	for v in _voices:
		if bool(v["active"]):
			var pl: AudioStreamPlayer = v["player"]
			if pl != null and is_instance_valid(pl):
				pl.stream_paused = _paused


func is_paused() -> bool:
	return _paused


func is_playing() -> bool:
	return _playing


func get_playback_position() -> float:
	return _seq_time


func get_track_length() -> float:
	if _loop_end_sec > 0.25:
		return _loop_end_sec
	return _duration_sec


func get_active_voice_count() -> int:
	var n := 0
	for v in _voices:
		if bool(v["active"]):
			n += 1
	return n


func set_tempo_scale(rate: float) -> void:
	# Tempo adjusts ONLY the sequencer clock; voice pitch_scale stays untouched.
	_tempo_rate = clampf(rate, 0.05, 4.0)


func set_pitch_scale(scale: float) -> void:
	var clamped := clampf(scale, 0.1, 4.0)
	if is_equal_approx(_global_pitch_scale, clamped):
		return
	_global_pitch_scale = clamped
	for v in _voices:
		if bool(v["active"]):
			var pl: AudioStreamPlayer = v["player"]
			if pl != null and is_instance_valid(pl):
				pl.pitch_scale = maxf(0.01, float(v["base_pitch_step"]) * _global_pitch_scale)


func _silence_voice(v: Dictionary) -> void:
	v["active"] = false
	v["phase"] = 3
	v["env_vol"] = 0.0
	v["bend_events"] = []
	v["bend_idx"] = 0
	var pl: AudioStreamPlayer = v.get("player")
	if pl != null and is_instance_valid(pl):
		pl.stream_paused = false
		pl.stop()
		pl.volume_db = -80.0


func _process(delta: float) -> void:
	if not _playing or _paused:
		return
	var dt := minf(maxf(0.0, delta), MAX_FRAME_DELTA)
	if dt <= 0.0:
		return
	step_simulation(dt)


func step_simulation(delta: float) -> void:
	if not _playing or _paused:
		return
	var dt := maxf(0.0, delta)
	var song_dt := dt * _tempo_rate
	var next_time := _seq_time + song_dt

	var has_loop_region := (_loop_end_sec > 0.25 and _loop_end_sec > maxf(0.0, _loop_start_sec))
	var wrap_end := _loop_end_sec if has_loop_region else _duration_sec
	var wrap_start := maxf(0.0, _loop_start_sec) if has_loop_region else 0.0

	if next_time >= wrap_end:
		# Trigger remaining events up to the wrap boundary first.
		_dispatch_events_until(wrap_end)
		var span := maxf(0.05, wrap_end - wrap_start)
		_seq_time = wrap_start + fmod(next_time - wrap_end, span)
		_event_idx = _find_event_index_at(wrap_start)
		_dispatch_events_until(_seq_time)
	else:
		_seq_time = next_time
		_dispatch_events_until(_seq_time)

	_update_voices(dt, song_dt)


func _find_event_index_at(song_time: float) -> int:
	var lo := 0
	var hi := _events.size()
	while lo < hi:
		var mid := (lo + hi) >> 1
		var ev_var: Variant = _events[mid]
		var ev_t := float((ev_var as Array)[0]) if typeof(ev_var) == TYPE_ARRAY and not (ev_var as Array).is_empty() else 0.0
		if ev_t < song_time:
			lo = mid + 1
		else:
			hi = mid
	return lo


func _dispatch_events_until(limit_time: float) -> void:
	var ev_count := _events.size()
	while _event_idx < ev_count:
		var ev_var: Variant = _events[_event_idx]
		if typeof(ev_var) != TYPE_ARRAY:
			_event_idx += 1
			continue
		var ev := ev_var as Array
		if ev.size() < 9:
			_event_idx += 1
			continue
		if float(ev[0]) > limit_time:
			break
		_trigger_event(ev, 0.0)
		_event_idx += 1


func _trigger_event(ev: Array, elapsed_offset: float) -> void:
	var ev_dur := float(ev[1])
	var note := int(ev[2])
	var vel := float(ev[3])
	var prog := int(ev[4])
	var ch_vol := float(ev[5])
	var ch_expr := float(ev[6])
	var ev_pan := float(ev[7])
	var bend_norm := float(ev[8])
	var bend_events: Array = []
	if ev.size() >= 10 and typeof(ev[9]) == TYPE_ARRAY:
		bend_events = ev[9] as Array

	var prog_var: Variant = _programs.get(str(prog), null)
	if typeof(prog_var) != TYPE_DICTIONARY:
		return
	var prog_dict := prog_var as Dictionary
	var pvol := float(prog_dict.get("vol", 127))
	var tones_var: Variant = prog_dict.get("tones", [])
	if typeof(tones_var) != TYPE_ARRAY:
		return
	var tones := tones_var as Array
	var skip_hw := (DisplayServer.get_name() == "headless" and not _allow_headless_playback)

	for raw_t in tones:
		if typeof(raw_t) != TYPE_DICTIONARY:
			continue
		var tone := raw_t as Dictionary
		if note < int(tone.get("min", 0)) or note > int(tone.get("max", 127)):
			continue
		var vid_key := str(int(tone.get("vag", 0)))
		var wav: AudioStreamWAV = _streams.get(vid_key, null) as AudioStreamWAV
		if wav == null:
			continue
		var meta_var: Variant = _vag_meta.get(vid_key, {})
		var has_loop := bool((meta_var as Dictionary).get("loop", false)) if typeof(meta_var) == TYPE_DICTIONARY else false
		var pbmin := int(tone.get("pbmin", 0))
		var pbmax := int(tone.get("pbmax", 0))
		var b_idx := 0
		var active_bend := bend_norm
		if elapsed_offset > 0.0 and not bend_events.is_empty():
			while b_idx < bend_events.size():
				var be: Array = bend_events[b_idx]
				if float(be[0]) <= elapsed_offset:
					active_bend = float(be[1])
					b_idx += 1
				else:
					break
		var bend_semi := active_bend * float(pbmax) if active_bend >= 0.0 else active_bend * float(pbmin)
		var center := int(tone.get("center", 60))
		var shift := int(tone.get("shift", 0))
		var pitch_step := psx_pitch_step(float(note), center, shift, bend_semi)
		var tvol := float(tone.get("vol", 127))
		var tpan := float(tone.get("pan", 64))
		var gain := (vel / 127.0) * (pvol / 127.0) * (tvol / 127.0) * (ch_vol / 127.0) * (ch_expr / 127.0) * BASE_VOICE_GAIN * _norm_gain
		if gain <= MIN_LINEAR_GAIN:
			continue
		var pan_val := clampf((ev_pan + tpan) * 0.5, 0.0, 127.0)
		var pan_bucket := clampi(int(round((pan_val / 127.0) * float(maxi(0, _pan_buses.size() - 1)))), 0, maxi(0, _pan_buses.size() - 1))
		var adsr1 := int(tone.get("adsr1", 0))
		var adsr2 := int(tone.get("adsr2", 0))
		var adsr := _get_adsr_params(adsr1, adsr2)

		var v := _allocate_voice()
		if v.is_empty():
			continue
		_voice_serial += 1
		v["active"] = true
		v["serial"] = _voice_serial
		v["has_loop"] = has_loop
		v["note"] = note
		v["center"] = center
		v["shift"] = shift
		v["pbmin"] = pbmin
		v["pbmax"] = pbmax
		v["base_pitch_step"] = pitch_step
		v["gain"] = gain
		v["remaining_hold"] = maxf(0.0, ev_dur - elapsed_offset)
		v["elapsed_song_sec"] = elapsed_offset
		v["bend_events"] = bend_events if (pbmin > 0 or pbmax > 0) else []
		v["bend_idx"] = b_idx
		v["adsr"] = adsr
		if elapsed_offset > 0.0:
			v["phase"] = 2
			v["env_vol"] = float(adsr["sustain_lvl"])
		else:
			v["phase"] = 0
			v["env_vol"] = 0.0
			_step_adsr(v, ATTACK_PRESTEP_SAMPLES)

		var pl: AudioStreamPlayer = v["player"]
		if pl != null and is_instance_valid(pl):
			pl.stop()
			pl.stream_paused = false
			pl.stream = wav
			pl.bus = _pan_buses[pan_bucket]
			pl.pitch_scale = maxf(0.01, pitch_step * _global_pitch_scale)
			var lin := gain * (float(v["env_vol"]) / 32767.0)
			pl.volume_db = -80.0 if lin <= MIN_LINEAR_GAIN else linear_to_db(lin)
			if not skip_hw:
				var seek_s := 0.0
				if elapsed_offset > 0.0 and has_loop:
					var loop_limit_s := maxf(0.0, float(maxi(1, wav.loop_end - 1)) / SPU_SAMPLE_RATE)
					if loop_limit_s > 0.05:
						seek_s = clampf(fmod(elapsed_offset * pitch_step, loop_limit_s), 0.0, loop_limit_s)
				pl.play(seek_s)


func _allocate_voice() -> Dictionary:
	if _voices.is_empty():
		return {}
	for v in _voices:
		if not bool(v["active"]):
			return v
	var best_rel: Dictionary = {}
	var best_rel_amp := INF
	for v in _voices:
		if int(v["phase"]) == 3:
			var amp := float(v["gain"]) * float(v["env_vol"])
			if amp < best_rel_amp:
				best_rel_amp = amp
				best_rel = v
	if not best_rel.is_empty():
		return best_rel
	var best_act: Dictionary = _voices[0]
	var best_serial := int(best_act["serial"])
	for v in _voices:
		if int(v["serial"]) < best_serial:
			best_serial = int(v["serial"])
			best_act = v
	return best_act


func _update_voices(dt: float, song_dt: float) -> void:
	var n_samps := dt * SPU_SAMPLE_RATE
	var skip_hw := (DisplayServer.get_name() == "headless" and not _allow_headless_playback)
	for v in _voices:
		if not bool(v["active"]):
			continue
		var pl: AudioStreamPlayer = v["player"]
		if not bool(v["has_loop"]) and not skip_hw and (pl == null or not is_instance_valid(pl) or not pl.playing):
			_silence_voice(v)
			continue
		v["elapsed_song_sec"] = float(v["elapsed_song_sec"]) + song_dt
		var bends: Array = v["bend_events"]
		var b_idx := int(v["bend_idx"])
		if b_idx < bends.size():
			var el := float(v["elapsed_song_sec"])
			var changed := false
			var b_norm := 0.0
			while b_idx < bends.size():
				var be: Array = bends[b_idx]
				if float(be[0]) <= el:
					b_norm = float(be[1])
					b_idx += 1
					changed = true
				else:
					break
			if changed:
				v["bend_idx"] = b_idx
				var b_semi := b_norm * float(v["pbmax"]) if b_norm >= 0.0 else b_norm * float(v["pbmin"])
				var new_step := psx_pitch_step(float(v["note"]), int(v["center"]), int(v["shift"]), b_semi)
				v["base_pitch_step"] = new_step
				if pl != null and is_instance_valid(pl):
					pl.pitch_scale = maxf(0.01, new_step * _global_pitch_scale)

		var rem_hold := float(v["remaining_hold"]) - song_dt
		v["remaining_hold"] = rem_hold
		if rem_hold <= 0.0 and int(v["phase"]) < 3:
			v["phase"] = 3

		_step_adsr(v, n_samps)
		var env_vol := float(v["env_vol"])
		if int(v["phase"]) == 3 and env_vol <= ENV_RELEASE_CUTOFF:
			_silence_voice(v)
			continue
		if pl != null and is_instance_valid(pl):
			var lin := float(v["gain"]) * (env_vol / 32767.0)
			pl.volume_db = -80.0 if lin <= MIN_LINEAR_GAIN else linear_to_db(lin)


static func psx_pitch_step(note: float, center: int, shift: int, bend_semitones: float = 0.0) -> float:
	var semis := clampf((note - float(center & 0xFF)) + float(shift & 0xFF) / 128.0 + bend_semitones, -60.0, 24.0)
	return minf(SPU_MAX_PITCH_STEP, pow(2.0, semis / 12.0))


static func _spu_rate_per_sample(rate: int, decreasing: bool) -> float:
	var shift := (rate >> 2) & 0x1F
	var base_step := 7 - (rate & 3)
	if decreasing:
		base_step = ~base_step
	if shift < 11:
		var step := base_step << maxi(0, 11 - shift)
		return float(step)
	var cycles := 1 << mini(20, shift - 11)
	return float(base_step) / float(cycles)


func _get_adsr_params(adsr1: int, adsr2: int) -> Dictionary:
	var key := (adsr1 << 16) | (adsr2 & 0xFFFF)
	if _adsr_cache.has(key):
		return _adsr_cache[key] as Dictionary
	var params: Dictionary
	if adsr1 == 0 and adsr2 == 0:
		params = {
			"simple": true,
			"atk_per_samp": 32767.0 / 176.0,
			"rel_per_samp": -32767.0 / (0.14 * SPU_SAMPLE_RATE),
			"sustain_lvl": 32767.0,
		}
	else:
		var atk_rate := (adsr1 >> 8) & 0x7F
		var dec_rate := ((adsr1 >> 4) & 0x0F) << 2
		var sus_lvl := float(mini(0x7FFF, ((adsr1 & 0x0F) + 1) * 0x0800))
		var sus_rate := (adsr2 >> 6) & 0x7F
		var sus_dec := bool(adsr2 & 0x4000)
		var rel_rate := (adsr2 & 0x001F) << 2
		params = {
			"simple": false,
			"atk_exp": bool(adsr1 & 0x8000),
			"atk_per_samp": _spu_rate_per_sample(atk_rate, false),
			"dec_rate": dec_rate,
			"dec_per_samp": _spu_rate_per_sample(dec_rate, true),
			"sustain_lvl": sus_lvl,
			"sus_exp": bool(adsr2 & 0x8000),
			"sus_dec": sus_dec,
			"sus_rate": sus_rate,
			"sus_per_samp": _spu_rate_per_sample(sus_rate, sus_dec),
			"rel_exp": bool(adsr2 & 0x0020),
			"rel_per_samp": _spu_rate_per_sample(rel_rate, true),
		}
	_adsr_cache[key] = params
	return params


func _step_adsr(v: Dictionary, total_samps: float) -> void:
	var adsr: Dictionary = v["adsr"]
	var vol := float(v["env_vol"])
	var phase := int(v["phase"])
	var rem := total_samps

	if bool(adsr.get("simple", false)):
		if phase == 0:
			vol += float(adsr["atk_per_samp"]) * rem
			if vol >= 32767.0:
				vol = 32767.0
				phase = 2
		elif phase == 3:
			vol = maxf(0.0, vol + float(adsr["rel_per_samp"]) * rem)
		v["env_vol"] = vol
		v["phase"] = phase
		return

	var sus_lvl := float(adsr["sustain_lvl"])
	var guard := 0
	while rem > 0.0 and guard < 4:
		guard += 1
		if phase == 0:
			var a_rate := float(adsr["atk_per_samp"])
			if a_rate <= 0.0:
				vol = 32767.0
				phase = 1
				continue
			var eff_rate := a_rate * 0.25 if (bool(adsr["atk_exp"]) and vol > 24576.0) else a_rate
			var needed := (32767.0 - vol) / eff_rate
			if needed <= rem:
				vol = 32767.0
				rem -= maxf(0.0, needed)
				phase = 1
			else:
				vol += eff_rate * rem
				rem = 0.0
		elif phase == 1:
			if int(adsr["dec_rate"]) >= 0x3C and vol <= sus_lvl:
				vol = sus_lvl
				phase = 2
				continue
			var d_rate := float(adsr["dec_per_samp"])
			if d_rate >= 0.0 or vol <= sus_lvl:
				vol = sus_lvl
				phase = 2
				continue
			var target := maxf(1.0, sus_lvl)
			var k := d_rate / 32768.0
			var new_vol := vol * exp(k * rem)
			if new_vol <= target:
				var used := log(target / maxf(1.0, vol)) / k
				vol = sus_lvl
				rem = maxf(0.0, rem - maxf(0.0, used))
				phase = 2
			else:
				vol = new_vol
				rem = 0.0
		elif phase == 2:
			if int(adsr["sus_rate"]) >= 0x7C:
				rem = 0.0
			else:
				var s_rate := float(adsr["sus_per_samp"])
				if bool(adsr["sus_exp"]):
					if bool(adsr["sus_dec"]):
						vol = maxf(0.0, vol * exp((s_rate / 32768.0) * rem))
					else:
						var eff_s := s_rate * 0.25 if vol > 24576.0 else s_rate
						vol = clampf(vol + eff_s * rem, 0.0, 32767.0)
				else:
					vol = clampf(vol + s_rate * rem, 0.0, 32767.0)
				rem = 0.0
		else:
			var r_rate := float(adsr["rel_per_samp"])
			if r_rate >= 0.0:
				vol = 0.0
			elif bool(adsr["rel_exp"]):
				vol = maxf(0.0, vol * exp((r_rate / 32768.0) * rem))
			else:
				vol = maxf(0.0, vol + r_rate * rem)
			rem = 0.0

	v["env_vol"] = clampf(vol, 0.0, 32767.0)
	v["phase"] = phase
