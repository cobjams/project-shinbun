@tool
class_name ClassData
extends Resource
## Typed Godot Inspector resource representing a decoded PS1 RPG Maker class/skill record.

@export_group("Identity")
@export var id: int = 0
@export var physical_index: int = 0
@export var name: String = ""
@export var ability_id: int = 0

@export_group("Growth & Special Attacks")
@export var stat_mods: Array[int] = []
@export var s_atk_learns: Array[int] = []
@export var s_atk_learns_by_lv: Array[int] = []

@export_group("Requirements")
@export var req_level: int = 0
@export var req_stats: Array[int] = []
@export var req_item_id: int = 0
@export var req_prev_skill_id: int = 0
@export var req_switch_id: int = 0
@export var eligible_hero_mask: int = 0

@export_group("Raw Data")
@export var raw_params: Array[int] = []


func to_dict() -> Dictionary:
	return {
		"id": id,
		"physical_index": physical_index,
		"name": name,
		"ability_id": ability_id,
		"stat_mods": Array(stat_mods),
		"s_atk_learns": Array(s_atk_learns),
		"s_atk_learns_by_lv": Array(s_atk_learns_by_lv),
		"req_level": req_level,
		"req_stats": Array(req_stats),
		"req_item_id": req_item_id,
		"req_prev_skill_id": req_prev_skill_id,
		"req_switch_id": req_switch_id,
		"eligible_hero_mask": eligible_hero_mask,
		"raw_params": Array(raw_params),
	}
