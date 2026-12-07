extends Node
## PS1 RPG Maker AudioDirector autoload.
## Manages BGM playback with loop support, volume/tempo ramps, save/recall/restore,
## dynamic SFX voice pools, and RPG3.EXE pitch-table (0x8468C) scaling.

signal bgm_changed(bgm_id: int)
signal sfx_played(sfx_id: int, pitch_scale: float)

const DEFAULT_BGM_VOL_TABLE: Array[int] = [9, 19, 28, 38, 47, 57, 66, 76, 85, 95]
const DEFAULT_BGM_TEMPO_PCT: Array[int] = [
	5, 25, 40, 50, 60, 70, 75, 80, 85, 90, 100, 110, 120, 130, 140, 150, 160, 170, 180, 190, 200
]

@export_group("Audio Paths & Polyphony")
@export var bgm_dir: String = "res://audio/bgm"
@export var sfx_dir: String = "res://audio/sfx"
@export var sfx_pool_size: int = 8
@export var audio_enabled: bool = true
@export var base_bgm_volume_db: float = -4.0

@export_group("BGM Transitions")
@export var bgm_fade_out_sec: float = 0.35
@export var jingle_fade_out_sec: float = 0.15
@export var jingle_enabled: bool = true

@export_group("PSX SPU Pitch & Volume Tables")
@export var pitch_table_semitones: PackedFloat32Array = PackedFloat32Array([
	-17.0, -16.0, -14.0, -12.0, -10.0, -9.0, -7.0, -5.0, -4.0, -2.0,
	0.0, 2.0, 3.0, 5.0, 7.0, 8.0, 10.0, 12.0, 14.0, 0.0, 19.0, 0.0, 0.0, 0.0
])
@export var sfx_min_pitch: Dictionary = {}
@export var bgm_loop_offsets: Dictionary = {}

var _bgm_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _stream_cache: Dictionary = {}
var _vol_tween: Tween
var _fade_tween: Tween
var _bgm_fade_scalar: float = 1.0
var _bgm_transition_gen: int = 0
var current_bgm_id: int = 0
var saved_bgm_id: int = 0
var saved_bgm_volume: float = 1.0
var current_bgm_volume: float = 1.0
var current_bgm_rate: float = 1.0
var current_reverb: Dictionary = {"type": 0, "depth": 0}
var _playing_jingle_id: int = 0
var _pending_bgm_after_jingle: int = 0


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	add_child(_bgm_player)
	_bgm_player.finished.connect(_on_bgm_finished)

	for i in range(maxi(1, sfx_pool_size)):
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer_%d" % i
		add_child(player)
		_sfx_players.append(player)


func _exit_tree() -> void:
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	_kill_fade_tween()
	if _bgm_player != null:
		_bgm_player.stop()
		_bgm_player.stream = null
	_bgm_player = null
	for sp in _sfx_players:
		if sp != null:
			sp.stop()
			sp.stream = null
	_stream_cache.clear()


func _kill_fade_tween() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null


func _set_fade_scalar(val: float) -> void:
	_bgm_fade_scalar = val
	_apply_bgm_props()


func _transition_to_stream(stream: AudioStream, fade_out_sec: float, play_if_enabled: bool) -> void:
	_kill_fade_tween()
	_bgm_transition_gen += 1
	var my_gen := _bgm_transition_gen
	if _bgm_player != null and _bgm_player.playing and fade_out_sec > 0.01 and DisplayServer.get_name() != "headless" and is_inside_tree():
		_fade_tween = create_tween()
		_fade_tween.tween_method(_set_fade_scalar, _bgm_fade_scalar, 0.0, fade_out_sec)
		_fade_tween.finished.connect(func() -> void:
			if _bgm_transition_gen != my_gen or not is_instance_valid(_bgm_player):
				return
			_bgm_player.stop()
			_bgm_fade_scalar = 1.0
			_bgm_player.stream = stream
			_apply_bgm_props()
			if play_if_enabled and audio_enabled and stream != null:
				_bgm_player.play(), CONNECT_ONE_SHOT)
		return
	if _bgm_player != null:
		_bgm_player.stop()
		_bgm_player.stream = stream
	_bgm_fade_scalar = 1.0
	_apply_bgm_props()
	if play_if_enabled and audio_enabled and stream != null and _bgm_player != null and DisplayServer.get_name() != "headless":
		_bgm_player.play()


func _on_bgm_finished() -> void:
	if _playing_jingle_id > 0:
		_playing_jingle_id = 0
		var next_id := _pending_bgm_after_jingle
		_pending_bgm_after_jingle = 0
		if audio_enabled and next_id > 0:
			play_bgm(next_id, false, 0.0)
		return
	if audio_enabled and current_bgm_id > 0 and _bgm_player != null and _bgm_player.stream != null:
		if DisplayServer.get_name() != "headless":
			_bgm_player.play()


