@tool
class_name HeroData
extends Resource
## Typed Godot Inspector resource representing a decoded PS1 RPG Maker hero record.

@export_group("Identity")
@export var id: int = 0
@export var physical_index: int = 0
@export var name: String = ""
@export var sprite_id: int = 0
@export var sprite_file: String = ""
@export var palette_var: int = 0
@export var initial_level: int = 1
@export var class_id: int = 1
@export var initial_class_name: String = "Default"

@export_group("Stats & Growth")
@export var base_stats: Dictionary = {}
@export var growth: Array[int] = []

@export_group("Equipment & Magic")
@export var initial_equip_ids: Array[int] = []
@export var initial_equip_slots: Dictionary = {}
@export var initial_equip_names: Array[String] = []
@export var initial_magic_ids: Array[int] = []
@export var learn_table: Array = []


func to_dict() -> Dictionary:
	return {
		"id": id,
		"physical_index": physical_index,
		"name": name,
		"sprite_id": sprite_id,
		"sprite_file": sprite_file,
		"palette_var": palette_var,
		"initial_level": initial_level,
		"class_id": class_id,
		"class_name": initial_class_name,
		"base_stats": base_stats.duplicate(true),
		"growth": Array(growth),
		"initial_equip_ids": Array(initial_equip_ids),
		"initial_equip_slots": initial_equip_slots.duplicate(true),
		"initial_equip_names": Array(initial_equip_names),
		"initial_magic_ids": Array(initial_magic_ids),
		"learn_table": learn_table.duplicate(true),
	}
