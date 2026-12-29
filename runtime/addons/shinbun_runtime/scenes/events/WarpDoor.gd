@tool
class_name WarpDoor
extends "res://addons/shinbun_runtime/nodes/ShinbunEvent.gd"
## Reusable Inspector-driven map/field warp door event node.

@export_group("Warp Destination")
@export var is_field_warp: bool = false
@export var target_map_id: int = 1
@export var target_tile: Vector2i = Vector2i.ZERO
@export var field_id: int = 1
@export var town_idx: int = 0
@export var transition: int = 0

@export_group("Effects & Flags")
@export var warp_sfx_id: int = 0
@export var warp_sfx_pitch: int = 10
@export var set_switch_id: int = 0
@export var clear_switch_id: int = 0

@export_group("Appearance & Trigger")
@export var page_index: int = 0
@export_enum("none", "map_object", "builtin_char", "custom_char") var sprite_type: String = "none"
@export var sprite_id: int = 0
@export var sprite_file: String = ""
@export_enum("Up:0", "Right:1", "Down:2", "Left:3") var initial_facing: int = 2
@export_enum("Still:0", "Random:1", "Left/Right:2", "Up/Down:3", "Close Up:4", "Away:5", "Step Only:6", "Flashing:7") var move_type: int = 0
@export var fixed_facing: bool = false
@export var is_ghost: bool = false
@export_enum("none", "touch", "check", "use_item") var trigger_kind: String = "touch"
@export var trigger_byte: int = 0
@export var trigger_dir_mask: int = 0
@export var required_item_id: int = 0
@export var conditions: Array = []


func get_event_kind() -> String:
	return "warp_door"


func get_event_display_tag() -> String:
	return "WarpDoor"


func get_editor_badge_color() -> Color:
	return Color(0.32, 0.72, 1.0, 1.0)


func get_editor_badge_label() -> String:
	return "W"


func get_effective_page_dicts() -> Array[Dictionary]:
	return [
		_make_page_dict(
			page_index,
			sprite_type,
			sprite_id,
			sprite_file,
			initial_facing,
			move_type,
			fixed_facing,
			is_ghost,
			trigger_kind,
			trigger_byte,
			trigger_dir_mask,
			required_item_id,
			conditions,
			""
		)
	]


func has_custom_page_execution(p_index: int) -> bool:
	return p_index == page_index


func execute_page(p_index: int, _map_node: Node2D) -> void:
	if p_index != page_index:
		return
	if set_switch_id > 0:
		GameRegistry.set_switch(set_switch_id, true)
	if clear_switch_id > 0:
		GameRegistry.set_switch(clear_switch_id, false)
	if warp_sfx_id > 0:
		await EventDirector.pace_sfx_command(warp_sfx_id, warp_sfx_pitch)
	if is_field_warp:
		await MapDirector.enter_field_map(field_id, town_idx, transition)
	else:
		await MapDirector.change_map(target_map_id, target_tile, transition)


func get_referenced_switches() -> Dictionary:
	var sw_set: Dictionary = {}
	var tr_set: Dictionary = {}
	_collect_condition_switches(conditions, is_treasure, sw_set, tr_set)
	if set_switch_id > 0:
		sw_set[set_switch_id] = true
	if clear_switch_id > 0:
		sw_set[clear_switch_id] = true
	return {
		"switches": _sorted_int_keys(sw_set),
		"treasure_switches": _sorted_int_keys(tr_set),
	}


func get_inspector_summary_lines(_p_index: int) -> Array[String]:
	var lines: Array[String] = []
	if set_switch_id > 0:
		lines.append("Switch #%d = ON" % set_switch_id)
	if clear_switch_id > 0:
		lines.append("Switch #%d = OFF" % clear_switch_id)
	if warp_sfx_id > 0:
		lines.append("Play SFX #%d (pitch %d)" % [warp_sfx_id, warp_sfx_pitch])
	if is_field_warp:
		lines.append("Enter Field Map #%d (Town #%d, trans %d)" % [field_id, town_idx, transition])
	else:
		lines.append("Teleport -> Map #%02d (%d, %d) trans %d" % [target_map_id, target_tile.x, target_tile.y, transition])
	return lines
