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
@export var default_bgm_crossfade_sec: float = 0.45
@export var bgm_fade_in_sec: float = 0.25
@export var bgm_fade_out_sec: float = 0.35
@export var jingle_enabled: bool = true

@export_group("PSX SPU Pitch & Volume Tables")
@export var pitch_table_semitones: PackedFloat32Array = PackedFloat32Array([
	-17.0, -16.0, -14.0, -12.0, -10.0, -9.0, -7.0, -5.0, -4.0, -2.0,
	0.0, 2.0, 3.0, 5.0, 7.0, 8.0, 10.0, 12.0, 14.0, 0.0, 19.0, 0.0, 0.0, 0.0
])
@export var sfx_min_pitch: Dictionary = {}
@export var bgm_loop_offsets: Dictionary = {}

var _bgm_player: AudioStreamPlayer
var _bgm_decks: Array[AudioStreamPlayer] = []
var _active_deck: int = 0
var _deck_tweens: Array[Tween] = [null, null]
var _deck_scalars: Array[float] = [1.0, 0.0]
var _deck_gens: Array[int] = [0, 0]
var _sfx_players: Array[AudioStreamPlayer] = []
var _stream_cache: Dictionary = {}
var _vol_tween: Tween
var current_bgm_id: int = 0
var saved_bgm_id: int = 0
var saved_bgm_volume: float = 1.0
var current_bgm_volume: float = 1.0
var current_bgm_rate: float = 1.0
var current_reverb: Dictionary = {"type": 0, "depth": 0}
var _playing_jingle_id: int = 0
var _pending_bgm_after_jingle: int = 0


func _ready() -> void:
	for di in range(2):
		var deck := AudioStreamPlayer.new()
		deck.name = "BGMDeck_%d" % di
		add_child(deck)
		deck.finished.connect(_on_deck_finished.bind(di))
		_bgm_decks.append(deck)
	_active_deck = 0
	_bgm_player = _bgm_decks[0]

	for i in range(maxi(1, sfx_pool_size)):
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer_%d" % i
		add_child(player)
		_sfx_players.append(player)


func _exit_tree() -> void:
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	for di in range(2):
		_kill_deck_tween(di)
	for deck in _bgm_decks:
		if deck != null:
			deck.stop()
			deck.stream = null
	_bgm_player = null
	for sp in _sfx_players:
		if sp != null:
			sp.stop()
			sp.stream = null
	_stream_cache.clear()


func _kill_deck_tween(deck_idx: int) -> void:
	if deck_idx >= 0 and deck_idx < _deck_tweens.size():
		var tw := _deck_tweens[deck_idx]
		if tw != null and tw.is_valid():
			tw.kill()
		_deck_tweens[deck_idx] = null


func _set_deck_scalar(val: float, deck_idx: int) -> void:
	if deck_idx >= 0 and deck_idx < _deck_scalars.size():
		_deck_scalars[deck_idx] = val
		_apply_deck_props(deck_idx)


func _fade_out_deck(deck_idx: int, dur: float) -> void:
	if deck_idx < 0 or deck_idx >= _bgm_decks.size():
		return
	_kill_deck_tween(deck_idx)
	_deck_gens[deck_idx] += 1
	var my_gen := _deck_gens[deck_idx]
	var deck := _bgm_decks[deck_idx]
	if deck == null or not deck.playing or dur <= 0.01 or DisplayServer.get_name() == "headless" or not is_inside_tree():
		if deck != null:
			deck.stop()
		_deck_scalars[deck_idx] = 0.0
		_apply_deck_props(deck_idx)
		return
	var tw := create_tween()
	_deck_tweens[deck_idx] = tw
	tw.tween_method(_set_deck_scalar.bind(deck_idx), _deck_scalars[deck_idx], 0.0, dur)
	tw.finished.connect(func() -> void:
		if _deck_gens[deck_idx] == my_gen and is_instance_valid(deck):
			deck.stop()
			_deck_scalars[deck_idx] = 0.0
			_apply_deck_props(deck_idx), CONNECT_ONE_SHOT)


func _fade_in_deck(deck_idx: int, target_scalar: float, dur: float) -> void:
	if deck_idx < 0 or deck_idx >= _bgm_decks.size():
		return
	_kill_deck_tween(deck_idx)
	if dur <= 0.01 or DisplayServer.get_name() == "headless" or not is_inside_tree():
		_deck_scalars[deck_idx] = target_scalar
		_apply_deck_props(deck_idx)
		return
	var tw := create_tween()
	_deck_tweens[deck_idx] = tw
	tw.tween_method(_set_deck_scalar.bind(deck_idx), _deck_scalars[deck_idx], target_scalar, dur)


