@tool
@icon("res://addons/shinbun_runtime/icons/cutscene_hook.svg")
class_name AnimationCutsceneHook
extends Node
## Opt-in composition bridge connecting Godot AnimationPlayer timelines to RPG Maker events,
## flags, input locking, camera clamp control, party visibility, and runtime callbacks.

signal cutscene_started(anim_name: StringName)
signal cutscene_finished(anim_name: StringName)
signal cutscene_cancelled(anim_name: StringName)
signal cutscene_skipped(anim_name: StringName)
signal _playback_ended(completed: bool)

enum AutoTriggerMode {
	MANUAL_ONLY = 0,
	ON_EVENT_STARTED = 1,
	ON_EVENT_FINISHED = 2,
	ON_FLAG_MATCH = 3,
	ON_MAP_READY = 4,
}

@export_group("Cutscene Identity")
@export var hook_id: String = ""
@export var animation_player: NodePath = NodePath(""):
	set(val):
		animation_player = val
		update_configuration_warnings()
@export var animation_name: StringName = &"":
	set(val):
		animation_name = val
		update_configuration_warnings()
@export var custom_blend: float = -1.0
@export var custom_speed: float = 1.0
@export var from_end: bool = false

@export_group("Runtime Synchronization")
@export var lock_player_input: bool = true
@export var wait_for_completion: bool = true
@export var hide_party_during_cutscene: bool = false
@export var release_camera_clamp_during_cutscene: bool = false
@export var play_once: bool = false
@export var skip_if_flag_key: String = ""
@export var skip_if_switch_id: int = 0
@export var seek_end_when_skipped: bool = true

@export_group("Auto Trigger")
@export var auto_trigger_mode: AutoTriggerMode = AutoTriggerMode.MANUAL_ONLY
@export var trigger_event_id: int = 0
@export var trigger_flag_key: String = ""
@export var trigger_switch_id: int = 0
@export var trigger_flag_value: bool = true
@export var seek_end_if_already_triggered_on_ready: bool = true

@export_group("On Complete Actions")
@export var set_flag_on_complete: String = ""
@export var set_switch_on_complete: int = 0
@export var call_event_id_on_complete: int = 0
@export var call_event_page_on_complete: int = 1

var _has_played: bool = false
var _is_playing: bool = false
var _active_anim: StringName = &""
var _active_ap: AnimationPlayer = null
var _lock_token: int = -1
var _saved_hero_visible: bool = true
var _hid_party: bool = false
var _saved_camera_clamp: bool = true
var _released_camera_clamp: bool = false
var _finalizing: bool = false
var _reg: Node = null
var _ev_dir: Node = null


func _ready() -> void:
	if Engine.is_editor_hint():
		update_configuration_warnings()
		return
	_connect_auto_triggers()
	if auto_trigger_mode == AutoTriggerMode.ON_FLAG_MATCH and _is_trigger_flag_matched():
		if seek_end_if_already_triggered_on_ready:
			seek_to_end()
			_has_played = true
	elif auto_trigger_mode == AutoTriggerMode.ON_MAP_READY:
		call_deferred("play_cutscene")


func _exit_tree() -> void:
	_disconnect_auto_triggers()
	if _is_playing:
		cancel_cutscene()


func _get_autoload(node_name: String) -> Node:
	if not is_inside_tree():
		return null
	return get_node_or_null("/root/" + node_name)


func _connect_auto_triggers() -> void:
	if auto_trigger_mode == AutoTriggerMode.ON_EVENT_STARTED or auto_trigger_mode == AutoTriggerMode.ON_EVENT_FINISHED:
		_ev_dir = _get_autoload("EventDirector")
		if _ev_dir != null:
			if auto_trigger_mode == AutoTriggerMode.ON_EVENT_STARTED and _ev_dir.has_signal("event_started") and not _ev_dir.is_connected("event_started", _on_event_started):
				_ev_dir.connect("event_started", _on_event_started)
			if auto_trigger_mode == AutoTriggerMode.ON_EVENT_FINISHED and _ev_dir.has_signal("event_finished") and not _ev_dir.is_connected("event_finished", _on_event_finished):
				_ev_dir.connect("event_finished", _on_event_finished)
	elif auto_trigger_mode == AutoTriggerMode.ON_FLAG_MATCH:
		_reg = _get_autoload("GameRegistry")
		if _reg != null:
			if _reg.has_signal("flag_changed") and not _reg.is_connected("flag_changed", _on_flag_changed):
				_reg.connect("flag_changed", _on_flag_changed)
			if _reg.has_signal("switch_changed") and not _reg.is_connected("switch_changed", _on_switch_changed):
				_reg.connect("switch_changed", _on_switch_changed)


