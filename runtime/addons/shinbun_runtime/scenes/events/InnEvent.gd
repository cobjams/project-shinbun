@tool
class_name InnEvent
extends "res://addons/shinbun_runtime/nodes/ShinbunEvent.gd"
## Reusable Inspector-driven inn event node.

@export_group("Inn Settings")
@export var inn_cost: int = 10
@export var greeting_messages: PackedStringArray = PackedStringArray()
@export var greeting_style: int = 0
@export var farewell_messages: PackedStringArray = PackedStringArray()
@export var farewell_style: int = 0
@export var inn_bgm_id: int = -1
@export var play_bgm_before_greeting: bool = false
@export_enum("none", "play_bgm", "restore_map_bgm", "recall_bgm") var exit_bgm_mode: String = "none"
@export var exit_bgm_id: int = 0

@export_group("Appearance & Trigger")
@export var page_index: int = 0
@export_enum("none", "map_object", "builtin_char", "custom_char") var sprite_type: String = "none"
@export var sprite_id: int = 0
@export var sprite_file: String = ""
@export_enum("Up:0", "Right:1", "Down:2", "Left:3") var initial_facing: int = 2
@export_enum("Still:0", "Random:1", "Left/Right:2", "Up/Down:3", "Close Up:4", "Away:5", "Step Only:6", "Flashing:7") var move_type: int = 0
@export var fixed_facing: bool = false
@export var is_ghost: bool = false
@export_enum("none", "touch", "check", "use_item") var trigger_kind: String = "check"
@export var trigger_byte: int = 0
@export var trigger_dir_mask: int = 0
@export var required_item_id: int = 0
@export var conditions: Array = []


func get_event_kind() -> String:
	return "inn"


func get_event_display_tag() -> String:
	return "InnEvent"


func get_editor_badge_color() -> Color:
	return Color(0.82, 0.56, 0.98, 1.0)


func get_editor_badge_label() -> String:
	return "I"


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
	if play_bgm_before_greeting and inn_bgm_id >= 0:
		AudioDirector.play_bgm(inn_bgm_id)
	for msg in greeting_messages:
		await MenuStack.show_message(String(msg), greeting_style)
	if not play_bgm_before_greeting and inn_bgm_id >= 0:
		AudioDirector.play_bgm(inn_bgm_id)
	await MenuStack.open_inn(inn_cost)
	match exit_bgm_mode:
		"play_bgm":
			AudioDirector.play_bgm(exit_bgm_id)
		"restore_map_bgm":
			AudioDirector.restore_map_bgm()
		"recall_bgm":
			AudioDirector.recall_bgm()
	for msg2 in farewell_messages:
		await MenuStack.show_message(String(msg2), farewell_style)


func get_inspector_summary_lines(_p_index: int) -> Array[String]:
	var lines: Array[String] = []
	if play_bgm_before_greeting and inn_bgm_id >= 0:
		lines.append("Play BGM #%d" % inn_bgm_id)
	for msg in greeting_messages:
		lines.append("Message (style %d): \"%s\"" % [greeting_style, String(msg).replace("\n", " / ")])
	if not play_bgm_before_greeting and inn_bgm_id >= 0:
		lines.append("Play BGM #%d" % inn_bgm_id)
	lines.append("Inn (cost %d)" % inn_cost)
	match exit_bgm_mode:
		"play_bgm":
			lines.append("Play BGM #%d" % exit_bgm_id)
		"restore_map_bgm":
			lines.append("Restore Map BGM")
		"recall_bgm":
			lines.append("Recall Saved BGM")
	for msg2 in farewell_messages:
		lines.append("Message (style %d): \"%s\"" % [farewell_style, String(msg2).replace("\n", " / ")])
	return lines