func set_audio_enabled(enabled: bool) -> void:
	audio_enabled = enabled
	if not audio_enabled:
		_playing_jingle_id = 0
		_pending_bgm_after_jingle = 0
		_kill_fade_tween()
		_bgm_transition_gen += 1
		_bgm_fade_scalar = 1.0
		if _bgm_player != null:
			_bgm_player.stop()
	elif current_bgm_id > 0:
		var resume_id := current_bgm_id
		current_bgm_id = 0
		play_bgm(resume_id, false, 0.0)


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
	return current_bgm_id > 0 or _playing_jingle_id > 0 or (_bgm_player != null and _bgm_player.playing)


func save_bgm() -> void:
	if current_bgm_id > 0:
		saved_bgm_id = current_bgm_id
		saved_bgm_volume = current_bgm_volume


func recall_bgm(fade_sec: float = -1.0) -> void:
	var target_id := saved_bgm_id
	if target_id <= 0:
		var map_info: Dictionary = GameRegistry.map_directory.get(GameRegistry.current_map_id, {})
		target_id = int(map_info.get("bgm_id", 0))
	if target_id > 0:
		play_bgm(target_id, false, fade_sec)
		current_bgm_volume = saved_bgm_volume
		_apply_bgm_props()
	elif _playing_jingle_id > 0 or (_bgm_player != null and _bgm_player.playing):
		play_bgm(0, false, fade_sec)


func restore_map_bgm() -> void:
	var map_info: Dictionary = GameRegistry.map_directory.get(GameRegistry.current_map_id, {})
	var map_bgm_id := int(map_info.get("bgm_id", 0))
	if map_bgm_id > 0:
		play_bgm(map_bgm_id)


func push_battle_bgm(battle_bgm_id: int) -> void:
	if battle_bgm_id > 0:
		save_bgm()
		play_bgm(battle_bgm_id, false, bgm_fade_out_sec)


func pop_battle_bgm() -> void:
	recall_bgm(bgm_fade_out_sec)


func discard_battle_bgm() -> void:
	saved_bgm_id = 0
	saved_bgm_volume = 1.0
	_playing_jingle_id = 0
	_pending_bgm_after_jingle = 0
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	_kill_fade_tween()
	_bgm_transition_gen += 1
	_bgm_fade_scalar = 1.0
	if _bgm_player != null:
		_bgm_player.stop()
	current_bgm_id = 0
	current_bgm_volume = 1.0
	_apply_bgm_props()
	bgm_changed.emit(0)


func get_persisted_audio_state() -> Dictionary:
	return {
		"current_bgm_id": current_bgm_id,
		"saved_bgm_id": saved_bgm_id,
		"saved_bgm_volume": saved_bgm_volume,
		"current_bgm_volume": current_bgm_volume,
		"current_bgm_rate": current_bgm_rate,
		"current_reverb": current_reverb.duplicate(),
	}


func restore_persisted_audio_state(state: Dictionary) -> void:
	if state.is_empty():
		return
	var target_bgm := int(state.get("current_bgm_id", 0))
	if target_bgm > 0:
		play_bgm(target_bgm, false, 0.0)
	else:
		_playing_jingle_id = 0
		_pending_bgm_after_jingle = 0
		_kill_fade_tween()
		_bgm_transition_gen += 1
		_bgm_fade_scalar = 1.0
		if _vol_tween != null and _vol_tween.is_valid():
			_vol_tween.kill()
		if _bgm_player != null:
			_bgm_player.stop()
		current_bgm_id = 0
		bgm_changed.emit(0)
	saved_bgm_id = int(state.get("saved_bgm_id", 0))
	saved_bgm_volume = clampf(float(state.get("saved_bgm_volume", 1.0)), 0.0, 2.0)
	current_bgm_volume = clampf(float(state.get("current_bgm_volume", 1.0)), 0.0, 2.0)
	current_bgm_rate = clampf(float(state.get("current_bgm_rate", 1.0)), 0.1, 4.0)
	var rev_var: Variant = state.get("current_reverb", {})
	if typeof(rev_var) == TYPE_DICTIONARY:
		var rd := rev_var as Dictionary
		current_reverb = {
			"type": int(rd.get("type", 0)),
			"depth": int(rd.get("depth", 0)),
		}
	_apply_bgm_props()


func play_jingle(jingle_id: int, next_bgm_id: int = -1, prev_fade_sec: float = -1.0) -> bool:
	if not jingle_enabled or jingle_id <= 0:
		return false
	var path := "%s/jingle_%02d.ogg" % [bgm_dir, jingle_id]
	var stream := _load_stream(path)
	if stream == null:
		return false
	if stream is AudioStreamOggVorbis:
		var ogg := stream as AudioStreamOggVorbis
		ogg.loop = false
		ogg.loop_offset = 0.0
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	current_bgm_volume = 1.0
	current_bgm_rate = 1.0
	current_bgm_id = 0
	_playing_jingle_id = jingle_id
	_pending_bgm_after_jingle = next_bgm_id if next_bgm_id > 0 else 0
	var out_dur := jingle_fade_out_sec if prev_fade_sec < 0.0 else prev_fade_sec
	_transition_to_stream(stream, out_dur, true)
	return true


