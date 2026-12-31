@tool
class_name EventCondition
extends Resource
## Typed Godot Inspector resource representing a single event page activation condition.

const _ItemData := preload("res://addons/shinbun_runtime/resources/ItemData.gd")
const _HeroData := preload("res://addons/shinbun_runtime/resources/HeroData.gd")

@export_enum(
	"switch_on",
	"switch_off",
	"flag_on",
	"flag_off",
	"has_item",
	"not_has_item",
	"hero_in_party",
	"hero_not_in_party",
	"gold_gte",
	"gold_lt",
	"party_size_eq",
	"party_size_ne",
	"system_flag_on",
	"system_flag_off"
) var condition_type: String = "switch_on"

@export var switch_id: int = 0
@export var flag_key: String = ""
@export var item: _ItemData = null
@export var item_id: int = 0
@export var hero: _HeroData = null
@export var hero_id: int = 0
@export var amount: int = 0
@export_enum(
	"Magic:0",
	"Level:1",
	"Head:2",
	"Body:3",
	"R Hand:4",
	"L Hand:5",
	"Access1:6",
	"Access2:7",
	"Skill:8",
	"Gold:9",
	"Monster:10"
) var system_flag: int = 0


func get_resolved_item_id() -> int:
	if item != null and int(item.id) > 0:
		return int(item.id)
	return item_id


func get_resolved_hero_id() -> int:
	if hero != null and int(hero.id) > 0:
		return int(hero.id)
	return hero_id


func to_dict() -> Dictionary:
	match condition_type:
		"switch_on", "switch_off":
			return {"type": condition_type, "switch_id": switch_id}
		"flag_on", "flag_off":
			return {"type": condition_type, "flag_key": flag_key}
		"has_item", "not_has_item":
			return {"type": condition_type, "item_id": get_resolved_item_id()}
		"hero_in_party", "hero_not_in_party":
			return {"type": condition_type, "hero_id": get_resolved_hero_id()}
		"gold_gte", "gold_lt":
			return {"type": condition_type, "amount": amount}
		"party_size_eq", "party_size_ne":
			return {"type": condition_type, "count": amount}
		"system_flag_on", "system_flag_off":
			return {"type": condition_type, "flag": system_flag}
	return {"type": condition_type}


static func from_dict(d: Dictionary) -> EventCondition:
	var ec := new()
	var ctype := String(d.get("type", "switch_on"))
	if not ctype.is_empty():
		ec.condition_type = ctype
	match ctype:
		"switch_on", "switch_off", "switch", "treasure_switch":
			if ctype == "switch":
				ec.condition_type = "switch_on"
			ec.switch_id = int(d.get("switch_id", d.get("id", 0)))
		"flag_on", "flag_off":
			ec.flag_key = String(d.get("flag_key", ""))
		"has_item", "not_has_item":
			var raw_item: Variant = d.get("item", null)
			if raw_item is _ItemData:
				ec.item = raw_item as _ItemData
				ec.item_id = int(ec.item.id)
			else:
				ec.item_id = int(d.get("item_id", 0))
		"hero_in_party", "hero_not_in_party":
			var raw_hero: Variant = d.get("hero", null)
			if raw_hero is _HeroData:
				ec.hero = raw_hero as _HeroData
				ec.hero_id = int(ec.hero.id)
			else:
				ec.hero_id = int(d.get("hero_id", 0))
		"gold_gte", "gold_lt":
			ec.amount = int(d.get("amount", 0))
		"party_size_eq", "party_size_ne":
			ec.amount = int(d.get("count", d.get("amount", 1)))
		"system_flag_on", "system_flag_off":
			ec.system_flag = int(d.get("flag", 0))
	return ec
