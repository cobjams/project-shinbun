@tool
class_name ItemData
extends Resource
## Typed Godot Inspector resource representing a decoded PS1 RPG Maker item record.

@export_group("Identity")
@export var id: int = 0
@export var physical_index: int = 0
@export var name: String = ""
@export_enum("rhand", "body", "lhand", "head", "acc", "tool", "consumable", "key_item", "misc") var slot_kind: String = "misc"

@export_group("Economy & Power")
@export var price: int = 0
@export var power: int = 0
@export var item_type: int = 0
@export var sub_type: int = 0
@export var raw_type_byte: int = 0

@export_group("Durability & Flags")
@export var break_rate_idx: int = 0
@export_range(0, 100) var break_rate_pct: int = 0
@export var equip_mask: int = 0
@export var can_sell: bool = true
@export var can_drop: bool = true
@export var show_stats: bool = false
@export var cursed: bool = false

@export_group("Combat & Magic")
@export var attack_hits: int = 1
@export var attack_range: int = 0
@export var magic_class: int = 0
@export var attached_magic_id: int = 0

@export_group("Raw Data")
@export var raw_params: Array[int] = []


func to_dict() -> Dictionary:
	return {
		"id": id,
		"physical_index": physical_index,
		"name": name,
		"slot_kind": slot_kind,
		"price": price,
		"power": power,
		"item_type": item_type,
		"sub_type": sub_type,
		"type": raw_type_byte,
		"break_rate_idx": break_rate_idx,
		"break_rate_pct": break_rate_pct,
		"equip_mask": equip_mask,
		"can_sell": can_sell,
		"can_drop": can_drop,
		"show_stats": show_stats,
		"cursed": cursed,
		"attack_hits": attack_hits,
		"attack_range": attack_range,
		"magic_class": magic_class,
		"attached_magic_id": attached_magic_id,
		"raw_params": Array(raw_params),
	}