func play_bgm(bgm_id: int, preserve_if_zero: bool = false, fade_sec: float = -1.0) -> void:
	_playing_jingle_id = 0
	_pending_bgm_after_jingle = 0
	var out_dur := bgm_fade_out_sec if fade_sec < 0.0 else fade_sec
	if bgm_id <= 0:
		if preserve_if_zero:
			return
		save_bgm()
		if _vol_tween != null and _vol_tween.is_valid():
			_vol_tween.kill()
		current_bgm_id = 0
		bgm_changed.emit(0)
		_transition_to_stream(null, out_dur, false)
		return
	if current_bgm_id > 0 and current_bgm_id != bgm_id:
		save_bgm()
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	if current_bgm_id == bgm_id and _bgm_player != null and _bgm_player.playing and (_fade_tween == null or not _fade_tween.is_valid() or not _fade_tween.is_running()):
		current_bgm_volume = 1.0
		current_bgm_rate = 1.0
		_bgm_fade_scalar = 1.0
		_apply_bgm_props()
		return
	current_bgm_volume = 1.0
	current_bgm_rate = 1.0
	current_bgm_id = bgm_id
	bgm_changed.emit(bgm_id)
	if not audio_enabled:
		_transition_to_stream(null, 0.0, false)
		return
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
	_transition_to_stream(stream, out_dur, true)


func fade_out_bgm(duration_sec: float = 1.0) -> void:
	_playing_jingle_id = 0
	_pending_bgm_after_jingle = 0
	_kill_fade_tween()
	_bgm_transition_gen += 1
	_bgm_fade_scalar = 1.0
	if _bgm_player == null or not _bgm_player.playing:
		if _bgm_player != null:
			_bgm_player.stop()
		current_bgm_id = 0
		current_bgm_volume = 1.0
		_apply_bgm_props()
		bgm_changed.emit(0)
		return
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	if duration_sec <= 0.01 or DisplayServer.get_name() == "headless" or not is_inside_tree():
		_bgm_player.stop()
		current_bgm_id = 0
		current_bgm_volume = 1.0
		_apply_bgm_props()
		bgm_changed.emit(0)
		return
	_vol_tween = create_tween()
	_vol_tween.tween_method(_set_bgm_vol_scalar, current_bgm_volume, 0.0, duration_sec)
	await _vol_tween.finished
	if is_instance_valid(_bgm_player):
		_bgm_player.stop()
	current_bgm_id = 0
	current_bgm_volume = 1.0
	_bgm_fade_scalar = 1.0
	_apply_bgm_props()
	bgm_changed.emit(0)


func set_bgm_volume_level(level_index: int, ramp_sec: float = 40.0 / 60.0) -> void:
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


func set_bgm_tempo_index(tempo_index: int) -> void:
	var idx := clampi(tempo_index, 0, DEFAULT_BGM_TEMPO_PCT.size() - 1)
	current_bgm_rate = float(DEFAULT_BGM_TEMPO_PCT[idx]) / 100.0
	_apply_bgm_props()


func set_bgm_reverb(reverb_type: int, reverb_depth: int) -> void:
	current_reverb = {"type": reverb_type, "depth": reverb_depth}


func adjust_bgm_speed(delta: int) -> void:
	current_bgm_rate = clampf(1.0 - float(delta) * 0.02, 0.5, 1.8)
	_apply_bgm_props()


func play_sfx(sfx_id: int, param: int = 10) -> void:
	if not audio_enabled or sfx_id <= 0:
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
	var chosen := _sfx_players[0]
	for player in _sfx_players:
		if not player.playing:
			chosen = player
			break
	chosen.stream = stream
	chosen.pitch_scale = pitch_scale
	if DisplayServer.get_name() != "headless":
		chosen.play()
	sfx_played.emit(sfx_id, pitch_scale)


func _apply_bgm_props() -> void:
	if _bgm_player == null:
		return
	var scalar := current_bgm_volume * _bgm_fade_scalar
	if scalar <= 0.001:
		_bgm_player.volume_db = -80.0
	else:
		_bgm_player.volume_db = base_bgm_volume_db + linear_to_db(scalar)
	_bgm_player.pitch_scale = clampf(current_bgm_rate, 0.1, 4.0)


func _load_stream(res_path: String) -> AudioStream:
	if _stream_cache.has(res_path):
		return _stream_cache[res_path]
	# Prefer raw .ogg bytes on disk over ResourceLoader so regenerated jingles/BGMs
	# cannot be shadowed by a stale .godot/imported/*.oggvorbisstr cache.
	if res_path.ends_with(".ogg") and FileAccess.file_exists(res_path):
		var bytes := FileAccess.get_file_as_bytes(res_path)
		if not bytes.is_empty():
			var ogg := AudioStreamOggVorbis.load_from_buffer(bytes)
			if ogg != null:
				_stream_cache[res_path] = ogg
				return ogg
	if ResourceLoader.exists(res_path):
		var loaded := ResourceLoader.load(res_path)
		if loaded is AudioStream:
			_stream_cache[res_path] = loaded
			return loaded
	return null
