@tool
@icon("res://addons/shinbun_runtime/icons/physics_bridge.svg")
class_name PhysicsTriggerBridge
extends Node
## Opt-in composition bridge connecting native Godot Area2D/Area3D physics triggers
## and CharacterBody2D/CharacterBody3D movement to Shinbun flags, events, cutscenes,
## and PartyCaterpillar grid coordinates.

signal trigger_entered(source: Node)
signal trigger_exited(source: Node)
signal trigger_activated(source: Node)
signal occupancy_changed(occupied: bool, occupant_count: int)
signal synced_tile_changed(tile_pos: Vector2i, facing: int)

enum TriggerMode {
	ON_ENTER = 0,
	ON_EXIT = 1,
	ON_ENTER_AND_EXIT = 2,
	ON_INTERACT_INSIDE = 3,
}

enum TriggerAction {
	SIGNALS_ONLY = 0,
	SET_FLAG = 1,
	TOGGLE_FLAG = 2,
	EXECUTE_EVENT_NODE = 3,
	CALL_MAP_EVENT = 4,
	PLAY_CUTSCENE_HOOK = 5,
	CHANGE_MAP = 6,
}

@export_group("Physics Source")
@export var source_area: NodePath = NodePath(".."):
	set(val):
		source_area = val
		update_configuration_warnings()
@export var detect_bodies: bool = true
@export var detect_areas: bool = true
@export var required_group: StringName = &""
@export var trigger_mode: TriggerMode = TriggerMode.ON_ENTER
@export var interact_action: StringName = &"ui_accept"
@export var one_shot: bool = false
@export var cooldown_sec: float = 0.0

@export_group("Runtime Guards & Flag Condition")
@export var ignore_when_event_busy: bool = true
@export var ignore_when_menu_open: bool = true
@export var ignore_when_noclip: bool = true
@export var required_flag_key: String = ""
@export var required_switch_id: int = 0
@export var required_flag_value: bool = true

@export_group("RPG Action")
@export var trigger_action: TriggerAction = TriggerAction.SIGNALS_ONLY:
	set(val):
		trigger_action = val
		update_configuration_warnings()
@export var action_flag_key: String = ""
@export var action_switch_id: int = 0
@export var enter_flag_value: bool = true
@export var reset_flag_on_exit: bool = false
@export var target_event_node: NodePath = NodePath("")
@export var target_event_id: int = 0
@export var target_event_page: int = 1
@export var target_cutscene_hook: NodePath = NodePath("")
@export var target_cutscene_hook_id: String = ""
@export var target_cutscene_animation: StringName = &""
@export var target_map_id: int = 1
@export var target_spawn_tile: Vector2i = Vector2i.ZERO
@export var target_transition: int = 0
@export var target_facing: int = -1

@export_group("Player Physics Sync")
@export var sync_party_grid_from_body: bool = false:
	set(val):
		sync_party_grid_from_body = val
		update_configuration_warnings()
@export var synced_body_path: NodePath = NodePath("")
@export var disable_grid_movement_while_active: bool = false
@export var grid_tile_size: float = 24.0
@export var world_3d_tile_size: float = 1.0
@export var update_party_facing_from_velocity: bool = true
@export var emit_step_completed_on_tile_change: bool = true

var _area_node: Node = null
var _occupants: Dictionary = {}
var _fired_once: bool = false
var _last_trigger_msec: int = -1
var _grid_movement_disabled_by_us: bool = false
var _saved_grid_movement_enabled: bool = true
var _last_body_pos_valid: bool = false
var _last_body_pos: Vector3 = Vector3.ZERO


func _ready() -> void:
	if Engine.is_editor_hint():
		update_configuration_warnings()
		return
	_connect_source_area()
	if sync_party_grid_from_body and disable_grid_movement_while_active:
		var map_dir := _get_autoload("MapDirector")
		if map_dir != null:
			_saved_grid_movement_enabled = bool(map_dir.get("grid_movement_enabled"))
			map_dir.set("grid_movement_enabled", false)
			_grid_movement_disabled_by_us = true
	set_physics_process(sync_party_grid_from_body)
	set_process_unhandled_input(trigger_mode == TriggerMode.ON_INTERACT_INSIDE)


