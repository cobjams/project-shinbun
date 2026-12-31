@tool
@icon("res://addons/shinbun_runtime/icons/flag_listener.svg")
class_name FlagListener
extends Node
## Opt-in composition bridge connecting GameRegistry flags/switches to native Godot nodes
## (PointLight2D, GPUParticles2D, Area2D, AnimationPlayer, shaders, 3D lights, or custom scripts).

signal state_changed(active: bool)
signal became_true()
signal became_false()

enum SourceMode {
	FLAG_KEY = 0,
	SWITCH_ID = 1,
	TREASURE_SWITCH_ID = 2,
}

enum ActionMode {
	SIGNALS_ONLY = 0,
	TOGGLE_VISIBLE = 1,
	TOGGLE_ENABLED = 2,
	TOGGLE_PROCESS_MODE = 3,
	SET_PROPERTY = 4,
	CALL_METHODS = 5,
	PLAY_ANIMATION = 6,
}

@export_group("Flag Source")
@export var source_mode: SourceMode = SourceMode.FLAG_KEY:
	set(val):
		source_mode = val
		update_configuration_warnings()
@export var flag_key: String = "":
	set(val):
		flag_key = val
		update_configuration_warnings()
@export var switch_id: int = 0:
	set(val):
		switch_id = val
		update_configuration_warnings()
@export var invert: bool = false
@export var sync_on_ready: bool = true
@export var sync_on_game_loaded: bool = true
@export var emit_signals_on_ready: bool = true

@export_group("Target Binding")
@export var target_node: NodePath = NodePath(".."):
	set(val):
		target_node = val
		update_configuration_warnings()
@export var additional_targets: Array[NodePath] = []
@export var action_mode: ActionMode = ActionMode.SIGNALS_ONLY:
	set(val):
		action_mode = val
		update_configuration_warnings()

@export_group("Property / Method / Animation Options")
@export var target_property: StringName = &"":
	set(val):
		target_property = val
		update_configuration_warnings()
## Godot Variant literal expression parsed via str_to_var() (falls back to raw string).
@export var value_when_true: String = "true"
## Godot Variant literal expression parsed via str_to_var() (falls back to raw string).
@export var value_when_false: String = "false"
@export var method_when_true: StringName = &""
@export var method_when_false: StringName = &""
@export var anim_when_true: StringName = &""
@export var anim_when_false: StringName = &""

var _initialized: bool = false
var _last_state: bool = false
var _registry: Node = null


static func parse_property_value(raw_text: String) -> Variant:
	var trimmed := raw_text.strip_edges()
	if trimmed.is_empty():
		return ""
	if trimmed == "null":
		return null
	var parsed: Variant = str_to_var(trimmed)
	if parsed != null:
		return parsed
	return raw_text


func _ready() -> void:
	if Engine.is_editor_hint():
		update_configuration_warnings()
		return
	_connect_registry()
	if sync_on_ready:
		sync_now(emit_signals_on_ready)


func _exit_tree() -> void:
	_disconnect_registry()


func _get_registry() -> Node:
	if _registry != null and is_instance_valid(_registry):
		return _registry
	if is_inside_tree():
		_registry = get_node_or_null("/root/GameRegistry")
	return _registry


func _connect_registry() -> void:
	var reg := _get_registry()
	if reg == null:
		return
	if reg.has_signal("flag_changed") and not reg.is_connected("flag_changed", _on_flag_changed):
		reg.connect("flag_changed", _on_flag_changed)
	if reg.has_signal("switch_changed") and not reg.is_connected("switch_changed", _on_switch_changed):
		reg.connect("switch_changed", _on_switch_changed)
	if reg.has_signal("treasure_switch_changed") and not reg.is_connected("treasure_switch_changed", _on_treasure_switch_changed):
		reg.connect("treasure_switch_changed", _on_treasure_switch_changed)
	if reg.has_signal("game_loaded") and not reg.is_connected("game_loaded", _on_game_loaded):
		reg.connect("game_loaded", _on_game_loaded)
	if reg.has_signal("system_loaded") and not reg.is_connected("system_loaded", _on_system_loaded):
		reg.connect("system_loaded", _on_system_loaded)


