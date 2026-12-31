@tool
@icon("res://addons/shinbun_runtime/icons/save_point.svg")
class_name SavePoint
extends "res://addons/shinbun_runtime/nodes/ShinbunEvent.gd"
## Reusable Inspector-driven save point event node.

signal save_menu_opened()
signal save_menu_closed()

@export_group("Save Point Settings")
@export var prompt_messages: PackedStringArray = PackedStringArray()
@export var prompt_style: int = 0
@export var confirm_yes_no: bool = false
@export var save_sfx_id: int = 0
@export var save_sfx_pitch: int = 10

@export_group("Effects & Flags")
@export var set_flag_key: String = ""
@export var clear_flag_key: String = ""

@export_group("Appearance & Trigger")
@export var page_index: int = 0
@export_enum("none", "map_object", "builtin_char", "custom_char") var sprite_type: String = "none":
	set(val):
		if sprite_type == val:
			return
		sprite_type = val
		if Engine.is_editor_hint():
			queue_redraw()
@export var sprite_id: int = 0:
	set(val):
		if sprite_id == val:
			return
		sprite_id = val
		if Engine.is_editor_hint():
			queue_redraw()
@export var sprite_file: String = "":
	set(val):
		if sprite_file == val:
			return
		sprite_file = val
		if Engine.is_editor_hint():
			queue_redraw()
@export_enum("Up:0", "Right:1", "Down:2", "Left:3") var initial_facing: int = 2:
	set(val):
		if initial_facing == val:
			return
		initial_facing = val
		if Engine.is_editor_hint():
			queue_redraw()
@export_enum("Still:0", "Random:1", "Left/Right:2", "Up/Down:3", "Close Up:4", "Away:5", "Step Only:6", "Flashing:7") var move_type: int = 0
@export var fixed_facing: bool = false
@export var is_ghost: bool = false:
	set(val):
		if is_ghost == val:
			return
		is_ghost = val
		if Engine.is_editor_hint():
			queue_redraw()
@export_enum("none", "touch", "check", "use_item") var trigger_kind: String = "check"
@export var trigger_byte: int = 0
@export var trigger_dir_mask: int = 0
@export var required_item_id: int = 0
@export var conditions: Array[_EventCondition] = []


func set_conditions_from_dicts(raw_list: Array) -> void:
	conditions = dicts_to_conditions(raw_list)


func get_event_kind() -> String:
	return "save_point"


func get_event_display_tag() -> String:
	return "SavePoint"


func get_editor_badge_color() -> Color:
	return Color(0.28, 0.90, 0.86, 1.0)


func get_editor_badge_label() -> String:
	return "S"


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
	for msg in prompt_messages:
		await MenuStack.show_message(String(msg), prompt_style)
	if confirm_yes_no:
		var choice: int = await MenuStack.show_choices(["Yes", "No"])
		if choice != 0:
			return
	if save_sfx_id > 0:
		await EventDirector.pace_sfx_command(save_sfx_id, save_sfx_pitch)
	save_menu_opened.emit()
	await MenuStack.open_save_menu()
	save_menu_closed.emit()
	if not set_flag_key.is_empty():
		GameRegistry.set_flag(set_flag_key, true)
	if not clear_flag_key.is_empty():
		GameRegistry.set_flag(clear_flag_key, false)


func get_referenced_switches() -> Dictionary:
	return _build_referenced_switches([], [], [set_flag_key, clear_flag_key])


func get_inspector_summary_lines(_p_index: int) -> Array[String]:
	var lines: Array[String] = []
	for msg in prompt_messages:
		lines.append("Message (style %d): \"%s\"" % [prompt_style, String(msg).replace("\n", " / ")])
	if confirm_yes_no:
		lines.append("Show Choices: \"Yes\", \"No\"")
	if save_sfx_id > 0:
		lines.append("Play SFX #%d (pitch %d)" % [save_sfx_id, save_sfx_pitch])
	lines.append("Open Save Point Menu")
	if not set_flag_key.is_empty():
		lines.append("Flag \"%s\" = ON" % set_flag_key)
	if not clear_flag_key.is_empty():
		lines.append("Flag \"%s\" = OFF" % clear_flag_key)
	return lines