func _on_deck_finished(deck_idx: int) -> void:
	if deck_idx != _active_deck:
		return
	if _playing_jingle_id > 0:
		_playing_jingle_id = 0
		var next_id := _pending_bgm_after_jingle
		_pending_bgm_after_jingle = 0
		if audio_enabled and next_id > 0:
			play_bgm(next_id, false, 0.15)
		return
	if audio_enabled and current_bgm_id > 0 and _bgm_decks[deck_idx].stream != null:
		if DisplayServer.get_name() != "headless":
			_bgm_decks[deck_idx].play()


func set_audio_enabled(enabled: bool) -> void:
	audio_enabled = enabled
	if not audio_enabled:
		_playing_jingle_id = 0
		_pending_bgm_after_jingle = 0
		for di in range(_bgm_decks.size()):
			_kill_deck_tween(di)
			_deck_gens[di] += 1
			if _bgm_decks[di] != null:
				_bgm_decks[di].stop()
	elif current_bgm_id > 0:
		var resume_id := current_bgm_id
		current_bgm_id = 0
		play_bgm(resume_id)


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
		play_bgm(battle_bgm_id, false, default_bgm_crossfade_sec)


func pop_battle_bgm() -> void:
	recall_bgm(default_bgm_crossfade_sec)


func discard_battle_bgm() -> void:
	saved_bgm_id = 0
	saved_bgm_volume = 1.0
	_playing_jingle_id = 0
	_pending_bgm_after_jingle = 0
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	for di in range(_bgm_decks.size()):
		_kill_deck_tween(di)
		_deck_gens[di] += 1
		if _bgm_decks[di] != null:
			_bgm_decks[di].stop()
		_deck_scalars[di] = 1.0 if di == _active_deck else 0.0
	current_bgm_id = 0
	current_bgm_volume = 1.0
	_apply_bgm_props()
	bgm_changed.emit(0)


func play_jingle(jingle_id: int, next_bgm_id: int = -1, prev_fade_sec: float = 0.18) -> bool:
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
	var old_deck := _active_deck
	var new_deck := 1 - old_deck
	_active_deck = new_deck
	_bgm_player = _bgm_decks[new_deck]
	_fade_out_deck(old_deck, prev_fade_sec)
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	current_bgm_volume = 1.0
	current_bgm_rate = 1.0
	current_bgm_id = 0
	_playing_jingle_id = jingle_id
	_pending_bgm_after_jingle = next_bgm_id if next_bgm_id > 0 else 0
	_kill_deck_tween(new_deck)
	_deck_gens[new_deck] += 1
	_deck_scalars[new_deck] = 1.0
	_bgm_decks[new_deck].stream = stream
	_apply_deck_props(new_deck)
	if audio_enabled and DisplayServer.get_name() != "headless":
		_bgm_decks[new_deck].play()
	return true


func play_bgm(bgm_id: int, preserve_if_zero: bool = false, fade_sec: float = -1.0) -> void:
	_playing_jingle_id = 0
	_pending_bgm_after_jingle = 0
	if bgm_id <= 0:
		if preserve_if_zero:
			return
		save_bgm()
		if _vol_tween != null and _vol_tween.is_valid():
			_vol_tween.kill()
		var out_dur := bgm_fade_out_sec if fade_sec < 0.0 else fade_sec
		_fade_out_deck(_active_deck, out_dur)
		current_bgm_id = 0
		bgm_changed.emit(0)
		return
	if current_bgm_id > 0 and current_bgm_id != bgm_id:
		save_bgm()
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	if current_bgm_id == bgm_id and _bgm_player != null and _bgm_player.playing:
		current_bgm_volume = 1.0
		current_bgm_rate = 1.0
		if _deck_scalars[_active_deck] < 0.99:
			_fade_in_deck(_active_deck, 1.0, bgm_fade_in_sec if fade_sec < 0.0 else fade_sec)
		else:
			_apply_deck_props(_active_deck)
		return
	var old_deck := _active_deck
	var was_playing := _bgm_decks[old_deck] != null and _bgm_decks[old_deck].playing
	var new_deck := 1 - old_deck
	_active_deck = new_deck
	_bgm_player = _bgm_decks[new_deck]
	var cross_dur := (default_bgm_crossfade_sec if was_playing else bgm_fade_in_sec) if fade_sec < 0.0 else fade_sec
	_fade_out_deck(old_deck, cross_dur)
	current_bgm_volume = 1.0
	current_bgm_rate = 1.0
	current_bgm_id = bgm_id
	bgm_changed.emit(bgm_id)
	if not audio_enabled:
		return
	var path := "%s/bgm_%02d.ogg" % [bgm_dir, bgm_id]
	var stream := _load_stream(path)
	if stream != null:
		if stream is AudioStreamOggVorbis:
			var ogg := stream as AudioStreamOggVorbis
			ogg.loop = true
			var loop_off := float(bgm_loop_offsets.get(bgm_id, 0.0))
			var stream_len := ogg.get_length()
			if loop_off > 0.0 and (stream_len <= 0.0 or loop_off < stream_len - 0.05):
				ogg.loop_offset = loop_off
			else:
				ogg.loop_offset = 0.0
		_kill_deck_tween(new_deck)
		_deck_gens[new_deck] += 1
		_bgm_decks[new_deck].stream = stream
		if DisplayServer.get_name() != "headless":
			_deck_scalars[new_deck] = 0.0 if (cross_dur > 0.01 and is_inside_tree()) else 1.0
			_apply_deck_props(new_deck)
			_bgm_decks[new_deck].play()
			_fade_in_deck(new_deck, 1.0, cross_dur)
		else:
			_deck_scalars[new_deck] = 1.0
			_apply_deck_props(new_deck)


