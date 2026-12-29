@tool
class_name MagicData
extends Resource
## Typed Godot Inspector resource representing a decoded PS1 RPG Maker magic/special-attack record.

@export_group("Identity")
@export var id: int = 0
@export var physical_index: int = 0
@export var name: String = ""
@export_enum("attack", "heal", "status") var magic_mode: String = "status"

@export_group("Effect & Cost")
@export var mp_cost: int = 0
@export var power: int = 0
@export var effect_id: int = 0
@export var effect_name: String = ""
@export var effect_type: int = 0
@export var target_flags: int = 0
@export var target_range: int = 0
@export var magic_class: int = 0
@export var element: int = 0
@export var is_special_attack: bool = false
@export var is_heal: bool = false
@export var is_satk: bool = false

@export_group("Presentation & Raw Data")
@export var verb_id: int = 0
@export var verb_template: String = "Cast %s!"
@export var anim_stages: Array = []
@export var anim_stages_hex: String = ""
@export var raw_params: Array[int] = []


func to_dict() -> Dictionary:
	return {
		"id": id,
		"physical_index": physical_index,
		"name": name,
		"magic_mode": magic_mode,
		"mp_cost": mp_cost,
		"power": power,
		"effect_id": effect_id,
		"effect_name": effect_name,
		"effect_type": effect_type,
		"target_flags": target_flags,
		"range": target_range,
		"magic_class": magic_class,
		"element": element,
		"is_special_attack": is_special_attack,
		"is_heal": is_heal,
		"is_satk": is_satk,
		"verb_id": verb_id,
		"verb_template": verb_template,
		"anim_stages": anim_stages.duplicate(true),
		"anim_stages_hex": anim_stages_hex,
		"raw_params": Array(raw_params),
	}