func _disconnect_auto_triggers() -> void:
	if _ev_dir != null and is_instance_valid(_ev_dir):
		if _ev_dir.has_signal("event_started") and _ev_dir.is_connected("event_started", _on_event_started):
			_ev_dir.disconnect("event_started", _on_event_started)
		if _ev_dir.has_signal("event_finished") and _ev_dir.is_connected("event_finished", _on_event_finished):
			_ev_dir.disconnect("event_finished", _on_event_finished)
	_ev_dir = null
	if _reg != null and is_instance_valid(_reg):
		if _reg.has_signal("flag_changed") and _reg.is_connected("flag_changed", _on_flag_changed):
			_reg.disconnect("flag_changed", _on_flag_changed)
		if _reg.has_signal("switch_changed") and _reg.is_connected("switch_changed", _on_switch_changed):
			_reg.disconnect("switch_changed", _on_switch_changed)
	_reg = null


func matches_hook_id(query_id: String) -> bool:
	if query_id.is_empty():
		return false
	if not hook_id.is_empty():
		return hook_id == query_id
	return String(name) == query_id


func resolve_animation_player() -> AnimationPlayer:
	if not animation_player.is_empty():
		var direct := get_node_or_null(animation_player) as AnimationPlayer
		if direct != null:
			return direct
	var parent_ap := get_parent() as AnimationPlayer
	if parent_ap != null:
		return parent_ap
	for ch in get_children():
		if ch is AnimationPlayer:
			return ch as AnimationPlayer
	return null


func is_cutscene_playing() -> bool:
	return _is_playing


func has_played() -> bool:
	return _has_played


func reset_played() -> void:
	_has_played = false


func _should_skip() -> bool:
	if play_once and _has_played:
		return true
	var reg := _get_autoload("GameRegistry")
	if reg != null:
		if not skip_if_flag_key.is_empty() and reg.has_method("get_flag") and bool(reg.call("get_flag", skip_if_flag_key)):
			return true
		if skip_if_switch_id > 0 and reg.has_method("get_switch") and bool(reg.call("get_switch", skip_if_switch_id)):
			return true
	return false


func _is_trigger_flag_matched() -> bool:
	var reg := _get_autoload("GameRegistry")
	if reg == null:
		return false
	var has_cond := false
	if not trigger_flag_key.is_empty() and reg.has_method("get_flag"):
		has_cond = true
		if bool(reg.call("get_flag", trigger_flag_key)) != trigger_flag_value:
			return false
	if trigger_switch_id > 0 and reg.has_method("get_switch"):
		has_cond = true
		if bool(reg.call("get_switch", trigger_switch_id)) != trigger_flag_value:
			return false
	return has_cond


func seek_to_end(anim_override: StringName = &"") -> bool:
	var ap := resolve_animation_player()
	var aname := anim_override if not String(anim_override).is_empty() else animation_name
	if ap == null or String(aname).is_empty() or not ap.has_animation(aname):
		return false
	var anim := ap.get_animation(aname)
	if anim == null:
		return false
	ap.assigned_animation = aname
	ap.seek(0.0 if from_end else anim.length, true)
	ap.stop(true)
	return true


