@tool
class_name ShinbunEditorAudioPreviewer
extends Node
## Single-instance audio auditioning helper for SFX (WAV) and BGM (OGG or SPU bank).
## Contains no editor-only class references so it stays headless and runtime safe.

signal playback_state_changed(kind: String, audio_id: int, playing: bool)

const _SpuBgmPlayerScript := preload("res://addons/shinbun_runtime/audio/SpuBgmPlayer.gd")
const _EditorCacheScript := preload("res://addons/shinbun_runtime/editor/ShinbunEditorCache.gd")

var _stream_player: AudioStreamPlayer = null
var _spu_player: Node = null
var _active_kind: String = ""
var _active_id: int = -1
var _active_playing: bool = false


func _ready() -> void:
	_ensure_players()


func _exit_tree() -> void:
	stop()
	if _stream_player != null and is_instance_valid(_stream_player):
		if _stream_player.finished.is_connected(_on_stream_finished):
			_stream_player.finished.disconnect(_on_stream_finished)
		_stream_player.stream = null
	_stream_player = null
	if _spu_player != null and is_instance_valid(_spu_player):
		_spu_player.call("stop")
	_spu_player = null


func _ensure_players() -> void:
	if _stream_player == null or not is_instance_valid(_stream_player):
		_stream_player = AudioStreamPlayer.new()
		_stream_player.name = "PreviewStreamPlayer"
		_stream_player.bus = "Master"
		add_child(_stream_player)
	if not _stream_player.finished.is_connected(_on_stream_finished):
		_stream_player.finished.connect(_on_stream_finished)

	if _spu_player == null or not is_instance_valid(_spu_player):
		_spu_player = _SpuBgmPlayerScript.new()
		_spu_player.name = "PreviewSpuPlayer"
		add_child(_spu_player)
		_spu_player.call("configure", ["Master"] as Array[String], 24)


func _on_stream_finished() -> void:
	if not _active_playing:
		return
	var prev_kind := _active_kind
	var prev_id := _active_id
	_active_kind = ""
	_active_id = -1
	_active_playing = false
	playback_state_changed.emit(prev_kind, prev_id, false)


func play_sfx(sfx_id: int, pitch_index: int = 10, cache: RefCounted = null) -> bool:
	stop()
	if sfx_id <= 0:
		return false
	var c := (cache as _EditorCacheScript) if cache != null else (_EditorCacheScript.get_shared() as _EditorCacheScript)
	var entry := c.get_sfx_by_id(sfx_id)
	var wav_path := String(entry.get("wav_path", ""))
	if wav_path.is_empty():
		return false
	var stream := c.load_audio_stream_for_path(wav_path)
	if stream == null:
		return false
	_ensure_players()
	_stream_player.stream = stream
	_stream_player.pitch_scale = c.get_sfx_pitch_scale(pitch_index)
	_stream_player.play()
	_active_kind = "sfx"
	_active_id = sfx_id
	_active_playing = true
	playback_state_changed.emit("sfx", sfx_id, true)
	return true


func play_bgm(bgm_id: int, cache: RefCounted = null) -> bool:
	stop()
	if bgm_id <= 0:
		return false
	var c := (cache as _EditorCacheScript) if cache != null else (_EditorCacheScript.get_shared() as _EditorCacheScript)
	var entry := c.get_bgm_by_id(bgm_id)
	if entry.is_empty():
		return false
	_ensure_players()

	var ogg_path := String(entry.get("ogg_path", ""))
	if not ogg_path.is_empty():
		var stream := c.load_audio_stream_for_path(ogg_path)
		if stream != null:
			if stream is AudioStreamOggVorbis:
				(stream as AudioStreamOggVorbis).loop = true
			_stream_player.stream = stream
			_stream_player.pitch_scale = 1.0
			_stream_player.play()
			_active_kind = "bgm"
			_active_id = bgm_id
			_active_playing = true
			playback_state_changed.emit("bgm", bgm_id, true)
			return true

	var spu_path := String(entry.get("spu_path", ""))
	if not spu_path.is_empty():
		var bank := c.load_spu_bank_for_path(spu_path)
		if bank != null:
			_spu_player.call("play_bank", bank, 0.0, 1.0, 1.0)
			_active_kind = "bgm"
			_active_id = bgm_id
			_active_playing = true
			playback_state_changed.emit("bgm", bgm_id, true)
			return true

	return false


func stop() -> void:
	if _stream_player != null and is_instance_valid(_stream_player):
		_stream_player.stop()
		_stream_player.stream = null
		_stream_player.pitch_scale = 1.0
	if _spu_player != null and is_instance_valid(_spu_player):
		_spu_player.call("stop")
	if _active_playing:
		var prev_kind := _active_kind
		var prev_id := _active_id
		_active_kind = ""
		_active_id = -1
		_active_playing = false
		playback_state_changed.emit(prev_kind, prev_id, false)
	else:
		_active_kind = ""
		_active_id = -1


func is_auditioning(kind: String, audio_id: int) -> bool:
	return _active_playing and _active_kind == kind and _active_id == audio_id


func is_playing() -> bool:
	return _active_playing


func get_active_kind() -> String:
	return _active_kind


func get_active_id() -> int:
	return _active_id
