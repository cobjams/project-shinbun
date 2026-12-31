@tool
@icon("res://addons/shinbun_runtime/icons/treasure_chest.svg")
class_name TreasureChest
extends "res://addons/shinbun_runtime/nodes/ShinbunEvent.gd"
## Reusable Inspector-driven treasure chest / pickup event node.

signal opened(reward_item: Resource, reward_gold: int)

const _ItemData := preload("res://addons/shinbun_runtime/resources/ItemData.gd")

@export_group("Treasure Settings")
@export var treasure_switch_id: int = 0
@export var reward_item: _ItemData = null
@export var reward_item_id: int = 0
@export var reward_gold: int = 0
@export var set_switch_id: int = 0
@export var open_sfx_id: int = 0
@export var open_sfx_pitch: int = 10
@export var play_sfx_after_message: bool = false
@export var open_messages: PackedStringArray = PackedStringArray()
@export var open_message_style: int = 0

@export_group("Effects & Flags")
@export var set_flag_key: String = ""
@export var clear_flag_key: String = ""

@export_group("Closed State")
@export var closed_page_index: int = 1
@export_enum("none", "map_object", "builtin_char", "custom_char") var closed_sprite_type: String = "none":
	set(val):
		if closed_sprite_type == val:
			return
		closed_sprite_type = val
		if Engine.is_editor_hint():
			queue_redraw()
@export var closed_sprite_id: int = 0:
	set(val):
		if closed_sprite_id == val:
			return
		closed_sprite_id = val
		if Engine.is_editor_hint():
			queue_redraw()
@export var closed_sprite_file: String = "":
	set(val):
		if closed_sprite_file == val:
			return
		closed_sprite_file = val
		if Engine.is_editor_hint():
			queue_redraw()
@export_enum("Up:0", "Right:1", "Down:2", "Left:3") var closed_facing: int = 2:
	set(val):
		if closed_facing == val:
			return
		closed_facing = val
		if Engine.is_editor_hint():
			queue_redraw()
@export_enum("Still:0", "Random:1", "Left/Right:2", "Up/Down:3", "Close Up:4", "Away:5", "Step Only:6", "Flashing:7") var closed_move_type: int = 0
@export var closed_fixed_facing: bool = false
@export var closed_is_ghost: bool = false:
	set(val):
		if closed_is_ghost == val:
			return
		closed_is_ghost = val
		if Engine.is_editor_hint():
			queue_redraw()
@export_enum("none", "touch", "check", "use_item") var closed_trigger_kind: String = "check"
@export var closed_trigger_byte: int = 0
@export var closed_trigger_dir_mask: int = 0
@export var closed_required_item_id: int = 0
@export var closed_conditions: Array[_EventCondition] = []

@export_group("Opened State")
@export var opened_page_index: int = 0
@export_enum("none", "map_object", "builtin_char", "custom_char") var opened_sprite_type: String = "none":
	set(val):
		if opened_sprite_type == val:
			return
		opened_sprite_type = val
		if Engine.is_editor_hint():
			queue_redraw()
@export var opened_sprite_id: int = 0:
	set(val):
		if opened_sprite_id == val:
			return
		opened_sprite_id = val
		if Engine.is_editor_hint():
			queue_redraw()
@export var opened_sprite_file: String = "":
	set(val):
		if opened_sprite_file == val:
			return
		opened_sprite_file = val
		if Engine.is_editor_hint():
			queue_redraw()
@export_enum("Up:0", "Right:1", "Down:2", "Left:3") var opened_facing: int = 2:
	set(val):
		if opened_facing == val:
			return
		opened_facing = val
		if Engine.is_editor_hint():
			queue_redraw()
@export_enum("Still:0", "Random:1", "Left/Right:2", "Up/Down:3", "Close Up:4", "Away:5", "Step Only:6", "Flashing:7") var opened_move_type: int = 0
@export var opened_fixed_facing: bool = false
@export var opened_is_ghost: bool = false:
	set(val):
		if opened_is_ghost == val:
			return
		opened_is_ghost = val
		if Engine.is_editor_hint():
			queue_redraw()
@export_enum("none", "touch", "check", "use_item") var opened_trigger_kind: String = "none"
@export var opened_trigger_byte: int = 0
@export var opened_trigger_dir_mask: int = 0
@export var opened_required_item_id: int = 0
@export var opened_extra_conditions: Array[_EventCondition] = []


func _init() -> void:
	is_treasure = true


func set_closed_conditions_from_dicts(raw_list: Array) -> void:
	closed_conditions = dicts_to_conditions(raw_list)


