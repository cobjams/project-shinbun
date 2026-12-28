extends Node
## PS1 RPG Maker AudioDirector autoload.
## Manages BGM playback with loop support, volume ramps, instant pitch-preserving tempo control,
## save/recall/restore, dynamic SFX voice pools, and RPG3.EXE pitch-table (0x8468C) scaling.

signal bgm_changed(bgm_id: int)
signal jingle_finished(jingle_id: int)
signal sfx_played(sfx_id: int, pitch_scale: float)
signal volume_settings_changed(music_vol: float, sfx_vol: float)

const AUDIO_SETTINGS_PATH: String = "user://audio_settings.json"
const BGM_BUS_NAME: String = "ShinbunBGM"
const SPU_BUS_NAME: String = "ShinbunSPU"
const SFX_WAV_TAIL_PAD_SAMPLES: int = 64
const SPU_PAN_VALUES: Array[float] = [-0.9, -0.6, -0.3, 0.0, 0.3, 0.6, 0.9]
const SpuBgmPlayerScript := preload("res://addons/shinbun_runtime/audio/SpuBgmPlayer.gd")
const DEFAULT_BGM_VOL_TABLE: Array[int] = [9, 19, 28, 38, 47, 57, 66, 76, 85, 95]
const DEFAULT_BGM_TEMPO_PCT: Array[int] = [
	5, 25, 40, 50, 60, 70, 75, 80, 85, 90, 100, 110, 120, 130, 140, 150, 160, 170, 180, 190, 200
]

@export_group("Audio Paths & Polyphony")
@export var bgm_dir: String = "res://audio/bgm"
@export var spu_bgm_dir: String = "res://audio/spu"
@export var prefer_spu_sequencer: bool = true
@export_range(12, 64, 1) var spu_polyphony: int = 36
@export var sfx_dir: String = "res://audio/sfx"
@export var sfx_pool_size: int = 8
@export var audio_enabled: bool = true
@export var base_bgm_volume_db: float = -4.0
@export var base_sfx_volume_db: float = -12.0
@export_range(0.0, 1.0, 0.1) var music_volume: float = 1.0
@export_range(0.0, 1.0, 0.1) var sfx_volume: float = 1.0

@export_group("BGM Transitions")
@export var bgm_fade_out_sec: float = 0.35
@export var bgm_resume_fade_in_sec: float = 0.45
@export var menu_resume_fade_in_sec: float = 0.25
@export var menu_bgm_volume_scale: float = 0.45
@export var menu_duck_fade_sec: float = 0.15
@export var jingle_fade_out_sec: float = 0.15
@export var jingle_resume_gap_sec: float = 0.25
@export var jingle_enabled: bool = true
@export var bgm_pitch_shift_fft_size: AudioEffectPitchShift.FFTSize = AudioEffectPitchShift.FFT_SIZE_1024
@export_range(4, 32, 1) var bgm_pitch_shift_oversampling: int = 8

@export_group("PSX SPU Pitch & Volume Tables")
@export var pitch_table_semitones: PackedFloat32Array = PackedFloat32Array([
	-17.0, -16.0, -14.0, -12.0, -10.0, -9.0, -7.0, -5.0, -4.0, -2.0,
	0.0, 2.0, 3.0, 5.0, 7.0, 8.0, 10.0, 12.0, 14.0, 0.0, 19.0, 0.0, 0.0, 0.0
])
@export var bgm_tempo_pct_table: PackedInt32Array = PackedInt32Array([
	5, 25, 40, 50, 60, 70, 75, 80, 85, 90, 100, 110, 120, 130, 140, 150, 160, 170, 180, 190, 200
])
@export var sfx_min_pitch: Dictionary = {}
@export var bgm_loop_offsets: Dictionary = {}

var _bgm_player: AudioStreamPlayer
var _spu_player: Node = null
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_rr_idx: int = 0
var _stream_cache: Dictionary = {}
var _spu_bank_cache: Dictionary = {}
var _spu_active: bool = false
var _spu_bus_idx: int = -1
var _spu_pan_bus_names: Array[String] = []
var _vol_tween: Tween
var _fade_tween: Tween
var _menu_duck_tween: Tween = null
var _bgm_fade_scalar: float = 1.0
var _menu_duck_scalar: float = 1.0
var _bgm_transition_gen: int = 0
var _fade_mode: String = ""
var _active_stream_bgm_id: int = 0
var _pending_transition_bgm_id: int = 0
var _pending_map_bgm_id: int = 0
var _bgm_bus_idx: int = -1
var _bgm_pitch_effect_idx: int = -1
var _bgm_pitch_effect: AudioEffectPitchShift = null
var current_bgm_id: int = 0
var saved_bgm_id: int = 0
var saved_bgm_position: float = 0.0
var saved_bgm_volume: float = 1.0
var saved_bgm_rate: float = 1.0
var saved_bgm_pitch_scale: float = 1.0
var current_bgm_volume: float = 1.0
var current_bgm_rate: float = 1.0
var current_bgm_pitch_scale: float = 1.0
var current_reverb: Dictionary = {"type": 0, "depth": 0}
var _playing_jingle_id: int = 0
var _pending_bgm_after_jingle: int = 0
var _pending_bgm_resume_state: Dictionary = {}
var _menu_pause_depth: int = 0
var _menu_paused_state: Dictionary = {}
var _battle_paused_state: Dictionary = {}
var _tracked_bgm_pos: float = 0.0