func fade_out_bgm(duration_sec: float = 1.0) -> void:
	_playing_jingle_id = 0
	_pending_bgm_after_jingle = 0
	for di in range(_bgm_decks.size()):
		if di != _active_deck:
			_fade_out_deck(di, 0.0)
	if _bgm_player == null or not _bgm_player.playing:
		if _bgm_player != null:
			_bgm_player.stop()
		current_bgm_id = 0
		current_bgm_volume = 1.0
		_deck_scalars[_active_deck] = 1.0
		_apply_deck_props(_active_deck)
		bgm_changed.emit(0)
		return
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	_kill_deck_tween(_active_deck)
	_deck_gens[_active_deck] += 1
	if duration_sec <= 0.01 or DisplayServer.get_name() == "headless" or not is_inside_tree():
		_bgm_player.stop()
		current_bgm_id = 0
		current_bgm_volume = 1.0
		_deck_scalars[_active_deck] = 1.0
		_apply_deck_props(_active_deck)
		bgm_changed.emit(0)
		return
	_vol_tween = create_tween()
	_vol_tween.tween_method(_set_bgm_vol_scalar, current_bgm_volume, 0.0, duration_sec)
	await _vol_tween.finished
	_bgm_player.stop()
	current_bgm_id = 0
	current_bgm_volume = 1.0
	_deck_scalars[_active_deck] = 1.0
	_apply_deck_props(_active_deck)
	bgm_changed.emit(0)


func set_bgm_volume_level(level_index: int, ramp_sec: float = 0.667) -> void:
	var target := 1.0
	if level_index < 10:
		var idx := clampi(level_index, 0, DEFAULT_BGM_VOL_TABLE.size() - 1)
		target = float(DEFAULT_BGM_VOL_TABLE[idx]) / 95.0
	if _vol_tween != null and _vol_tween.is_valid():
		_vol_tween.kill()
	if ramp_sec <= 0.01 or not is_inside_tree():
		current_bgm_volume = target
		_apply_bgm_props()
		return
	_vol_tween = create_tween()
	_vol_tween.tween_method(_set_bgm_vol_scalar, current_bgm_volume, target, ramp_sec)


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


func _apply_deck_props(deck_idx: int) -> void:
	if deck_idx < 0 or deck_idx >= _bgm_decks.size():
		return
	var deck := _bgm_decks[deck_idx]
	if deck == null:
		return
	var scalar := current_bgm_volume * _deck_scalars[deck_idx]
	if scalar <= 0.001:
		deck.volume_db = -80.0
	else:
		deck.volume_db = base_bgm_volume_db + linear_to_db(scalar)
	deck.pitch_scale = clampf(current_bgm_rate, 0.1, 4.0)


func _apply_bgm_props() -> void:
	for di in range(_bgm_decks.size()):
		_apply_deck_props(di)


func _load_stream(res_path: String) -> AudioStream:
	if _stream_cache.has(res_path):
		return _stream_cache[res_path]
	if ResourceLoader.exists(res_path):
		var loaded := ResourceLoader.load(res_path)
		if loaded is AudioStream:
			_stream_cache[res_path] = loaded
			return loaded
	if res_path.ends_with(".ogg") and FileAccess.file_exists(res_path):
		var bytes := FileAccess.get_file_as_bytes(res_path)
		if not bytes.is_empty():
			var ogg := AudioStreamOggVorbis.load_from_buffer(bytes)
			if ogg != null:
				_stream_cache[res_path] = ogg
				return ogg
	return null