func _disconnect_registry() -> void:
	if _registry == null or not is_instance_valid(_registry):
		_registry = null
		return
	if _registry.has_signal("flag_changed") and _registry.is_connected("flag_changed", _on_flag_changed):
		_registry.disconnect("flag_changed", _on_flag_changed)
	if _registry.has_signal("switch_changed") and _registry.is_connected("switch_changed", _on_switch_changed):
		_registry.disconnect("switch_changed", _on_switch_changed)
	if _registry.has_signal("treasure_switch_changed") and _registry.is_connected("treasure_switch_changed", _on_treasure_switch_changed):
		_registry.disconnect("treasure_switch_changed", _on_treasure_switch_changed)
	if _registry.has_signal("game_loaded") and _registry.is_connected("game_loaded", _on_game_loaded):
		_registry.disconnect("game_loaded", _on_game_loaded)
	if _registry.has_signal("system_loaded") and _registry.is_connected("system_loaded", _on_system_loaded):
		_registry.disconnect("system_loaded", _on_system_loaded)
	_registry = null


func evaluate_flag() -> bool:
	var reg := _get_registry()
	var raw_val := false
	if reg != null:
		match source_mode:
			SourceMode.FLAG_KEY:
				if not flag_key.is_empty() and reg.has_method("get_flag"):
					raw_val = bool(reg.call("get_flag", flag_key))
			SourceMode.SWITCH_ID:
				if switch_id > 0 and reg.has_method("get_switch"):
					raw_val = bool(reg.call("get_switch", switch_id))
			SourceMode.TREASURE_SWITCH_ID:
				if switch_id > 0 and reg.has_method("get_treasure_switch"):
					raw_val = bool(reg.call("get_treasure_switch", switch_id))
	return (not raw_val) if invert else raw_val


func get_current_state() -> bool:
	return _last_state if _initialized else evaluate_flag()


func sync_now(emit_signals: bool = true) -> bool:
	var active := evaluate_flag()
	var changed := (not _initialized) or (active != _last_state)
	_initialized = true
	_last_state = active
	_apply_to_targets(active)
	if emit_signals and changed:
		state_changed.emit(active)
		if active:
			became_true.emit()
		else:
			became_false.emit()
	return active


func _on_flag_changed(changed_key: String, _value: bool) -> void:
	if source_mode == SourceMode.FLAG_KEY and changed_key == flag_key:
		_sync_if_changed()
		return
	var reg := _get_registry()
	if reg != null and switch_id > 0 and source_mode != SourceMode.FLAG_KEY and reg.has_method("get_flag_definition_by_key"):
		var def: Variant = reg.call("get_flag_definition_by_key", changed_key)
		if def is Resource:
			var is_tr := (String((def as Resource).get("flag_namespace")) == "treasure")
			if int((def as Resource).get("id")) == switch_id and is_tr == (source_mode == SourceMode.TREASURE_SWITCH_ID):
				_sync_if_changed()


func _on_switch_changed(changed_id: int, _value: bool) -> void:
	if source_mode == SourceMode.SWITCH_ID and changed_id == switch_id:
		_sync_if_changed()
		return
	if source_mode == SourceMode.FLAG_KEY and _matches_flag_key_id(changed_id, false):
		_sync_if_changed()


func _on_treasure_switch_changed(changed_id: int, _value: bool) -> void:
	if source_mode == SourceMode.TREASURE_SWITCH_ID and changed_id == switch_id:
		_sync_if_changed()
		return
	if source_mode == SourceMode.FLAG_KEY and _matches_flag_key_id(changed_id, true):
		_sync_if_changed()


func _matches_flag_key_id(changed_id: int, is_treasure: bool) -> bool:
	if flag_key.is_empty():
		return false
	var reg := _get_registry()
	if reg == null or not reg.has_method("get_flag_definition_by_key"):
		return false
	var def: Variant = reg.call("get_flag_definition_by_key", flag_key)
	if not (def is Resource):
		return false
	var res := def as Resource
	return int(res.get("id")) == changed_id and (String(res.get("flag_namespace")) == "treasure") == is_treasure


func _on_game_loaded(_slot: int) -> void:
	if sync_on_game_loaded:
		_sync_if_changed()


func _on_system_loaded() -> void:
	if sync_on_ready:
		_sync_if_changed()