func _ensure_bgm_bus() -> void:
	if (
		_bgm_bus_idx >= 0
		and _bgm_bus_idx < AudioServer.bus_count
		and AudioServer.get_bus_name(_bgm_bus_idx) == BGM_BUS_NAME
		and _bgm_pitch_effect != null
		and _bgm_pitch_effect_idx >= 0
		and _bgm_pitch_effect_idx < AudioServer.get_bus_effect_count(_bgm_bus_idx)
		and _spu_bus_idx >= 0
		and _spu_bus_idx < AudioServer.bus_count
		and AudioServer.get_bus_name(_spu_bus_idx) == SPU_BUS_NAME
		and _spu_pan_bus_names.size() == SPU_PAN_VALUES.size()
	):
		return
	_bgm_bus_idx = AudioServer.get_bus_index(BGM_BUS_NAME)
	if _bgm_bus_idx < 0:
		_bgm_bus_idx = AudioServer.bus_count
		AudioServer.add_bus(_bgm_bus_idx)
		AudioServer.set_bus_name(_bgm_bus_idx, BGM_BUS_NAME)
		AudioServer.set_bus_send(_bgm_bus_idx, "Master")
	var eff_count := AudioServer.get_bus_effect_count(_bgm_bus_idx)
	_bgm_pitch_effect_idx = -1
	_bgm_pitch_effect = null
	for i in range(eff_count):
		var eff := AudioServer.get_bus_effect(_bgm_bus_idx, i)
		if eff is AudioEffectPitchShift:
			_bgm_pitch_effect_idx = i
			_bgm_pitch_effect = eff as AudioEffectPitchShift
			break
	if _bgm_pitch_effect == null:
		_bgm_pitch_effect = AudioEffectPitchShift.new()
		# Default to FFT_SIZE_1024: avoids a Godot 4.x PitchShift bounds-check bug
		# that rejects larger FFT sizes (2048/4096) and outputs silence, while keeping latency low.
		_bgm_pitch_effect.fft_size = bgm_pitch_shift_fft_size
		_bgm_pitch_effect.oversampling = clampi(bgm_pitch_shift_oversampling, 4, 32)
		_bgm_pitch_effect.pitch_scale = 1.0
		AudioServer.add_bus_effect(_bgm_bus_idx, _bgm_pitch_effect)
		_bgm_pitch_effect_idx = AudioServer.get_bus_effect_count(_bgm_bus_idx) - 1
		AudioServer.set_bus_effect_enabled(_bgm_bus_idx, _bgm_pitch_effect_idx, false)

	_spu_bus_idx = AudioServer.get_bus_index(SPU_BUS_NAME)
	if _spu_bus_idx < 0:
		_spu_bus_idx = AudioServer.bus_count
		AudioServer.add_bus(_spu_bus_idx)
		AudioServer.set_bus_name(_spu_bus_idx, SPU_BUS_NAME)
		AudioServer.set_bus_send(_spu_bus_idx, BGM_BUS_NAME)
	if _spu_pan_bus_names.size() != SPU_PAN_VALUES.size():
		_spu_pan_bus_names.clear()
		for i in range(SPU_PAN_VALUES.size()):
			var bname := "ShinbunBGMPan%d" % i
			var pidx := AudioServer.get_bus_index(bname)
			if pidx < 0:
				pidx = AudioServer.bus_count
				AudioServer.add_bus(pidx)
				AudioServer.set_bus_name(pidx, bname)
				AudioServer.set_bus_send(pidx, SPU_BUS_NAME)
			if not is_zero_approx(SPU_PAN_VALUES[i]):
				var has_pan := false
				for ei in range(AudioServer.get_bus_effect_count(pidx)):
					var pe := AudioServer.get_bus_effect(pidx, ei)
					if pe is AudioEffectPanner:
						(pe as AudioEffectPanner).pan = SPU_PAN_VALUES[i]
						has_pan = true
						break
				if not has_pan:
					var pan_eff := AudioEffectPanner.new()
					pan_eff.pan = SPU_PAN_VALUES[i]
					AudioServer.add_bus_effect(pidx, pan_eff)
			_spu_pan_bus_names.append(bname)


func _ready() -> void:
	load_audio_settings()
	_ensure_bgm_bus()
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	_bgm_player.bus = BGM_BUS_NAME
	add_child(_bgm_player)
	_bgm_player.finished.connect(_on_bgm_finished)

	_spu_player = SpuBgmPlayerScript.new()
	_spu_player.name = "SpuBgmPlayer"
	add_child(_spu_player)
	_spu_player.call("configure", _spu_pan_bus_names, clampi(spu_polyphony, 12, 64))

	for i in range(maxi(1, sfx_pool_size)):
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer_%d" % i
		add_child(player)
		_sfx_players.append(player)


func _exit_tree() -> void:
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	_kill_fade_tween()
	_kill_menu_duck_tween()
	if _bgm_bus_idx >= 0 and _bgm_bus_idx < AudioServer.bus_count and _bgm_pitch_effect_idx >= 0 and _bgm_pitch_effect_idx < AudioServer.get_bus_effect_count(_bgm_bus_idx):
		AudioServer.set_bus_effect_enabled(_bgm_bus_idx, _bgm_pitch_effect_idx, false)
	_fade_mode = ""
	_spu_active = false
	_active_stream_bgm_id = 0
	_pending_transition_bgm_id = 0
	_pending_map_bgm_id = 0
	if _spu_player != null and is_instance_valid(_spu_player):
		_spu_player.call("stop")
	_spu_player = null
	if _bgm_player != null:
		_bgm_player.stop()
		_bgm_player.stream = null
	_bgm_player = null
	for sp in _sfx_players:
		if sp != null:
			sp.stop()
			sp.stream = null
	_stream_cache.clear()
	_spu_bank_cache.clear()


func _kill_fade_tween() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null
	_fade_mode = ""
	_pending_transition_bgm_id = 0


func set_pending_map_bgm(bgm_id: int) -> void:
	_pending_map_bgm_id = maxi(0, bgm_id)


func clear_pending_map_bgm() -> void:
	_pending_map_bgm_id = 0


func commit_pending_map_bgm() -> void:
	var target := _pending_map_bgm_id
	_pending_map_bgm_id = 0
	if target > 0:
		play_bgm(target)


func _kill_menu_duck_tween() -> void:
	if _menu_duck_tween != null and _menu_duck_tween.is_valid():
		_menu_duck_tween.kill()
	_menu_duck_tween = null


func _set_menu_duck_scalar(val: float) -> void:
	_menu_duck_scalar = clampf(val, 0.0, 1.0)
	_apply_bgm_props()


func _tween_menu_duck(target: float) -> void:
	_kill_menu_duck_tween()
	var tgt := clampf(target, 0.0, 1.0)
	if menu_duck_fade_sec > 0.01 and DisplayServer.get_name() != "headless" and is_inside_tree():
		_menu_duck_tween = create_tween()
		_menu_duck_tween.set_trans(Tween.TRANS_SINE)
		_menu_duck_tween.set_ease(Tween.EASE_OUT)
		_menu_duck_tween.tween_method(_set_menu_duck_scalar, _menu_duck_scalar, tgt, menu_duck_fade_sec)
		return
	_set_menu_duck_scalar(tgt)


func load_audio_settings() -> void:
	if not FileAccess.file_exists(AUDIO_SETTINGS_PATH):
		return
	var sf := FileAccess.open(AUDIO_SETTINGS_PATH, FileAccess.READ)
	if sf == null:
		return
	var parsed: Variant = JSON.parse_string(sf.get_as_text())
	sf.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var cfg := parsed as Dictionary
	if cfg.has("audio_enabled"):
		audio_enabled = bool(cfg["audio_enabled"])
	if cfg.has("music_volume"):
		music_volume = clampf(float(cfg["music_volume"]), 0.0, 1.0)
	if cfg.has("sfx_volume"):
		sfx_volume = clampf(float(cfg["sfx_volume"]), 0.0, 1.0)


func save_audio_settings() -> void:
	var sf := FileAccess.open(AUDIO_SETTINGS_PATH, FileAccess.WRITE)
	if sf == null:
		return
	sf.store_string(JSON.stringify({
		"audio_enabled": audio_enabled,
		"music_volume": snappedf(clampf(music_volume, 0.0, 1.0), 0.01),
		"sfx_volume": snappedf(clampf(sfx_volume, 0.0, 1.0), 0.01),
	}))
	sf.close()


func set_music_volume(val: float, persist: bool = true) -> void:
	music_volume = snappedf(clampf(val, 0.0, 1.0), 0.01)
	_apply_bgm_props()
	if persist:
		save_audio_settings()
	volume_settings_changed.emit(music_volume, sfx_volume)


func set_sfx_volume(val: float, persist: bool = true) -> void:
	sfx_volume = snappedf(clampf(val, 0.0, 1.0), 0.01)
	if persist:
		save_audio_settings()
	volume_settings_changed.emit(music_volume, sfx_volume)