func set_opened_extra_conditions_from_dicts(raw_list: Array) -> void:
	opened_extra_conditions = dicts_to_conditions(raw_list)


func get_event_kind() -> String:
	return "treasure_chest"


func get_event_display_tag() -> String:
	return "TreasureChest"


func get_editor_badge_color() -> Color:
	return Color(0.98, 0.80, 0.24, 1.0)


func get_editor_badge_label() -> String:
	return "T"


func get_resolved_reward_item_id() -> int:
	if reward_item != null and int(reward_item.id) > 0:
		return int(reward_item.id)
	return reward_item_id


func get_effective_page_dicts() -> Array[Dictionary]:
	var opened_conds: Array = []
	if treasure_switch_id > 0:
		opened_conds.append({"type": "switch_on", "switch_id": treasure_switch_id})
	for extra_c in conditions_to_dicts(opened_extra_conditions):
		opened_conds.append(extra_c)
	var opened_pg := _make_page_dict(
		opened_page_index,
		opened_sprite_type,
		opened_sprite_id,
		opened_sprite_file,
		opened_facing,
		opened_move_type,
		opened_fixed_facing,
		opened_is_ghost,
		opened_trigger_kind,
		opened_trigger_byte,
		opened_trigger_dir_mask,
		opened_required_item_id,
		opened_conds,
		""
	)
	var closed_pg := _make_page_dict(
		closed_page_index,
		closed_sprite_type,
		closed_sprite_id,
		closed_sprite_file,
		closed_facing,
		closed_move_type,
		closed_fixed_facing,
		closed_is_ghost,
		closed_trigger_kind,
		closed_trigger_byte,
		closed_trigger_dir_mask,
		closed_required_item_id,
		closed_conditions,
		""
	)
	return [opened_pg, closed_pg]


func has_custom_page_execution(p_index: int) -> bool:
	return p_index == closed_page_index


func execute_page(p_index: int, _map_node: Node2D) -> void:
	if p_index != closed_page_index:
		return
	if open_sfx_id > 0 and not play_sfx_after_message:
		await EventDirector.pace_sfx_command(open_sfx_id, open_sfx_pitch)
	for msg in open_messages:
		await MenuStack.show_message(String(msg), open_message_style)
	if open_sfx_id > 0 and play_sfx_after_message:
		await EventDirector.pace_sfx_command(open_sfx_id, open_sfx_pitch)
	var iid := get_resolved_reward_item_id()
	if iid > 0:
		GameRegistry.add_item(iid, 1)
	if reward_gold != 0:
		GameRegistry.change_currency(reward_gold)
	if set_switch_id > 0:
		GameRegistry.set_switch(set_switch_id, true)
	if not set_flag_key.is_empty():
		GameRegistry.set_flag(set_flag_key, true)
	if not clear_flag_key.is_empty():
		GameRegistry.set_flag(clear_flag_key, false)
	var resolved_item: Resource = reward_item
	if resolved_item == null and iid > 0:
		resolved_item = GameRegistry.item_resources_by_id.get(iid, null) as Resource
	opened.emit(resolved_item, reward_gold)


func get_referenced_switches() -> Dictionary:
	return _build_referenced_switches(
		[set_switch_id],
		[treasure_switch_id],
		[set_flag_key, clear_flag_key]
	)


func get_inspector_summary_lines(p_index: int) -> Array[String]:
	if p_index == opened_page_index:
		return ["(Opened state)"]
	var lines: Array[String] = []
	if open_sfx_id > 0 and not play_sfx_after_message:
		lines.append("Play SFX #%d (pitch %d)" % [open_sfx_id, open_sfx_pitch])
	for msg in open_messages:
		lines.append("Message (style %d): \"%s\"" % [open_message_style, String(msg).replace("\n", " / ")])
	if open_sfx_id > 0 and play_sfx_after_message:
		lines.append("Play SFX #%d (pitch %d)" % [open_sfx_id, open_sfx_pitch])
	var iid := get_resolved_reward_item_id()
	if iid > 0:
		var iname := String(reward_item.name) if (reward_item != null and not String(reward_item.name).is_empty()) else ("Item#%d" % iid)
		lines.append("Give Item: %s (#%d) x1" % [iname, iid])
	if reward_gold != 0:
		lines.append("Change Currency: %+d" % reward_gold)
	if set_switch_id > 0:
		lines.append("Switch #%d = ON" % set_switch_id)
	if not set_flag_key.is_empty():
		lines.append("Flag \"%s\" = ON" % set_flag_key)
	if not clear_flag_key.is_empty():
		lines.append("Flag \"%s\" = OFF" % clear_flag_key)
	return lines