func _exit_tree() -> void:
	_disconnect_source_area()
	if _grid_movement_disabled_by_us:
		_grid_movement_disabled_by_us = false
		var map_dir := _get_autoload("MapDirector")
		if map_dir != null:
			map_dir.set("grid_movement_enabled", _saved_grid_movement_enabled)


func _get_autoload(node_name: String) -> Node:
	if not is_inside_tree():
		return null
	return get_node_or_null("/root/" + node_name)


func _resolve_source_area() -> Node:
	if source_area.is_empty():
		return null
	return get_node_or_null(source_area)


func _connect_source_area() -> void:
	var area := _resolve_source_area()
	if area == null:
		return
	_area_node = area
	if detect_bodies:
		if area.has_signal("body_entered") and not area.is_connected("body_entered", _on_body_entered):
			area.connect("body_entered", _on_body_entered)
		if area.has_signal("body_exited") and not area.is_connected("body_exited", _on_body_exited):
			area.connect("body_exited", _on_body_exited)
	if detect_areas:
		if area.has_signal("area_entered") and not area.is_connected("area_entered", _on_area_entered):
			area.connect("area_entered", _on_area_entered)
		if area.has_signal("area_exited") and not area.is_connected("area_exited", _on_area_exited):
			area.connect("area_exited", _on_area_exited)


func _disconnect_source_area() -> void:
	if _area_node == null or not is_instance_valid(_area_node):
		_area_node = null
		return
	if _area_node.has_signal("body_entered") and _area_node.is_connected("body_entered", _on_body_entered):
		_area_node.disconnect("body_entered", _on_body_entered)
	if _area_node.has_signal("body_exited") and _area_node.is_connected("body_exited", _on_body_exited):
		_area_node.disconnect("body_exited", _on_body_exited)
	if _area_node.has_signal("area_entered") and _area_node.is_connected("area_entered", _on_area_entered):
		_area_node.disconnect("area_entered", _on_area_entered)
	if _area_node.has_signal("area_exited") and _area_node.is_connected("area_exited", _on_area_exited):
		_area_node.disconnect("area_exited", _on_area_exited)
	_area_node = null


func _matches_group(source: Node) -> bool:
	if source == null or not is_instance_valid(source):
		return false
	if String(required_group).is_empty():
		return true
	return source.is_in_group(required_group)


func _prune_occupants() -> void:
	var stale: Array = []
	for k in _occupants.keys():
		var obj: Variant = _occupants[k]
		if obj == null or not is_instance_valid(obj):
			stale.append(k)
	for k in stale:
		_occupants.erase(k)


func is_occupied() -> bool:
	_prune_occupants()
	return not _occupants.is_empty()


func get_occupant_count() -> int:
	_prune_occupants()
	return _occupants.size()


func reset_one_shot() -> void:
	_fired_once = false


func _on_body_entered(body: Node) -> void:
	notify_entered(body)


func _on_body_exited(body: Node) -> void:
	notify_exited(body)


func _on_area_entered(area: Node) -> void:
	notify_entered(area)


func _on_area_exited(area: Node) -> void:
	notify_exited(area)


func notify_entered(source: Node) -> void:
	if not _matches_group(source):
		return
	_prune_occupants()
	var oid := source.get_instance_id()
	var was_present := _occupants.has(oid)
	var prev_count := _occupants.size()
	_occupants[oid] = source
	if not was_present:
		occupancy_changed.emit(true, _occupants.size())
	trigger_entered.emit(source)
	if trigger_mode == TriggerMode.ON_ENTER or trigger_mode == TriggerMode.ON_ENTER_AND_EXIT:
		trigger_now(source)
	elif prev_count == 0 and trigger_mode == TriggerMode.ON_INTERACT_INSIDE:
		# Ready for player interaction input while inside.
		pass


func notify_exited(source: Node) -> void:
	if source == null:
		return
	_prune_occupants()
	var oid := source.get_instance_id()
	if not _occupants.has(oid) and not _matches_group(source):
		return
	var removed := _occupants.erase(oid)
	var now_count := _occupants.size()
	if removed:
		occupancy_changed.emit(now_count > 0, now_count)
	trigger_exited.emit(source)
	if trigger_action == TriggerAction.SET_FLAG and reset_flag_on_exit and now_count == 0:
		if _passes_guards(false) and _passes_required_flag():
			_write_action_flag(not enter_flag_value)
	if trigger_mode == TriggerMode.ON_EXIT or trigger_mode == TriggerMode.ON_ENTER_AND_EXIT:
		trigger_now(source)


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or trigger_mode != TriggerMode.ON_INTERACT_INSIDE:
		return
	if not is_occupied() or String(interact_action).is_empty():
		return
	if event != null and event.is_action_pressed(interact_action):
		var first_src: Node = null
		for v in _occupants.values():
			if v is Node and is_instance_valid(v):
				first_src = v as Node
				break
		if trigger_now(first_src):
			var vp := get_viewport()
			if vp != null:
				vp.set_input_as_handled()


