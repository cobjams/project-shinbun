@tool
class_name ShinbunEventPage
extends Resource
## Editable Godot Inspector representation of a single PS1 RPG Maker event page.

@export var page_index: int = 0

@export_group("Appearance")
@export_enum("none", "map_object", "builtin_char", "custom_char") var sprite_type: String = "none"
@export var sprite_id: int = 0
@export var sprite_file: String = ""
@export_enum("Up:0", "Right:1", "Down:2", "Left:3") var initial_facing: int = 2
@export_enum("Still:0", "Random:1", "Left/Right:2", "Up/Down:3", "Close Up:4", "Away:5", "Step Only:6", "Flashing:7") var move_type: int = 0
@export var fixed_facing: bool = false
@export var is_ghost: bool = false

@export_group("Trigger")
@export_enum("none", "touch", "check", "use_item") var trigger_kind: String = "none"
@export var trigger_byte: int = 0
@export var trigger_dir_mask: int = 0
@export var required_item_id: int = 0

@export_group("Conditions & Execution")
@export var conditions: Array = []
@export var handler_method: String = ""


func resolve_trigger_byte() -> int:
	if trigger_byte > 0:
		return trigger_byte
	var base := 0
	match trigger_kind:
		"touch":
			base = 1
		"check":
			base = 2
		"use_item":
			base = 4
	base |= (trigger_dir_mask & 0x78)
	if is_ghost:
		base |= 0x80
	return base


func to_dict() -> Dictionary:
	return {
		"page_index": page_index,
		"sprite_type": sprite_type,
		"sprite_id": sprite_id,
		"sprite_file": sprite_file,
		"initial_facing": initial_facing,
		"move_type": move_type,
		"fixed_facing": fixed_facing,
		"trigger_kind": trigger_kind,
		"trigger_byte": resolve_trigger_byte(),
		"trigger_dir_mask": trigger_dir_mask,
		"is_ghost": is_ghost,
		"required_item_id": required_item_id,
		"conditions": conditions.duplicate(true),
		"func_name": handler_method,
	}
