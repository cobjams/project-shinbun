@tool
class_name FlagDefinition
extends Resource
## Semantic metadata for a single PS1 RPG Maker switch or treasure flag.

@export var id: int = -1
@export_enum("switch", "treasure", "custom") var flag_namespace: String = "switch"
@export var key: String = ""
@export_enum("event_local", "map_local", "global", "treasure", "custom") var scope: String = "global"
@export var owner_map_id: int = -1
@export var owner_event_id: int = -1
@export_multiline var description: String = ""
@export var references: Array = []