func adjust_music_volume(delta: float, persist: bool = true) -> void:
	set_music_volume(music_volume + delta, persist)


func adjust_sfx_volume(delta: float, persist: bool = true) -> void:
	set_sfx_volume(sfx_volume + delta, persist)


func _set_fade_scalar(val: float) -> void:
	_bgm_fade_scalar = val
	_apply_bgm_props()


func _is_bgm_output_playing() -> bool:
	if _spu_active and _spu_player != null and is_instance_valid(_spu_player):
		return bool(_spu_player.call("is_playing"))
	return _bgm_player != null and _bgm_player.playing


func _is_bgm_output_paused() -> bool:
	if _spu_active and _spu_player != null and is_instance_valid(_spu_player):
		return bool(_spu_player.call("is_paused"))
	return _bgm_player != null and _bgm_player.stream_paused


func _get_active_fade_db() -> float:
	if _spu_active and _spu_bus_idx >= 0 and _spu_bus_idx < AudioServer.bus_count:
		return AudioServer.get_bus_volume_db(_spu_bus_idx)
	if _bgm_player != null:
		return _bgm_player.volume_db
	return -80.0


func _set_player_fade_linear(lin: float) -> void:
	var target_db := -80.0 if lin <= 0.001 else base_bgm_volume_db + linear_to_db(lin)
	if _spu_active and _spu_bus_idx >= 0 and _spu_bus_idx < AudioServer.bus_count:
		AudioServer.set_bus_volume_db(_spu_bus_idx, target_db)
		return
	if _bgm_player == null:
		return
	_bgm_player.volume_db = target_db


func _clear_active_jingle() -> int:
	var prev := _playing_jingle_id
	_playing_jingle_id = 0
	if prev > 0:
		jingle_finished.emit(prev)
	return prev


func is_jingle_playing() -> bool:
	return _playing_jingle_id > 0


func await_jingle_finished() -> void:
	if _playing_jingle_id <= 0 or not audio_enabled or DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	await jingle_finished


func _tween_fade_in(fade_in_sec: float, my_gen: int, from_scalar: float = 0.0) -> void:
	_kill_fade_tween()
	if _bgm_transition_gen != my_gen or _bgm_player == null:
		return
	var start_s := clampf(from_scalar, 0.0, 1.0)
	if fade_in_sec > 0.01 and DisplayServer.get_name() != "headless" and is_inside_tree():
		_fade_mode = "in"
		_bgm_fade_scalar = start_s
		_apply_bgm_props()
		_fade_tween = create_tween()
		_fade_tween.set_trans(Tween.TRANS_SINE)
		_fade_tween.set_ease(Tween.EASE_OUT)
		_fade_tween.tween_method(func(val: float) -> void:
			if _bgm_transition_gen != my_gen:
				return
			_set_fade_scalar(val), start_s, 1.0, fade_in_sec)
		_fade_tween.finished.connect(func() -> void:
			if _bgm_transition_gen == my_gen and _fade_mode == "in":
				_fade_mode = "", CONNECT_ONE_SHOT)
		return
	_fade_mode = ""
	_bgm_fade_scalar = 1.0
	_apply_bgm_props()


func _start_bgm_player(stream: AudioStream, start_pos: float = 0.0, fade_in_sec: float = 0.0, my_gen: int = -1, spu_bank: Resource = null) -> void:
	if not audio_enabled or DisplayServer.get_name() == "headless":
		return
	var gen := _bgm_transition_gen if my_gen < 0 else my_gen
	if spu_bank != null and _spu_player != null and is_instance_valid(_spu_player):
		if _bgm_player != null:
			_bgm_player.stream_paused = false
			_bgm_player.stop()
		_spu_active = true
		if fade_in_sec > 0.01 and is_inside_tree():
			_bgm_fade_scalar = 0.0
		else:
			_bgm_fade_scalar = 1.0
		_apply_bgm_props()
		_spu_player.call("play_bank", spu_bank, maxf(0.0, start_pos), clampf(current_bgm_rate, 0.05, 4.0), clampf(current_bgm_pitch_scale, 0.1, 4.0))
		if fade_in_sec > 0.01 and is_inside_tree():
			_tween_fade_in(fade_in_sec, gen)
		return
	_spu_active = false
	if _spu_player != null and is_instance_valid(_spu_player):
		_spu_player.call("stop")
	if _bgm_player == null or stream == null:
		return
	_bgm_player.stream_paused = false
	var seek_pos := maxf(0.0, start_pos)
	var slen := stream.get_length()
	if slen > 0.05 and seek_pos >= slen - 0.02:
		seek_pos = 0.0
	if fade_in_sec > 0.01 and is_inside_tree():
		_bgm_fade_scalar = 0.0
		_apply_bgm_props()
	else:
		_bgm_fade_scalar = 1.0
		_apply_bgm_props()
	if seek_pos > 0.01:
		_bgm_player.play(seek_pos)
	else:
		_bgm_player.play()
	if fade_in_sec > 0.01 and is_inside_tree():
		_tween_fade_in(fade_in_sec, gen)


func _transition_to_stream(stream: AudioStream, fade_out_sec: float, play_if_enabled: bool, start_pos: float = 0.0, fade_in_sec: float = 0.0, target_bgm_id: int = 0, spu_bank: Resource = null) -> void:
	_kill_fade_tween()
	_bgm_transition_gen += 1
	var my_gen := _bgm_transition_gen
	var has_target := (stream != null or spu_bank != null)
	if _is_bgm_output_playing() and not _is_bgm_output_paused() and fade_out_sec > 0.01 and DisplayServer.get_name() != "headless" and is_inside_tree():
		var start_lin := clampf(db_to_linear(_get_active_fade_db() - base_bgm_volume_db), 0.0, 2.0)
		if start_lin > 0.002:
			_fade_mode = "out"
			_pending_transition_bgm_id = target_bgm_id if play_if_enabled else 0
			_fade_tween = create_tween()
			_fade_tween.set_trans(Tween.TRANS_SINE)
			_fade_tween.set_ease(Tween.EASE_IN)
			_fade_tween.tween_method(_set_player_fade_linear, start_lin, 0.0, fade_out_sec)
			_fade_tween.finished.connect(func() -> void:
				if _bgm_transition_gen != my_gen or not is_instance_valid(_bgm_player):
					return
				_fade_mode = ""
				_pending_transition_bgm_id = 0
				if _spu_player != null and is_instance_valid(_spu_player):
					_spu_player.call("stop")
				_spu_active = (play_if_enabled and spu_bank != null)
				_bgm_player.stream_paused = false
				_bgm_player.stop()
				_bgm_fade_scalar = 1.0
				_bgm_player.stream = null if spu_bank != null else stream
				_active_stream_bgm_id = target_bgm_id if (play_if_enabled and has_target) else 0
				_apply_bgm_props()
				if play_if_enabled:
					_start_bgm_player(stream, start_pos, fade_in_sec, my_gen, spu_bank), CONNECT_ONE_SHOT)
			return
	_fade_mode = ""
	_pending_transition_bgm_id = 0
	if _spu_player != null and is_instance_valid(_spu_player):
		_spu_player.call("stop")
	_spu_active = (play_if_enabled and spu_bank != null)
	if _bgm_player != null:
		_bgm_player.stream_paused = false
		_bgm_player.stop()
		_bgm_player.stream = null if spu_bank != null else stream
	_active_stream_bgm_id = target_bgm_id if (play_if_enabled and (has_target or DisplayServer.get_name() == "headless")) else 0
	_bgm_fade_scalar = 1.0
	_apply_bgm_props()
	if play_if_enabled:
		if spu_bank != null and DisplayServer.get_name() == "headless" and _spu_player != null and is_instance_valid(_spu_player):
			_spu_player.call("play_bank", spu_bank, maxf(0.0, start_pos), clampf(current_bgm_rate, 0.05, 4.0), clampf(current_bgm_pitch_scale, 0.1, 4.0))
		else:
			_start_bgm_player(stream, start_pos, fade_in_sec, my_gen, spu_bank)