func play_cutscene(anim_override: StringName = &"") -> bool:
	if _is_playing:
		return false
	var aname := anim_override if not String(anim_override).is_empty() else animation_name
	if _should_skip():
		if seek_end_when_skipped:
			seek_to_end(aname)
		cutscene_skipped.emit(aname)
		return false
	var ap := resolve_animation_player()
	if ap == null or String(aname).is_empty() or not ap.has_animation(aname):
		return false

	_is_playing = true
	_finalizing = false
	_active_anim = aname
	_active_ap = ap

	var ev_dir := _get_autoload("EventDirector")
	if lock_player_input and ev_dir != null and ev_dir.has_method("begin_external_cutscene"):
		_lock_token = int(ev_dir.call("begin_external_cutscene"))

	var party := _get_autoload("PartyCaterpillar")
	if hide_party_during_cutscene and party != null:
		_saved_hero_visible = bool(party.get("hero_visible"))
		_hid_party = true
		if party.has_method("set_hero_visible"):
			party.call("set_hero_visible", false)

	var map_dir := _get_autoload("MapDirector")
	if release_camera_clamp_during_cutscene and map_dir != null and map_dir.has_method("set_camera_clamp_enabled"):
		_saved_camera_clamp = bool(map_dir.call("set_camera_clamp_enabled", false, false))
		_released_camera_clamp = true

	if not ap.animation_finished.is_connected(_on_ap_animation_finished):
		ap.animation_finished.connect(_on_ap_animation_finished)
	ap.play(aname, custom_blend, custom_speed, from_end)
	cutscene_started.emit(aname)

	if wait_for_completion:
		var completed := bool(await _playback_ended)
		return completed
	return true


func cancel_cutscene() -> void:
	if not _is_playing or _finalizing:
		return
	if _active_ap != null and is_instance_valid(_active_ap):
		_active_ap.stop(false)
	_finalize_playback(false)


func _on_ap_animation_finished(finished_name: StringName) -> void:
	if not _is_playing or _finalizing:
		return
	if finished_name != _active_anim:
		return
	_finalize_playback(true)


func _finalize_playback(completed: bool) -> void:
	if _finalizing:
		return
	_finalizing = true
	var finished_anim := _active_anim
	var ap := _active_ap
	_active_ap = null
	_is_playing = false
	_active_anim = &""

	if ap != null and is_instance_valid(ap) and ap.animation_finished.is_connected(_on_ap_animation_finished):
		ap.animation_finished.disconnect(_on_ap_animation_finished)

	if _hid_party:
		_hid_party = false
		var party := _get_autoload("PartyCaterpillar")
		if party != null and party.has_method("set_hero_visible"):
			party.call("set_hero_visible", _saved_hero_visible)

	if _released_camera_clamp:
		_released_camera_clamp = false
		var map_dir := _get_autoload("MapDirector")
		if map_dir != null and map_dir.has_method("set_camera_clamp_enabled"):
			map_dir.call("set_camera_clamp_enabled", _saved_camera_clamp, false)

	if _lock_token >= 0:
		var tok := _lock_token
		_lock_token = -1
		var ev_dir := _get_autoload("EventDirector")
		if ev_dir != null and ev_dir.has_method("end_external_cutscene"):
			ev_dir.call("end_external_cutscene", tok)

	if completed:
		_has_played = true
		var reg := _get_autoload("GameRegistry")
		if reg != null:
			if not set_flag_on_complete.is_empty() and reg.has_method("set_flag"):
				reg.call("set_flag", set_flag_on_complete, true)
			if set_switch_on_complete > 0 and reg.has_method("set_switch"):
				reg.call("set_switch", set_switch_on_complete, true)
		cutscene_finished.emit(finished_anim)
		if call_event_id_on_complete > 0:
			var ev_dir2 := _get_autoload("EventDirector")
			if ev_dir2 != null and ev_dir2.has_method("call_map_event"):
				ev_dir2.call("call_map_event", call_event_id_on_complete, maxi(1, call_event_page_on_complete))
	else:
		cutscene_cancelled.emit(finished_anim)

	_finalizing = false
	_playback_ended.emit(completed)


func _on_event_started(ev_id: int, _page_index: int) -> void:
	if auto_trigger_mode == AutoTriggerMode.ON_EVENT_STARTED and (trigger_event_id <= 0 or ev_id == trigger_event_id):
		play_cutscene()


func _on_event_finished(ev_id: int) -> void:
	if auto_trigger_mode == AutoTriggerMode.ON_EVENT_FINISHED and (trigger_event_id <= 0 or ev_id == trigger_event_id):
		play_cutscene()


func _on_flag_changed(changed_key: String, _value: bool) -> void:
	if auto_trigger_mode != AutoTriggerMode.ON_FLAG_MATCH:
		return
	if changed_key == trigger_flag_key and _is_trigger_flag_matched():
		play_cutscene()


