@tool
class_name SystemDatabaseResource
extends Resource
## Editable Godot Inspector representation of decoded PS1 RPG Maker databases.

const _HeroData := preload("res://addons/shinbun_runtime/resources/HeroData.gd")
const _ClassData := preload("res://addons/shinbun_runtime/resources/ClassData.gd")
const _ItemData := preload("res://addons/shinbun_runtime/resources/ItemData.gd")
const _MagicData := preload("res://addons/shinbun_runtime/resources/MagicData.gd")
const _MonsterData := preload("res://addons/shinbun_runtime/resources/MonsterData.gd")

@export var game_title: String = ""
@export var engine_source: String = "PS1 RPG Maker (USA) [SLUS-00640]"
@export var terminology: Dictionary = {}
@export var title_edit: Dictionary = {}
@export var gameplay_edit: Dictionary = {}
@export var engine_formulas: Dictionary = {}
@export var audio_config: Dictionary = {}
@export var startup: Dictionary = {}
@export var credits: Dictionary = {}
@export var config: Dictionary = {}
@export var map_objects: Dictionary = {}
@export var custom_characters: Dictionary = {}
@export var global_l2_coords: Array = []
@export var map_directory: Array = []
@export var heroes: Array[_HeroData] = []
@export var classes: Array[_ClassData] = []
@export var items: Array[_ItemData] = []
@export var magics: Array[_MagicData] = []
@export var monsters: Array[_MonsterData] = []
@export var field_maps: Array = []
@export var encounter_zones: Array = []
