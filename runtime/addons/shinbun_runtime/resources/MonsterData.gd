@tool
class_name MonsterData
extends Resource
## Typed Godot Inspector resource representing a decoded PS1 RPG Maker monster record.

@export_group("Identity & Visuals")
@export var id: int = 0
@export var physical_index: int = 0
@export var name: String = ""
@export var gfx_id: int = 0
@export var sprite_file: String = ""
@export var palette_idx: int = 0
@export var width: int = 72
@export var height: int = 120
@export var is_extra_large: bool = false
@export var is_custom: bool = false
@export var is_empty: bool = false
@export var reverse_180: bool = false
@export var attack_sub_type: int = 10

@export_group("Combat Stats")
@export var hp: int = 1
@export var mp: int = 0
@export var atk: int = 1
@export var def: int = 0
@export var agi: int = 1
@export var mdef: int = 0
@export var magic_class: int = 0
@export var magic_resist: Array[int] = [0, 0, 0, 0]

@export_group("Rewards & Drops")
@export var exp_reward: int = 0
@export var gold: int = 0
@export var drop_item_id: int = 0
@export var drop_item_name: String = "None"
@export var drop_rate_idx: int = 0
@export_range(0, 100) var drop_rate_pct: int = 0

@export_group("Traits & Actions")
@export var abilities_mask: int = 0
@export var actions_per_turn: int = 1
@export var no_crit: bool = false
@export var crit_up: bool = false
@export var miss_half: bool = false
@export var magic_2x: bool = false
@export var auto_ai: bool = false
@export var actions: Array[int] = []
@export var action_probs: Array[int] = []
@export var action_entries: Array = []


func to_dict() -> Dictionary:
	return {
		"id": id,
		"physical_index": physical_index,
		"name": name,
		"gfx_id": gfx_id,
		"sprite_file": sprite_file,
		"palette_idx": palette_idx,
		"width": width,
		"height": height,
		"is_extra_large": is_extra_large,
		"is_custom": is_custom,
		"is_empty": is_empty,
		"reverse_180": reverse_180,
		"attack_sub_type": attack_sub_type,
		"hp": hp,
		"mp": mp,
		"atk": atk,
		"def": def,
		"agi": agi,
		"mdef": mdef,
		"magic_class": magic_class,
		"magic_resist": Array(magic_resist),
		"exp": exp_reward,
		"gold": gold,
		"drop_item_id": drop_item_id,
		"drop_item_name": drop_item_name,
		"drop_rate_idx": drop_rate_idx,
		"drop_rate_pct": drop_rate_pct,
		"abilities_mask": abilities_mask,
		"actions_per_turn": actions_per_turn,
		"no_crit": no_crit,
		"crit_up": crit_up,
		"miss_half": miss_half,
		"magic_2x": magic_2x,
		"auto_ai": auto_ai,
		"actions": Array(actions),
		"action_probs": Array(action_probs),
		"action_entries": action_entries.duplicate(true),
	}
