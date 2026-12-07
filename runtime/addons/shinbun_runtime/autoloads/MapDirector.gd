extends Node
## PS1 RPG Maker MapDirector autoload.
## Coordinates map scene transitions, title returns, and save reloads without
## tying generated event scripts to a converter template class.

signal map_changing(map_id: int)
signal map_changed(map_id: int, map_node: Node2D)

var _host: Node = null


func register_host(host: Node) -> void:
	_host = host


func get_current_map_node() -> Node2D:
	if _host != null and _host.has_method("get_current_map_node"):
		return _host.get_current_map_node()
	return null


func apply_camera_limits(clamp_x: bool = true, clamp_y: bool = true) -> void:
	if _host != null and _host.has_method("apply_camera_limits"):
		_host.apply_camera_limits(clamp_x, clamp_y)


func get_clamped_camera_rest_offset(cam_global_pos: Vector2) -> Vector2:
	if _host != null and _host.has_method("get_clamped_camera_rest_offset"):
		return _host.get_clamped_camera_rest_offset(cam_global_pos)
	return Vector2.ZERO


func is_camera_axis_clamped(axis: int) -> bool:
	if _host != null and _host.has_method("is_camera_axis_clamped"):
		return bool(_host.is_camera_axis_clamped(axis))
	return false


func should_allow_camera_shift_beyond_bounds() -> bool:
	if _host != null and _host.has_method("should_allow_camera_shift_beyond_bounds"):
		return bool(_host.should_allow_camera_shift_beyond_bounds())
	return true


func is_in_field_map() -> bool:
	if _host != null:
		return bool(_host.get("in_field_map"))
	return false


func enter_field_map(field_id: int, town_idx: int = 0, transition: int = 0) -> void:
	if _host != null and _host.has_method("enter_field_map"):
		await _host.enter_field_map(field_id, town_idx, transition)


func change_map(
	map_id: int,
	spawn_tile: Vector2i,
	transition: int = 0,
	facing: int = -1,
	run_intro: bool = true
) -> void:
	if _host == null:
		return
	map_changing.emit(map_id)
	await _host.load_map_scene(map_id, spawn_tile, transition, facing, run_intro)


func notify_map_changed(map_id: int, map_node: Node2D) -> void:
	map_changed.emit(map_id, map_node)


func return_to_title() -> void:
	if _host != null and _host.has_method("return_to_title"):
		_host.return_to_title()


func load_saved_game(slot: int = 0) -> void:
	if _host != null and _host.has_method("load_saved_game"):
		await _host.load_saved_game(slot)