func _finish_post_jingle_transition(finished_jingle: int, resume_st: Dictionary, next_id: int) -> void:
	if not resume_st.is_empty():
		if jingle_resume_gap_sec > 0.01 and DisplayServer.get_name() != "headless" and is_inside_tree():
			_bgm_transition_gen += 1
			var my_gen := _bgm_transition_gen
			await get_tree().create_timer(jingle_resume_gap_sec).timeout
			if _bgm_transition_gen != my_gen or _playing_jingle_id > 0 or not audio_enabled:
				return
		_resume_bgm_state(resume_st, 0.0, bgm_resume_fade_in_sec)
		return
	if audio_enabled and next_id > 0:
		if finished_jingle == 3 or finished_jingle == 4:
			play_bgm(next_id, false, 0.0, true)
			return
		if jingle_resume_gap_sec > 0.01 and DisplayServer.get_name() != "headless" and is_inside_tree():
			_bgm_transition_gen += 1
			var my_gen := _bgm_transition_gen
			await get_tree().create_timer(jingle_resume_gap_sec).timeout
			if _bgm_transition_gen != my_gen or _playing_jingle_id > 0 or not audio_enabled:
				return
		var next_st := {
			"bgm_id": next_id,
			"position": 0.0,
			"volume": 1.0,
			"rate": 1.0,
			"pitch_scale": 1.0,
		}
		_resume_bgm_state(next_st, 0.0, bgm_resume_fade_in_sec)


func _on_bgm_finished() -> void:
	if _playing_jingle_id > 0:
		var finished_jingle := _clear_active_jingle()
		var resume_st := _pending_bgm_resume_state.duplicate()
		_pending_bgm_resume_state.clear()
		var next_id := _pending_bgm_after_jingle
		_pending_bgm_after_jingle = 0
		_finish_post_jingle_transition(finished_jingle, resume_st, next_id)
		return
	if audio_enabled and current_bgm_id > 0 and _bgm_player != null and _bgm_player.stream != null:
		if DisplayServer.get_name() != "headless":
			_bgm_player.play()


func set_audio_enabled(enabled: bool) -> void:
	audio_enabled = enabled
	save_audio_settings()
	if not audio_enabled:
		if current_bgm_id > 0:
			_tracked_bgm_pos = get_current_bgm_position()
		_clear_active_jingle()
		_pending_bgm_after_jingle = 0
		_pending_bgm_resume_state.clear()
		_kill_fade_tween()
		_bgm_transition_gen += 1
		_bgm_fade_scalar = 1.0
		_spu_active = false
		_active_stream_bgm_id = 0
		if _spu_player != null and is_instance_valid(_spu_player):
			_spu_player.call("stop")
		if _bgm_player != null:
			_bgm_player.stream_paused = false
			_bgm_player.stop()
	elif current_bgm_id > 0 and _playing_jingle_id <= 0:
		_resume_bgm_state({
			"bgm_id": current_bgm_id,
			"position": _tracked_bgm_pos,
			"volume": current_bgm_volume,
			"rate": current_bgm_rate,
			"pitch_scale": current_bgm_pitch_scale,
		}, 0.0, menu_resume_fade_in_sec)


func apply_audio_config(cfg: Dictionary) -> bool:
	if cfg.is_empty():
		return false
	if cfg.has("pitch_table_semitones"):
		var raw_tbl: Variant = cfg["pitch_table_semitones"]
		if typeof(raw_tbl) == TYPE_ARRAY:
			var converted := PackedFloat32Array()
			for val in raw_tbl:
				converted.append(float(val))
			if not converted.is_empty():
				pitch_table_semitones = converted
	if cfg.has("sfx_min_pitch") and typeof(cfg["sfx_min_pitch"]) == TYPE_DICTIONARY:
		sfx_min_pitch.clear()
		var raw_min: Dictionary = cfg["sfx_min_pitch"]
		for k in raw_min.keys():
			sfx_min_pitch[int(k)] = int(raw_min[k])
	elif cfg.has("sfx_samples") and typeof(cfg["sfx_samples"]) == TYPE_ARRAY:
		sfx_min_pitch.clear()
		for entry in cfg["sfx_samples"]:
			if typeof(entry) == TYPE_DICTIONARY and entry.has("sfx_id"):
				sfx_min_pitch[int(entry["sfx_id"])] = int(entry.get("min_pitch", 0))
	if cfg.has("bgm_loop_offsets") and typeof(cfg["bgm_loop_offsets"]) == TYPE_DICTIONARY:
		bgm_loop_offsets.clear()
		var raw_loops: Dictionary = cfg["bgm_loop_offsets"]
		for k in raw_loops.keys():
			bgm_loop_offsets[int(k)] = float(raw_loops[k])
	elif cfg.has("bgm_tracks") and typeof(cfg["bgm_tracks"]) == TYPE_ARRAY:
		bgm_loop_offsets.clear()
		for tr in cfg["bgm_tracks"]:
			if typeof(tr) == TYPE_DICTIONARY and tr.has("bgm_id") and tr.get("loop_start_sec", null) != null:
				bgm_loop_offsets[int(tr["bgm_id"])] = float(tr["loop_start_sec"])
	return true


