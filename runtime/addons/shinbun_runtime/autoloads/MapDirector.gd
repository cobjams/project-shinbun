extends Node
## PS1 RPG Maker MapDirector autoload.
## Coordinates map scene transitions, title returns, and save reloads without
## tying generated event scripts to a converter template class.

signal map_changing(map_id: int)
signal map_changed(map_id: int, map_node: Node2D)
signal title_entered()
signal title_exited()

var _host: Node = null
var _open_pause_on_cancel_override: Variant = null
var _use_custom_title_screen_override: Variant = null
var _grid_movement_enabled_override: Variant = null

var grid_movement_enabled: bool = true:
	get:
		if _host != null:
			return bool(_host.get("grid_movement_enabled"))
		if _grid_movement_enabled_override != null:
			return bool(_grid_movement_enabled_override)
		return true
	set(val):
		_grid_movement_enabled_override = val
		if _host != null:
			_host.set("grid_movement_enabled", val)

var open_pause_on_cancel: bool = true:
	get:
		if _host != null:
			return bool(_host.get("open_pause_on_cancel"))
		if _open_pause_on_cancel_override != null:
			return bool(_open_pause_on_cancel_override)
		return true
	set(val):
		_open_pause_on_cancel_override = val
		if _host != null:
			_host.set("open_pause_on_cancel", val)

var use_custom_title_screen: bool = false:
	get:
		if _host != null:
			return bool(_host.get("use_custom_title_screen"))
		if _use_custom_title_screen_override != null:
			return bool(_use_custom_title_screen_override)
		return false
	set(val):
		_use_custom_title_screen_override = val
		if _host != null:
			_host.set("use_custom_title_screen", val)


func register_host(host: Node) -> void:
	_host = host
	if _host != null:
		if _open_pause_on_cancel_override != null:
			_host.set("open_pause_on_cancel", bool(_open_pause_on_cancel_override))
		if _use_custom_title_screen_override != null:
			_host.set("use_custom_title_screen", bool(_use_custom_title_screen_override))
		if _grid_movement_enabled_override != null:
			_host.set("grid_movement_enabled", bool(_grid_movement_enabled_override))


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


func is_on_title() -> bool:
	if _host != null and _host.has_method("is_on_title"):
		return bool(_host.is_on_title())
	if _host != null:
		return bool(_host.get("on_title"))
	return false


func is_in_field_map() -> bool:
	if _host != null and _host.has_method("is_in_field_map"):
		return bool(_host.is_in_field_map())
	if _host != null:
		return bool(_host.get("in_field_map"))
	return false


func set_camera_clamp_enabled(enabled: bool, snap_camera: bool = false) -> bool:
	if _host != null and _host.has_method("set_camera_clamp_enabled"):
		return bool(_host.set_camera_clamp_enabled(enabled, snap_camera))
	return true


func get_camera_clamp_enabled() -> bool:
	if _host != null and _host.has_method("get_camera_clamp_enabled"):
		return bool(_host.get_camera_clamp_enabled())
	return true


func start_new_game() -> void:
	if _host != null and _host.has_method("start_new_game"):
		await _host.start_new_game()


func notify_title_entered() -> void:
	title_entered.emit()


func notify_title_exited() -> void:
	title_exited.emit()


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