func _passes_guards(check_cooldown: bool = true) -> bool:
	if one_shot and _fired_once:
		return false
	if check_cooldown and cooldown_sec > 0.0 and _last_trigger_msec >= 0:
		var elapsed_sec := float(Time.get_ticks_msec() - _last_trigger_msec) / 1000.0
		if elapsed_sec < cooldown_sec:
			return false
	var ev_dir := _get_autoload("EventDirector")
	if ignore_when_event_busy and ev_dir != null and ev_dir.has_method("is_busy") and bool(ev_dir.call("is_busy")):
		return false
	var menu := _get_autoload("MenuStack")
	if ignore_when_menu_open and menu != null and menu.has_method("has_active_menu") and bool(menu.call("has_active_menu")):
		return false
	var reg := _get_autoload("GameRegistry")
	if ignore_when_noclip and reg != null and reg.has_method("is_debug_noclip_active") and bool(reg.call("is_debug_noclip_active")):
		return false
	return true


func _passes_required_flag() -> bool:
	var reg := _get_autoload("GameRegistry")
	if reg == null:
		return required_flag_key.is_empty() and required_switch_id <= 0
	if not required_flag_key.is_empty() and reg.has_method("get_flag"):
		if bool(reg.call("get_flag", required_flag_key)) != required_flag_value:
			return false
	if required_switch_id > 0 and reg.has_method("get_switch"):
		if bool(reg.call("get_switch", required_switch_id)) != required_flag_value:
			return false
	return true


func _write_action_flag(value: bool) -> void:
	var reg := _get_autoload("GameRegistry")
	if reg == null:
		return
	if not action_flag_key.is_empty() and reg.has_method("set_flag"):
		reg.call("set_flag", action_flag_key, value)
	if action_switch_id > 0 and reg.has_method("set_switch"):
		reg.call("set_switch", action_switch_id, value)


func _read_action_flag() -> bool:
	var reg := _get_autoload("GameRegistry")
	if reg == null:
		return false
	if not action_flag_key.is_empty() and reg.has_method("get_flag"):
		return bool(reg.call("get_flag", action_flag_key))
	if action_switch_id > 0 and reg.has_method("get_switch"):
		return bool(reg.call("get_switch", action_switch_id))
	return false


func trigger_now(source: Node = null) -> bool:
	if not _passes_guards(true) or not _passes_required_flag():
		return false
	_last_trigger_msec = Time.get_ticks_msec()
	if one_shot:
		_fired_once = true
	trigger_activated.emit(source)

	match trigger_action:
		TriggerAction.SET_FLAG:
			_write_action_flag(enter_flag_value)
		TriggerAction.TOGGLE_FLAG:
			_write_action_flag(not _read_action_flag())
		TriggerAction.EXECUTE_EVENT_NODE:
			var ev_node := get_node_or_null(target_event_node) if not target_event_node.is_empty() else null
			var ev_dir := _get_autoload("EventDirector")
			if ev_node != null and ev_dir != null and ev_dir.has_method("execute_event_node"):
				ev_dir.call("execute_event_node", ev_node)
		TriggerAction.CALL_MAP_EVENT:
			var ev_dir2 := _get_autoload("EventDirector")
			if target_event_id > 0 and ev_dir2 != null and ev_dir2.has_method("call_map_event"):
				ev_dir2.call("call_map_event", target_event_id, maxi(1, target_event_page))
		TriggerAction.PLAY_CUTSCENE_HOOK:
			var hook := get_node_or_null(target_cutscene_hook) if not target_cutscene_hook.is_empty() else null
			if hook != null and hook.has_method("play_cutscene"):
				hook.call("play_cutscene", target_cutscene_animation)
			elif not target_cutscene_hook_id.is_empty():
				var ev_dir3 := _get_autoload("EventDirector")
				if ev_dir3 != null and ev_dir3.has_method("play_cutscene_hook"):
					ev_dir3.call("play_cutscene_hook", target_cutscene_hook_id, target_cutscene_animation)
		TriggerAction.CHANGE_MAP:
			var map_dir := _get_autoload("MapDirector")
			if map_dir != null and map_dir.has_method("change_map"):
				map_dir.call("change_map", target_map_id, target_spawn_tile, target_transition, target_facing)
	return true