func _sync_if_changed() -> void:
	var active := evaluate_flag()
	if _initialized and active == _last_state:
		return
	_initialized = true
	_last_state = active
	_apply_to_targets(active)
	state_changed.emit(active)
	if active:
		became_true.emit()
	else:
		became_false.emit()


func _collect_targets() -> Array[Node]:
	var out: Array[Node] = []
	var seen: Dictionary = {}
	var paths: Array[NodePath] = []
	if not target_node.is_empty():
		paths.append(target_node)
	for extra in additional_targets:
		if not extra.is_empty():
			paths.append(extra)
	for p in paths:
		var node := get_node_or_null(p)
		if node != null and is_instance_valid(node) and not seen.has(node.get_instance_id()):
			seen[node.get_instance_id()] = true
			out.append(node)
	return out


func _apply_to_targets(active: bool) -> void:
	if action_mode == ActionMode.SIGNALS_ONLY:
		return
	var targets := _collect_targets()
	for target in targets:
		match action_mode:
			ActionMode.TOGGLE_VISIBLE:
				if typeof(target.get(&"visible")) == TYPE_BOOL:
					target.set(&"visible", active)
			ActionMode.TOGGLE_ENABLED:
				_apply_toggle_enabled(target, active)
			ActionMode.TOGGLE_PROCESS_MODE:
				target.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
			ActionMode.SET_PROPERTY:
				if not String(target_property).is_empty():
					var raw := value_when_true if active else value_when_false
					target.set(target_property, parse_property_value(raw))
			ActionMode.CALL_METHODS:
				var mname := method_when_true if active else method_when_false
				if not String(mname).is_empty() and target.has_method(mname):
					target.call(mname)
			ActionMode.PLAY_ANIMATION:
				var aname := anim_when_true if active else anim_when_false
				if not String(aname).is_empty() and target.has_method("play") and target.has_method("has_animation"):
					if bool(target.call("has_animation", aname)):
						target.call("play", aname)


func _apply_toggle_enabled(target: Node, active: bool) -> void:
	if typeof(target.get(&"emitting")) == TYPE_BOOL:
		target.set(&"emitting", active)
	elif typeof(target.get(&"enabled")) == TYPE_BOOL:
		target.set(&"enabled", active)
	elif typeof(target.get(&"monitoring")) == TYPE_BOOL:
		target.set(&"monitoring", active)
	elif typeof(target.get(&"disabled")) == TYPE_BOOL:
		target.set(&"disabled", not active)
	elif typeof(target.get(&"visible")) == TYPE_BOOL:
		target.set(&"visible", active)


func get_referenced_switches() -> Dictionary:
	var sw: Array[int] = []
	var tr: Array[int] = []
	match source_mode:
		SourceMode.SWITCH_ID:
			if switch_id > 0:
				sw.append(switch_id)
		SourceMode.TREASURE_SWITCH_ID:
			if switch_id > 0:
				tr.append(switch_id)
		SourceMode.FLAG_KEY:
			var reg := _get_registry()
			if reg != null and not flag_key.is_empty() and reg.has_method("get_flag_definition_by_key"):
				var def: Variant = reg.call("get_flag_definition_by_key", flag_key)
				if def is Resource:
					var fid := int((def as Resource).get("id"))
					if fid > 0:
						if String((def as Resource).get("flag_namespace")) == "treasure":
							tr.append(fid)
						else:
							sw.append(fid)
	return {"switches": sw, "treasure_switches": tr}


func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()
	if source_mode == SourceMode.FLAG_KEY and flag_key.is_empty():
		warnings.append("flag_key is empty; set a FlagRegistry key or custom flag name.")
	elif source_mode != SourceMode.FLAG_KEY and switch_id <= 0:
		warnings.append("switch_id must be greater than 0 for switch/treasure source modes.")
	if action_mode != ActionMode.SIGNALS_ONLY and _collect_targets().is_empty():
		warnings.append("No valid target node found; assign target_node or switch to SIGNALS_ONLY.")
	if action_mode == ActionMode.SET_PROPERTY and String(target_property).is_empty():
		warnings.append("target_property is empty for SET_PROPERTY action mode.")
	return warnings