func _on_switch_changed(changed_id: int, _value: bool) -> void:
	if auto_trigger_mode != AutoTriggerMode.ON_FLAG_MATCH:
		return
	if changed_id == trigger_switch_id and _is_trigger_flag_matched():
		play_cutscene()


# --- AnimationPlayer Call Method Track Helpers ---

func set_flag(key: String, value: bool) -> void:
	var reg := _get_autoload("GameRegistry")
	if reg != null and not key.is_empty() and reg.has_method("set_flag"):
		reg.call("set_flag", key, value)


func set_switch(switch_id: int, value: bool) -> void:
	var reg := _get_autoload("GameRegistry")
	if reg != null and switch_id > 0 and reg.has_method("set_switch"):
		reg.call("set_switch", switch_id, value)


func play_sfx(sfx_id: int, pitch: int = 10) -> void:
	var ad := _get_autoload("AudioDirector")
	if ad != null and ad.has_method("play_sfx"):
		ad.call("play_sfx", sfx_id, pitch)


func play_bgm(bgm_id: int) -> void:
	var ad := _get_autoload("AudioDirector")
	if ad != null and ad.has_method("play_bgm"):
		ad.call("play_bgm", bgm_id)


func flash_screen(flash_color: Color = Color.WHITE, duration_sec: float = 0.2) -> void:
	var fx := _get_autoload("ScreenFX")
	if fx != null and fx.has_method("flash_screen"):
		fx.call("flash_screen", flash_color, duration_sec)


func swing_screen() -> void:
	var fx := _get_autoload("ScreenFX")
	if fx != null and fx.has_method("swing_screen"):
		fx.call("swing_screen")


func show_message(text: String, style: int = 0) -> void:
	var menu := _get_autoload("MenuStack")
	if menu == null or not menu.has_method("show_message"):
		return
	var ap := _active_ap if (_active_ap != null and is_instance_valid(_active_ap)) else resolve_animation_player()
	var was_playing := (ap != null and ap.is_playing())
	if was_playing:
		ap.pause()
	await menu.call("show_message", text, style)
	if was_playing and _is_playing and ap != null and is_instance_valid(ap):
		ap.play()


func call_map_event(event_id: int, page_num: int = 1) -> void:
	var ev_dir := _get_autoload("EventDirector")
	if ev_dir != null and ev_dir.has_method("call_map_event"):
		ev_dir.call("call_map_event", event_id, maxi(1, page_num))


func change_map(map_id: int, spawn_tile: Vector2i, transition: int = 0, facing: int = -1) -> void:
	var map_dir := _get_autoload("MapDirector")
	if map_dir != null and map_dir.has_method("change_map"):
		map_dir.call("change_map", map_id, spawn_tile, transition, facing)


func get_referenced_switches() -> Dictionary:
	var sw_set: Dictionary = {}
	for sid in [skip_if_switch_id, trigger_switch_id, set_switch_on_complete]:
		if sid > 0:
			sw_set[sid] = true
	var tr_set: Dictionary = {}
	var reg := _get_autoload("GameRegistry")
	if reg != null and reg.has_method("get_flag_definition_by_key"):
		for fkey in [skip_if_flag_key, trigger_flag_key, set_flag_on_complete]:
			if fkey.is_empty():
				continue
			var def: Variant = reg.call("get_flag_definition_by_key", fkey)
			if def is Resource:
				var fid := int((def as Resource).get("id"))
				if fid > 0:
					if String((def as Resource).get("flag_namespace")) == "treasure":
						tr_set[fid] = true
					else:
						sw_set[fid] = true
	var sw: Array[int] = []
	for k in sw_set.keys():
		sw.append(int(k))
	sw.sort()
	var tr: Array[int] = []
	for k in tr_set.keys():
		tr.append(int(k))
	tr.sort()
	return {"switches": sw, "treasure_switches": tr}


func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()
	var ap := resolve_animation_player()
	if ap == null:
		warnings.append("No AnimationPlayer found; assign animation_player or parent/child an AnimationPlayer.")
	elif not String(animation_name).is_empty() and not ap.has_animation(animation_name):
		warnings.append("Animation '%s' does not exist on the resolved AnimationPlayer." % String(animation_name))
	if String(animation_name).is_empty():
		warnings.append("animation_name is empty; set a default animation or pass an override to play_cutscene().")
	return warnings
