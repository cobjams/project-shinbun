extends Node2D
## PS1 RPG Maker PartyCaterpillar autoload.
## Manages 24x24 tile movement, configurable step timings, and an unrestricted
## breadcrumb follower queue supporting arbitrary party sizes.

signal step_started(tile_pos: Vector2i, facing: int)
signal step_completed(tile_pos: Vector2i, facing: int)

const PS1_DIRS: Array[Vector2i] = [
	Vector2i(0, -1),  # 0: Up
	Vector2i(1, 0),   # 1: Right
	Vector2i(0, 1),   # 2: Down
	Vector2i(-1, 0),  # 3: Left
]

@export_group("Grid & Movement Timing")
@export var tile_size: int = 24
@export var hero_step_duration_sec: float = 0.145
@export var fast_step_duration_sec: float = 0.095
@export var hero_repeat_interval_ms: int = 125

var leader_tile: Vector2i = Vector2i.ZERO
var leader_facing: int = 2
var is_stepping: bool = false
var breadcrumb_tiles: Array[Vector2i] = []
var breadcrumb_facings: Array[int] = []


func reset_trail(start_tile: Vector2i, facing: int = 2, follower_count: int = 16) -> void:
	leader_tile = start_tile
	leader_facing = facing & 3
	breadcrumb_tiles.clear()
	breadcrumb_facings.clear()
	var total := maxi(1, follower_count + 1)
	for _i in range(total):
		breadcrumb_tiles.append(start_tile)
		breadcrumb_facings.append(leader_facing)


func get_follower_tile(follower_index: int) -> Vector2i:
	if follower_index < 0:
		return leader_tile
	if follower_index < breadcrumb_tiles.size():
		return breadcrumb_tiles[follower_index]
	return breadcrumb_tiles[breadcrumb_tiles.size() - 1] if not breadcrumb_tiles.is_empty() else leader_tile


func get_follower_facing(follower_index: int) -> int:
	if follower_index >= 0 and follower_index < breadcrumb_facings.size():
		return breadcrumb_facings[follower_index]
	return leader_facing


func step_direction(move_dir: int, fast_mode: bool = false, target_node: Node2D = null) -> void:
	var dir_idx := move_dir & 3
	leader_facing = dir_idx
	if is_stepping:
		return
	var next_tile := leader_tile + PS1_DIRS[dir_idx]
	is_stepping = true
	step_started.emit(next_tile, dir_idx)

	breadcrumb_tiles.push_front(next_tile)
	breadcrumb_facings.push_front(dir_idx)
	var max_len := maxi(8, GameRegistry.party.size() + 4)
	while breadcrumb_tiles.size() > max_len:
		breadcrumb_tiles.pop_back()
		breadcrumb_facings.pop_back()

	leader_tile = next_tile
	var dur := fast_step_duration_sec if fast_mode else hero_step_duration_sec
	if target_node != null:
		var tw := create_tween()
		tw.tween_property(target_node, "position", Vector2(next_tile * tile_size), dur)
		await tw.finished
	else:
		await get_tree().create_timer(dur).timeout

	is_stepping = false
	step_completed.emit(leader_tile, leader_facing)


func step_sequence(move_dir: int, steps: int, fast_mode: bool = false, target_node: Node2D = null) -> void:
	for _i in range(maxi(0, steps)):
		await step_direction(move_dir, fast_mode, target_node)