func load_audio_manifest(res_path: String = "res://audio/manifest.json") -> bool:
	if not FileAccess.file_exists(res_path):
		return false
	var file := FileAccess.open(res_path, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	return apply_audio_config(parsed as Dictionary)


func is_bgm_playing() -> bool:
	return current_bgm_id > 0 or _playing_jingle_id > 0 or _is_bgm_output_playing()


func get_current_bgm_position() -> float:
	if _spu_active and _spu_player != null and is_instance_valid(_spu_player) and bool(_spu_player.call("is_playing")):
		var spos := float(_spu_player.call("get_playback_position"))
		var slen_spu := float(_spu_player.call("get_track_length"))
		if slen_spu > 0.05:
			return clampf(spos, 0.0, slen_spu - 0.02)
		return maxf(0.0, spos)
	if _bgm_player != null and _bgm_player.stream != null and (_bgm_player.playing or _bgm_player.stream_paused):
		var pos := _bgm_player.get_playback_position()
		var slen := _bgm_player.stream.get_length()
		if slen > 0.05:
			return clampf(pos, 0.0, slen - 0.02)
		return maxf(0.0, pos)
	return maxf(0.0, _tracked_bgm_pos)


func _load_spu_bank(bgm_id: int) -> Resource:
	if not prefer_spu_sequencer or bgm_id <= 0:
		return null
	if _spu_bank_cache.has(bgm_id):
		return _spu_bank_cache[bgm_id] as Resource
	var path := "%s/bgm_%02d.tres" % [spu_bgm_dir, bgm_id]
	if ResourceLoader.exists(path):
		var loaded := ResourceLoader.load(path)
		if loaded is Resource and loaded.get("pcm_b64") != null:
			_spu_bank_cache[bgm_id] = loaded
			return loaded
	return null


func _capture_current_bgm_state() -> Dictionary:
	if current_bgm_id <= 0:
		return {}
	return {
		"bgm_id": current_bgm_id,
		"position": get_current_bgm_position(),
		"volume": current_bgm_volume,
		"rate": current_bgm_rate,
		"pitch_scale": current_bgm_pitch_scale,
	}


func _load_bgm_stream(bgm_id: int) -> AudioStream:
	var path := "%s/bgm_%02d.ogg" % [bgm_dir, bgm_id]
	var stream := _load_stream(path)
	if stream != null and stream is AudioStreamOggVorbis:
		var ogg := stream as AudioStreamOggVorbis
		ogg.loop = true
		var loop_off := float(bgm_loop_offsets.get(bgm_id, 0.0))
		var stream_len := ogg.get_length()
		if loop_off > 0.0 and (stream_len <= 0.0 or loop_off < stream_len - 0.05):
			ogg.loop_offset = loop_off
		else:
			ogg.loop_offset = 0.0
	return stream


func _resume_bgm_state(state: Dictionary, fade_out_sec: float = 0.0, fade_in_sec: float = 0.0) -> void:
	if state.is_empty():
		return
	var target_id := int(state.get("bgm_id", 0))
	if target_id <= 0:
		return
	_pending_map_bgm_id = 0
	_clear_active_jingle()
	_pending_bgm_after_jingle = 0
	_pending_bgm_resume_state.clear()
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	var pos := maxf(0.0, float(state.get("position", 0.0)))
	current_bgm_volume = clampf(float(state.get("volume", 1.0)), 0.0, 2.0)
	current_bgm_rate = clampf(float(state.get("rate", 1.0)), 0.05, 4.0)
	current_bgm_pitch_scale = clampf(float(state.get("pitch_scale", 1.0)), 0.1, 4.0)
	_tracked_bgm_pos = pos
	current_bgm_id = target_id
	bgm_changed.emit(target_id)
	if not audio_enabled:
		_transition_to_stream(null, 0.0, false, 0.0, 0.0, 0)
		return
	var spu_bank := _load_spu_bank(target_id)
	var stream: AudioStream = null if spu_bank != null else _load_bgm_stream(target_id)
	_transition_to_stream(stream, fade_out_sec, true, pos, fade_in_sec, target_id, spu_bank)


func pause_bgm_for_menu() -> void:
	_menu_pause_depth += 1
	if _menu_pause_depth == 1:
		_tween_menu_duck(clampf(menu_bgm_volume_scale, 0.0, 1.0))


func resume_bgm_from_menu() -> void:
	if _menu_pause_depth <= 0:
		return
	_menu_pause_depth -= 1
	if _menu_pause_depth == 0:
		_tween_menu_duck(1.0)


func clear_menu_bgm_pause() -> void:
	_menu_pause_depth = 0
	_menu_paused_state.clear()
	_kill_menu_duck_tween()
	_menu_duck_scalar = 1.0
	_apply_bgm_props()


func save_bgm() -> void:
	if current_bgm_id > 0:
		saved_bgm_id = current_bgm_id
		saved_bgm_position = get_current_bgm_position()
		saved_bgm_volume = current_bgm_volume
		saved_bgm_rate = current_bgm_rate
		saved_bgm_pitch_scale = current_bgm_pitch_scale


func recall_bgm(fade_sec: float = -1.0) -> void:
	_pending_map_bgm_id = 0
	var out_dur := bgm_fade_out_sec if fade_sec < 0.0 else fade_sec
	var recall_st: Dictionary = {}
	if saved_bgm_id > 0:
		recall_st = {
			"bgm_id": saved_bgm_id,
			"position": saved_bgm_position,
			"volume": saved_bgm_volume,
			"rate": saved_bgm_rate,
			"pitch_scale": saved_bgm_pitch_scale,
		}
	else:
		var map_info: Dictionary = GameRegistry.map_directory.get(GameRegistry.current_map_id, {})
		var target_id := int(map_info.get("bgm_id", 0))
		if target_id > 0:
			recall_st = {
				"bgm_id": target_id,
				"position": 0.0,
				"volume": 1.0,
				"rate": 1.0,
				"pitch_scale": 1.0,
			}
	if _playing_jingle_id > 0:
		if not recall_st.is_empty():
			_pending_bgm_resume_state = recall_st
			_pending_bgm_after_jingle = 0
		return
	if not recall_st.is_empty():
		_resume_bgm_state(recall_st, out_dur, bgm_resume_fade_in_sec)
	elif _is_bgm_output_playing():
		play_bgm(0, false, out_dur)


func restore_map_bgm() -> void:
	_pending_map_bgm_id = 0
	var map_info: Dictionary = GameRegistry.map_directory.get(GameRegistry.current_map_id, {})
	var map_bgm_id := int(map_info.get("bgm_id", 0))
	if map_bgm_id > 0:
		play_bgm(map_bgm_id)


func push_battle_bgm_state() -> void:
	var st := _capture_current_bgm_state()
	if st.is_empty() and not _menu_paused_state.is_empty():
		st = _menu_paused_state.duplicate()
	if st.is_empty() and not _pending_bgm_resume_state.is_empty():
		st = _pending_bgm_resume_state.duplicate()
	_battle_paused_state = st
	if not st.is_empty():
		saved_bgm_id = int(st.get("bgm_id", 0))
		saved_bgm_position = float(st.get("position", 0.0))
		saved_bgm_volume = float(st.get("volume", 1.0))
		saved_bgm_rate = float(st.get("rate", 1.0))
		saved_bgm_pitch_scale = float(st.get("pitch_scale", 1.0))
	if _is_bgm_output_playing():
		_kill_fade_tween()
		_bgm_transition_gen += 1
		_bgm_fade_scalar = 1.0
		if _spu_active and _spu_player != null and is_instance_valid(_spu_player):
			_spu_player.call("set_paused", true)
		elif _bgm_player != null:
			_bgm_player.stream_paused = true


func push_battle_bgm(battle_bgm_id: int) -> void:
	if battle_bgm_id > 0:
		push_battle_bgm_state()
		play_bgm(battle_bgm_id, false, bgm_fade_out_sec, true)


func pop_battle_bgm() -> void:
	var st := _battle_paused_state.duplicate()
	_battle_paused_state.clear()
	if st.is_empty():
		if saved_bgm_id > 0:
			st = {
				"bgm_id": saved_bgm_id,
				"position": saved_bgm_position,
				"volume": saved_bgm_volume,
				"rate": saved_bgm_rate,
				"pitch_scale": saved_bgm_pitch_scale,
			}
		else:
			var map_info: Dictionary = GameRegistry.map_directory.get(GameRegistry.current_map_id, {})
			var target_id := int(map_info.get("bgm_id", 0))
			if target_id > 0:
				st = {
					"bgm_id": target_id,
					"position": 0.0,
					"volume": 1.0,
					"rate": 1.0,
					"pitch_scale": 1.0,
				}
	if _playing_jingle_id > 0:
		if not st.is_empty():
			_pending_bgm_resume_state = st
			_pending_bgm_after_jingle = 0
		return
	if not st.is_empty():
		_resume_bgm_state(st, bgm_fade_out_sec, bgm_resume_fade_in_sec)
	else:
		recall_bgm(bgm_fade_out_sec)


func discard_battle_bgm() -> void:
	_pending_map_bgm_id = 0
	saved_bgm_id = 0
	saved_bgm_position = 0.0
	saved_bgm_volume = 1.0
	saved_bgm_rate = 1.0
	saved_bgm_pitch_scale = 1.0
	_battle_paused_state.clear()
	_menu_paused_state.clear()
	_menu_pause_depth = 0
	_clear_active_jingle()
	_pending_bgm_after_jingle = 0
	_pending_bgm_resume_state.clear()
	_tracked_bgm_pos = 0.0
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	_kill_fade_tween()
	_kill_menu_duck_tween()
	_menu_duck_scalar = 1.0
	_bgm_transition_gen += 1
	_bgm_fade_scalar = 1.0
	_spu_active = false
	_active_stream_bgm_id = 0
	if _spu_player != null and is_instance_valid(_spu_player):
		_spu_player.call("stop")
	if _bgm_player != null:
		_bgm_player.stream_paused = false
		_bgm_player.stop()
	current_bgm_id = 0
	current_bgm_volume = 1.0
	current_bgm_rate = 1.0
	current_bgm_pitch_scale = 1.0
	_apply_bgm_props()
	bgm_changed.emit(0)


func get_persisted_audio_state() -> Dictionary:
	return {
		"current_bgm_id": current_bgm_id,
		"saved_bgm_id": saved_bgm_id,
		"saved_bgm_position": saved_bgm_position,
		"saved_bgm_volume": saved_bgm_volume,
		"saved_bgm_rate": saved_bgm_rate,
		"saved_bgm_pitch_scale": saved_bgm_pitch_scale,
		"current_bgm_volume": current_bgm_volume,
		"current_bgm_rate": current_bgm_rate,
		"current_bgm_pitch_scale": current_bgm_pitch_scale,
		"current_reverb": current_reverb.duplicate(),
	}


func restore_persisted_audio_state(state: Dictionary) -> void:
	if state.is_empty():
		return
	_pending_map_bgm_id = 0
	clear_menu_bgm_pause()
	_battle_paused_state.clear()
	var target_bgm := int(state.get("current_bgm_id", 0))
	if target_bgm > 0:
		play_bgm(target_bgm, false, 0.0, true)
	else:
		_clear_active_jingle()
		_pending_bgm_after_jingle = 0
		_kill_fade_tween()
		_bgm_transition_gen += 1
		_bgm_fade_scalar = 1.0
		_spu_active = false
		_active_stream_bgm_id = 0
		if _vol_tween != null and _vol_tween.is_valid():
			_vol_tween.kill()
		if _spu_player != null and is_instance_valid(_spu_player):
			_spu_player.call("stop")
		if _bgm_player != null:
			_bgm_player.stream_paused = false
			_bgm_player.stop()
		current_bgm_id = 0
		bgm_changed.emit(0)
	saved_bgm_id = int(state.get("saved_bgm_id", 0))
	saved_bgm_position = maxf(0.0, float(state.get("saved_bgm_position", 0.0)))
	saved_bgm_volume = clampf(float(state.get("saved_bgm_volume", 1.0)), 0.0, 2.0)
	saved_bgm_rate = clampf(float(state.get("saved_bgm_rate", 1.0)), 0.05, 4.0)
	saved_bgm_pitch_scale = clampf(float(state.get("saved_bgm_pitch_scale", 1.0)), 0.1, 4.0)
	current_bgm_volume = clampf(float(state.get("current_bgm_volume", 1.0)), 0.0, 2.0)
	current_bgm_rate = clampf(float(state.get("current_bgm_rate", 1.0)), 0.05, 4.0)
	current_bgm_pitch_scale = clampf(float(state.get("current_bgm_pitch_scale", 1.0)), 0.1, 4.0)
	var rev_var: Variant = state.get("current_reverb", {})
	if typeof(rev_var) == TYPE_DICTIONARY:
		var rd := rev_var as Dictionary
		current_reverb = {
			"type": int(rd.get("type", 0)),
			"depth": int(rd.get("depth", 0)),
		}
	_apply_bgm_props()


func play_jingle(jingle_id: int, next_bgm_id: int = -1, prev_fade_sec: float = -1.0, resume_current_after: bool = false) -> bool:
	if not audio_enabled or not jingle_enabled or jingle_id <= 0:
		return false
	var path := "%s/jingle_%02d.ogg" % [bgm_dir, jingle_id]
	var stream := _load_stream(path)
	if stream == null:
		return false
	if stream is AudioStreamOggVorbis:
		var ogg := stream as AudioStreamOggVorbis
		ogg.loop = false
		ogg.loop_offset = 0.0
	var prev_state: Dictionary = _capture_current_bgm_state() if resume_current_after else {}
	_pending_map_bgm_id = 0
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	if _playing_jingle_id > 0:
		_clear_active_jingle()
	current_bgm_volume = 1.0
	current_bgm_rate = 1.0
	current_bgm_pitch_scale = 1.0
	current_bgm_id = 0
	_playing_jingle_id = jingle_id
	if not prev_state.is_empty():
		_pending_bgm_after_jingle = 0
		_pending_bgm_resume_state = prev_state
	else:
		_pending_bgm_after_jingle = next_bgm_id if next_bgm_id > 0 else 0
		_pending_bgm_resume_state.clear()
	var out_dur := jingle_fade_out_sec if prev_fade_sec < 0.0 else prev_fade_sec
	_transition_to_stream(stream, out_dur, true, 0.0, 0.0, 0)
	return true


func play_bgm(bgm_id: int, preserve_if_zero: bool = false, fade_sec: float = -1.0, interrupt_jingle: bool = false) -> void:
	if bgm_id > 0 and _playing_jingle_id > 0 and not interrupt_jingle:
		_pending_map_bgm_id = 0
		_pending_bgm_after_jingle = bgm_id
		_pending_bgm_resume_state.clear()
		return
	var out_dur := bgm_fade_out_sec if fade_sec < 0.0 else fade_sec
	if bgm_id <= 0:
		if preserve_if_zero:
			return
		_pending_map_bgm_id = 0
		_clear_active_jingle()
		_pending_bgm_after_jingle = 0
		_pending_bgm_resume_state.clear()
		save_bgm()
		_menu_paused_state.clear()
		_tracked_bgm_pos = 0.0
		if _vol_tween != null and _vol_tween.is_valid():
			_vol_tween.kill()
		current_bgm_id = 0
		bgm_changed.emit(0)
		_transition_to_stream(null, out_dur, false, 0.0, 0.0, 0)
		return
	_pending_map_bgm_id = 0
	_clear_active_jingle()
	_pending_bgm_after_jingle = 0
	_pending_bgm_resume_state.clear()
	_menu_paused_state.clear()
	# RPG3.EXE 0x8003BB8C: if the requested BGM is already playing, leave playback,
	# volume, and tempo completely uninterrupted.
	if _is_bgm_output_playing() and not _is_bgm_output_paused() and _active_stream_bgm_id == bgm_id:
		if _fade_mode == "out":
			var cur_lin := clampf(db_to_linear(_get_active_fade_db() - base_bgm_volume_db), 0.0, 2.0)
			var denom := maxf(0.001, current_bgm_volume * _menu_duck_scalar * clampf(music_volume, 0.0, 1.0))
			var cur_scalar := clampf(cur_lin / denom, 0.0, 1.0)
			_kill_fade_tween()
			_bgm_transition_gen += 1
			current_bgm_id = bgm_id
			if cur_scalar < 0.99:
				_tween_fade_in(bgm_resume_fade_in_sec * (1.0 - cur_scalar), _bgm_transition_gen, cur_scalar)
			else:
				_bgm_fade_scalar = 1.0
				_apply_bgm_props()
		else:
			current_bgm_id = bgm_id
		return
	if _fade_mode == "out" and _pending_transition_bgm_id == bgm_id and current_bgm_id == bgm_id:
		return
	if DisplayServer.get_name() == "headless" and audio_enabled and current_bgm_id == bgm_id and _active_stream_bgm_id == bgm_id:
		return
	if current_bgm_id > 0 and current_bgm_id != bgm_id:
		save_bgm()
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	current_bgm_volume = 1.0
	current_bgm_rate = 1.0
	current_bgm_pitch_scale = 1.0
	_tracked_bgm_pos = 0.0
	current_bgm_id = bgm_id
	bgm_changed.emit(bgm_id)
	if not audio_enabled:
		_transition_to_stream(null, 0.0, false, 0.0, 0.0, 0)
		return
	var spu_bank := _load_spu_bank(bgm_id)
	var stream: AudioStream = null if spu_bank != null else _load_bgm_stream(bgm_id)
	_transition_to_stream(stream, out_dur, true, 0.0, 0.0, bgm_id, spu_bank)


func fade_out_bgm(duration_sec: float = 1.0) -> void:
	_pending_map_bgm_id = 0
	_clear_active_jingle()
	_pending_bgm_after_jingle = 0
	_pending_bgm_resume_state.clear()
	_menu_paused_state.clear()
	_tracked_bgm_pos = 0.0
	_kill_fade_tween()
	_bgm_transition_gen += 1
	_bgm_fade_scalar = 1.0
	if not _is_bgm_output_playing():
		if _spu_player != null and is_instance_valid(_spu_player):
			_spu_player.call("stop")
		if _bgm_player != null:
			_bgm_player.stream_paused = false
			_bgm_player.stop()
		_spu_active = false
		_active_stream_bgm_id = 0
		current_bgm_id = 0
		current_bgm_volume = 1.0
		current_bgm_rate = 1.0
		current_bgm_pitch_scale = 1.0
		_apply_bgm_props()
		bgm_changed.emit(0)
		return
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	if duration_sec <= 0.01 or DisplayServer.get_name() == "headless" or not is_inside_tree():
		if _spu_player != null and is_instance_valid(_spu_player):
			_spu_player.call("stop")
		if _bgm_player != null:
			_bgm_player.stream_paused = false
			_bgm_player.stop()
		_spu_active = false
		_active_stream_bgm_id = 0
		current_bgm_id = 0
		current_bgm_volume = 1.0
		current_bgm_rate = 1.0
		current_bgm_pitch_scale = 1.0
		_apply_bgm_props()
		bgm_changed.emit(0)
		return
	_vol_tween = create_tween()
	_vol_tween.set_trans(Tween.TRANS_SINE)
	_vol_tween.set_ease(Tween.EASE_IN)
	_vol_tween.tween_method(_set_bgm_vol_scalar, current_bgm_volume, 0.0, duration_sec)
	await _vol_tween.finished
	if _spu_player != null and is_instance_valid(_spu_player):
		_spu_player.call("stop")
	if is_instance_valid(_bgm_player):
		_bgm_player.stream_paused = false
		_bgm_player.stop()
	_spu_active = false
	_active_stream_bgm_id = 0
	current_bgm_id = 0
	current_bgm_volume = 1.0
	current_bgm_rate = 1.0
	current_bgm_pitch_scale = 1.0
	_bgm_fade_scalar = 1.0
	_apply_bgm_props()
	bgm_changed.emit(0)


func set_bgm_volume_level(level_index: int, ramp_sec: float = 40.0 / 60.0) -> void:
	if _pending_map_bgm_id > 0:
		commit_pending_map_bgm()
	var target := 1.0
	if level_index < 10:
		var idx := clampi(level_index, 0, DEFAULT_BGM_VOL_TABLE.size() - 1)
		target = float(DEFAULT_BGM_VOL_TABLE[idx]) / 95.0
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	var eff_ramp := ramp_sec
	if EventDirector.ps1_command_pacing_enabled:
		eff_ramp *= maxf(0.0, EventDirector.event_timing_scale)
	if ScreenFX.is_pre_fade_intro() or DisplayServer.get_name() == "headless" or eff_ramp <= 0.01 or not is_inside_tree():
		current_bgm_volume = target
		_apply_bgm_props()
		return
	_vol_tween = create_tween()
	_vol_tween.tween_method(_set_bgm_vol_scalar, current_bgm_volume, target, eff_ramp)
	await _vol_tween.finished


func _set_bgm_vol_scalar(val: float) -> void:
	current_bgm_volume = val
	_apply_bgm_props()


func _set_bgm_tempo_rate(target_rate: float) -> void:
	if _pending_map_bgm_id > 0:
		commit_pending_map_bgm()
	current_bgm_rate = clampf(target_rate, 0.05, 4.0)
	if _fade_mode == "out" and _pending_transition_bgm_id > 0:
		return
	_apply_bgm_props()


func get_bgm_tempo_pct(tempo_index: int) -> int:
	var use_export := bgm_tempo_pct_table.size() > 0
	var count := bgm_tempo_pct_table.size() if use_export else DEFAULT_BGM_TEMPO_PCT.size()
	# RPG3.EXE 0x8003BED8 / 0x8001A3B0: out-of-range indices fall back to count / 2 (index 10 = PS1 step 11 = 100%).
	var idx := tempo_index if (tempo_index >= 0 and tempo_index < count) else (count >> 1)
	var pct := int(bgm_tempo_pct_table[idx]) if use_export else int(DEFAULT_BGM_TEMPO_PCT[idx])
	return maxi(1, pct)


func set_bgm_tempo_index(tempo_index: int) -> void:
	_set_bgm_tempo_rate(float(get_bgm_tempo_pct(tempo_index)) / 100.0)


func set_bgm_tempo_step(step_1_based: int) -> void:
	set_bgm_tempo_index(step_1_based - 1)


func set_bgm_reverb(reverb_type: int, reverb_depth: int) -> void:
	current_reverb = {"type": reverb_type, "depth": reverb_depth}


func set_bgm_pitch_scale(scale: float) -> void:
	current_bgm_pitch_scale = clampf(scale, 0.1, 4.0)
	_apply_bgm_props()


func set_bgm_pitch_semitones(semitones: float) -> void:
	set_bgm_pitch_scale(pow(2.0, semitones / 12.0))


func adjust_bgm_speed(delta: int) -> void:
	_set_bgm_tempo_rate(clampf(1.0 - float(delta) * 0.02, 0.5, 1.8))


func play_sfx(sfx_id: int, param: int = 10) -> void:
	if not audio_enabled or sfx_id <= 0 or sfx_volume <= 0.001:
		return
	var id_clamp := clampi(sfx_id, 1, 78)
	var min_p := int(sfx_min_pitch.get(id_clamp, 0))
	var p_idx := clampi(param, min_p, maxi(min_p, pitch_table_semitones.size() - 1))
	var semitones := 0.0
	if p_idx >= 0 and p_idx < pitch_table_semitones.size():
		semitones = float(pitch_table_semitones[p_idx])
	var pitch_scale := clampf(pow(2.0, semitones / 12.0), 0.125, 4.0)
	var path := "%s/sfx_%03d.wav" % [sfx_dir, id_clamp]
	var stream := _load_stream(path)
	if stream == null:
		return
	var chosen: AudioStreamPlayer = null
	for player in _sfx_players:
		if not player.playing:
			chosen = player
			break
	if chosen == null:
		chosen = _sfx_players[_sfx_rr_idx % _sfx_players.size()]
		_sfx_rr_idx = (_sfx_rr_idx + 1) % _sfx_players.size()
		chosen.stop()
	chosen.stream = stream
	chosen.pitch_scale = pitch_scale
	chosen.volume_db = base_sfx_volume_db + linear_to_db(clampf(sfx_volume, 0.001, 1.0))
	if DisplayServer.get_name() != "headless":
		chosen.play()
	sfx_played.emit(sfx_id, pitch_scale)


func _apply_bgm_props() -> void:
	if _bgm_player == null or _fade_mode == "out":
		return
	var scalar := current_bgm_volume * _bgm_fade_scalar * _menu_duck_scalar * clampf(music_volume, 0.0, 1.0)
	var target_db := -80.0 if scalar <= 0.001 else base_bgm_volume_db + linear_to_db(scalar)
	var rate := clampf(current_bgm_rate, 0.05, 4.0)
	var target_pitch := clampf(current_bgm_pitch_scale, 0.1, 4.0)
	_ensure_bgm_bus()
	if _spu_active and _spu_player != null and is_instance_valid(_spu_player):
		if _spu_bus_idx >= 0 and _spu_bus_idx < AudioServer.bus_count:
			AudioServer.set_bus_volume_db(_spu_bus_idx, target_db)
		_spu_player.call("set_tempo_scale", rate)
		_spu_player.call("set_pitch_scale", target_pitch)
		if _bgm_bus_idx >= 0 and _bgm_pitch_effect_idx >= 0:
			AudioServer.set_bus_effect_enabled(_bgm_bus_idx, _bgm_pitch_effect_idx, false)
		return
	_bgm_player.volume_db = target_db
	_bgm_player.pitch_scale = rate
	if _bgm_player.bus != BGM_BUS_NAME:
		_bgm_player.bus = BGM_BUS_NAME
	if _bgm_pitch_effect != null and _bgm_bus_idx >= 0 and _bgm_pitch_effect_idx >= 0:
		var raw_shift := target_pitch / rate
		var eff_shift := clampf(raw_shift if is_finite(raw_shift) else 1.0, 0.01, 24.0)
		var need_shift := not is_equal_approx(eff_shift, 1.0)
		_bgm_pitch_effect.pitch_scale = eff_shift
		AudioServer.set_bus_effect_enabled(_bgm_bus_idx, _bgm_pitch_effect_idx, need_shift)


func _load_wav_from_disk(res_path: String) -> AudioStreamWAV:
	if not FileAccess.file_exists(res_path):
		return null
	var bytes := FileAccess.get_file_as_bytes(res_path)
	if bytes.size() < 44:
		return null
	if bytes.slice(0, 4).get_string_from_ascii() != "RIFF" or bytes.slice(8, 12).get_string_from_ascii() != "WAVE":
		return null
	var offset := 12
	var audio_format := 0
	var channels := 0
	var sample_rate := 0
	var bits_per_sample := 0
	var pcm_data := PackedByteArray()
	var total := bytes.size()
	while offset + 8 <= total:
		var chunk_id := bytes.slice(offset, offset + 4).get_string_from_ascii()
		var chunk_size := bytes.decode_u32(offset + 4)
		var body_start := offset + 8
		var body_end := body_start + chunk_size
		if body_end > total:
			break
		if chunk_id == "fmt " and chunk_size >= 16:
			audio_format = bytes.decode_u16(body_start)
			channels = bytes.decode_u16(body_start + 2)
			sample_rate = bytes.decode_u32(body_start + 4)
			bits_per_sample = bytes.decode_u16(body_start + 14)
		elif chunk_id == "data":
			pcm_data = bytes.slice(body_start, body_end)
		offset = body_end + (chunk_size & 1)
	if audio_format != 1 or (channels != 1 and channels != 2) or sample_rate <= 0:
		return null
	if bits_per_sample != 8 and bits_per_sample != 16:
		return null
	if pcm_data.is_empty():
		return null
	var bytes_per_frame := channels * (bits_per_sample >> 3)
	var pad_bytes := SFX_WAV_TAIL_PAD_SAMPLES * bytes_per_frame
	var needs_pad := pcm_data.size() < pad_bytes
	if not needs_pad:
		var tail_start := pcm_data.size() - pad_bytes
		for bi in range(tail_start, pcm_data.size()):
			if pcm_data[bi] != 0:
				needs_pad = true
				break
	if needs_pad:
		var pad := PackedByteArray()
		pad.resize(pad_bytes)
		pcm_data.append_array(pad)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS if bits_per_sample == 16 else AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = sample_rate
	wav.stereo = (channels == 2)
	wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	wav.data = pcm_data
	return wav


func _load_stream(res_path: String) -> AudioStream:
	if _stream_cache.has(res_path):
		return _stream_cache[res_path]
	# Prefer raw .ogg/.wav bytes on disk over ResourceLoader so regenerated audio
	# cannot be shadowed by a stale .godot/imported/ cache.
	if res_path.ends_with(".ogg") and FileAccess.file_exists(res_path):
		var bytes := FileAccess.get_file_as_bytes(res_path)
		if not bytes.is_empty():
			var ogg := AudioStreamOggVorbis.load_from_buffer(bytes)
			if ogg != null:
				_stream_cache[res_path] = ogg
				return ogg
	if res_path.ends_with(".wav"):
		var wav := _load_wav_from_disk(res_path)
		if wav != null:
			_stream_cache[res_path] = wav
			return wav
	if ResourceLoader.exists(res_path):
		var loaded := ResourceLoader.load(res_path)
		if loaded is AudioStream:
			_stream_cache[res_path] = loaded
			return loaded
	return null