# --- Player Physics Sync (2D / 3D / HD-2D) ---

func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint() or not sync_party_grid_from_body:
		return
	sync_body_to_party_now()


func _resolve_synced_body() -> Node:
	if not synced_body_path.is_empty():
		return get_node_or_null(synced_body_path)
	return get_parent()


static func _vec2_to_ps1_facing(dir: Vector2) -> int:
	if dir.length_squared() < 0.0001:
		return -1
	if absf(dir.x) >= absf(dir.y):
		return 1 if dir.x > 0.0 else 3
	return 2 if dir.y > 0.0 else 0


func sync_body_to_party_now() -> bool:
	var body := _resolve_synced_body()
	var party := _get_autoload("PartyCaterpillar")
	if body == null or not is_instance_valid(body) or party == null or not party.has_method("sync_external_leader_tile"):
		return false

	var tile := Vector2i.ZERO
	var cur_pos := Vector3.ZERO
	var move_dir := Vector2.ZERO
	var has_pos := false

	if body is Node3D:
		has_pos = true
		var p3 := (body as Node3D).global_position if body.is_inside_tree() else (body as Node3D).position
		cur_pos = p3
		var ts3 := maxf(0.001, world_3d_tile_size)
		tile = Vector2i(int(floor(p3.x / ts3)), int(floor(p3.z / ts3)))
		if update_party_facing_from_velocity:
			var vel3: Variant = body.get(&"velocity")
			if typeof(vel3) == TYPE_VECTOR3:
				move_dir = Vector2((vel3 as Vector3).x, (vel3 as Vector3).z)
			elif _last_body_pos_valid:
				move_dir = Vector2(p3.x - _last_body_pos.x, p3.z - _last_body_pos.z)
	elif body is Node2D:
		has_pos = true
		var p2 := (body as Node2D).global_position if body.is_inside_tree() else (body as Node2D).position
		cur_pos = Vector3(p2.x, p2.y, 0.0)
		var ts2 := maxf(0.001, grid_tile_size)
		tile = Vector2i(int(floor(p2.x / ts2)), int(floor(p2.y / ts2)))
		if update_party_facing_from_velocity:
			var vel2: Variant = body.get(&"velocity")
			if typeof(vel2) == TYPE_VECTOR2:
				move_dir = vel2 as Vector2
			elif _last_body_pos_valid:
				move_dir = Vector2(p2.x - _last_body_pos.x, p2.y - _last_body_pos.y)

	if not has_pos:
		return false

	_last_body_pos = cur_pos
	_last_body_pos_valid = true
	var facing := _vec2_to_ps1_facing(move_dir) if update_party_facing_from_velocity else -1
	var changed := bool(party.call("sync_external_leader_tile", tile, facing, emit_step_completed_on_tile_change, false))
	if changed:
		synced_tile_changed.emit(tile, int(party.get("leader_facing")))
	return changed


func get_referenced_switches() -> Dictionary:
	var sw_set: Dictionary = {}
	for sid in [required_switch_id, action_switch_id]:
		if sid > 0:
			sw_set[sid] = true
	var tr_set: Dictionary = {}
	var reg := _get_autoload("GameRegistry")
	if reg != null and reg.has_method("get_flag_definition_by_key"):
		for fkey in [required_flag_key, action_flag_key]:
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
	if not sync_party_grid_from_body:
		var area := _resolve_source_area()
		if area == null:
			warnings.append("No source_area node found; assign an Area2D or Area3D.")
		elif not area.has_signal("body_entered") and not area.has_signal("area_entered"):
			warnings.append("source_area does not expose body_entered/area_entered signals.")
	if trigger_action == TriggerAction.SET_FLAG or trigger_action == TriggerAction.TOGGLE_FLAG:
		if action_flag_key.is_empty() and action_switch_id <= 0:
			warnings.append("Set action_flag_key or action_switch_id for flag trigger actions.")
	return warnings
