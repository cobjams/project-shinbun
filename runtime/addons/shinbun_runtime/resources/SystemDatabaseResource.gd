@tool
class_name SystemDatabaseResource
extends Resource
## Editable Godot Inspector representation of decoded PS1 RPG Maker databases.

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
@export var heroes: Array = []
@export var classes: Array = []
@export var items: Array = []
@export var magics: Array = []
@export var monsters: Array = []
@export var field_maps: Array = []
@export var encounter_zones: Array = []
