extends Node2D
## Scene-tree host for Project Shinbun Godot 4 projects.
## Instantiates Map_*.tscn scenes into MapContainer, manages Field/World Map navigation,
## executes MIPS-verified random encounters, and delegates systems to shinbun_runtime autoloads.

const DEFAULT_ENCOUNTER_PROB_TABLE: Array = [
	[0, 0, 0, 0, 1, 1, 1, 1, 4, 4, 4, 4, 4, 8, 8, 8, 8, 16],
	[0, 0, 0, 0, 2, 2, 2, 2, 8, 8, 8, 8, 8, 16, 16, 16, 16, 32],
	[0, 0, 0, 1, 4, 4, 4, 4, 16, 16, 16, 16, 16, 32, 32, 32, 32, 64],
	[0, 0, 0, 2, 8, 8, 8, 8, 32, 32, 32, 32, 32, 64, 64, 64, 64, 128],
	[0, 0, 0, 2, 9, 9, 9, 9, 36, 36, 36, 36, 36, 72, 72, 72, 72, 144],
	[0, 0, 0, 2, 10, 10, 10, 10, 40, 40, 40, 40, 40, 80, 80, 80, 80, 160],
	[0, 0, 0, 5, 11, 11, 11, 11, 44, 44, 44, 44, 44, 88, 88, 88, 88, 176],
	[0, 0, 0, 6, 12, 12, 12, 12, 48, 48, 48, 48, 48, 96, 96, 96, 96, 192],
	[0, 0, 0, 6, 13, 13, 13, 13, 52, 52, 52, 52, 52, 104, 104, 104, 104, 208],
]
const CAMERA_UNCLAMPED_LIMIT: int = 10000000

signal title_entered()
signal title_exited()

@export_group("Camera Settings")
@export var clamp_camera_to_map: bool = true:
	set(val):
		clamp_camera_to_map = val
		if is_inside_tree():
			apply_camera_limits(_cam_clamp_x, _cam_clamp_y)
@export var allow_camera_shift_beyond_bounds: bool = true
@export var camera_smoothing: bool = false

@export_group("UI & Input Settings")
@export var grid_movement_enabled: bool = true
@export var open_pause_on_cancel: bool = true:
	set(val):
		open_pause_on_cancel = val
		if is_inside_tree() and in_field_map:
			_refresh_field_ui()
@export var use_custom_title_screen: bool = false:
	set(val):
		use_custom_title_screen = val
		if title_layer != null:
			title_layer.visible = on_title and not use_custom_title_screen
			if title_layer.visible and is_inside_tree():
				_setup_title_ui()
				_refresh_title_menu()

@onready var map_container: Node2D = $MapContainer
@onready var actor_container: Node2D = $ActorContainer
@onready var player_leader: Node2D = $PlayerLeader
@onready var camera: Camera2D = $PlayerLeader/GameCamera
@onready var title_layer: CanvasLayer = $TitleScreen
@onready var _title_bg_tex: TextureRect = $TitleScreen/BackgroundTexture
@onready var _title_lbl: Label = $TitleScreen/TitleLabel
@onready var _title_menu_lbl: Label = $TitleScreen/MenuLabel

var current_map_node: Node2D = null
var _title_cursor: int = 0
var on_title: bool = false
var in_field_map: bool = false
var _last_bump_sfx_ms: int = 0
var _walking_loop: bool = false
var _default_clamp_camera_to_map: bool = true

var _field_layer: CanvasLayer = null
var _field_panel: PanelContainer = null
var _field_title_lbl: Label = null
var _field_canvas: Control = null
var _field_hint_lbl: Label = null
var _active_field_data: Dictionary = {}
var _active_town_idx: int = 0
var _field_tileset_tex: Texture2D = null
var _field_tex_loaded: bool = false
var _map_pixel_size: Vector2 = Vector2.ZERO
var _cam_clamp_x: bool = true
var _cam_clamp_y: bool = true
var _camera_clamp_bypassed_for_oob: bool = false
var _wallpaper_viewport: Viewport = null


func _ready() -> void:
	_default_clamp_camera_to_map = clamp_camera_to_map
	MapDirector.register_host(self)
	if camera != null:
		camera.position_smoothing_enabled = camera_smoothing
	GameRegistry.load_system_database("res://resources/system_database.tres")
	if not AudioDirector.apply_audio_config(GameRegistry.audio_config):
		AudioDirector.load_audio_manifest("res://audio/manifest.json")
	PartyCaterpillar.bind_actors(player_leader, actor_container)
	_setup_title_ui()
	_setup_field_ui()
	_sync_viewport_resize_signal()
	MenuStack.ui_theme_changed.connect(_apply_main_ui_theme)
	_apply_main_ui_theme()
	return_to_title()


func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_TREE:
		_sync_viewport_resize_signal()


func _sync_viewport_resize_signal() -> void:
	var vp := get_viewport()
	if _wallpaper_viewport != vp:
		if _wallpaper_viewport != null and is_instance_valid(_wallpaper_viewport) and _wallpaper_viewport.size_changed.is_connected(_on_viewport_size_changed):
			_wallpaper_viewport.size_changed.disconnect(_on_viewport_size_changed)
		_wallpaper_viewport = vp
		if _wallpaper_viewport != null and not _wallpaper_viewport.size_changed.is_connected(_on_viewport_size_changed):
			_wallpaper_viewport.size_changed.connect(_on_viewport_size_changed)
	fit_map_wallpaper()


func _on_viewport_size_changed() -> void:
	fit_map_wallpaper()


func fit_map_wallpaper(map_node: Node2D = current_map_node, viewport_size_override: Vector2 = Vector2.ZERO) -> void:
	if map_node == null or not is_instance_valid(map_node):
		return
	var sub_layer := map_node.get_node_or_null("WallpaperLayer/SubGroundLayer0") as TileMapLayer
	if sub_layer == null:
		return
	var native_sz := Vector2.ZERO
	var meta_sz: Variant = sub_layer.get_meta("wallpaper_size", Vector2i.ZERO)
	if typeof(meta_sz) == TYPE_VECTOR2I and (meta_sz as Vector2i).x > 0 and (meta_sz as Vector2i).y > 0:
		native_sz = Vector2(meta_sz as Vector2i)
	else:
		var used_sz := sub_layer.get_used_rect().size
		if used_sz.x > 0 and used_sz.y > 0:
			native_sz = Vector2(used_sz * PartyCaterpillar.tile_size)
	if native_sz.x <= 0.0 or native_sz.y <= 0.0:
		native_sz = Vector2(312.0, 240.0)
	var vp_size := viewport_size_override
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		var vp := get_viewport()
		vp_size = vp.get_visible_rect().size if vp != null else Vector2(312.0, 204.0)
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		vp_size = Vector2(312.0, 204.0)
	var s := maxf(vp_size.x / native_sz.x, vp_size.y / native_sz.y)
	var ref_h := minf(native_sz.y, 224.0) if native_sz.y >= 224.0 else native_sz.y
	var px := floorf((vp_size.x - native_sz.x * s) * 0.5)
	var py := floorf(clampf((vp_size.y - ref_h * s) * 0.5, vp_size.y - native_sz.y * s, 0.0))
	sub_layer.scale = Vector2(s, s)
	sub_layer.position = Vector2(px, py)


func _apply_main_ui_theme() -> void:
	if _field_panel != null:
		_field_panel.add_theme_stylebox_override("panel", MenuStack.get_window_style(false))
		_field_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if MenuStack.use_psx_window_skin else CanvasItem.TEXTURE_FILTER_PARENT_NODE
	MenuStack.apply_ui_font_to_label(_title_menu_lbl, 9, false, true)
	MenuStack.apply_ui_font_to_label(_field_title_lbl, 10, false, true)
	MenuStack.apply_ui_font_to_label(_field_hint_lbl, 8, false, true)
	if _field_hint_lbl != null:
		_field_hint_lbl.add_theme_color_override("font_color", MenuStack.get_default_text_color())


func get_current_map_node() -> Node2D:
	return current_map_node


func is_on_title() -> bool:
	return on_title


func is_in_field_map() -> bool:
	return in_field_map


func get_camera_clamp_enabled() -> bool:
	return clamp_camera_to_map


func set_camera_clamp_enabled(enabled: bool, snap_camera: bool = false) -> bool:
	var prev := clamp_camera_to_map
	clamp_camera_to_map = enabled
	if snap_camera and camera != null:
		camera.reset_smoothing()
		if camera.is_inside_tree():
			camera.force_update_scroll()
	return prev


func _is_camera_clamp_active() -> bool:
	return clamp_camera_to_map and not _camera_clamp_bypassed_for_oob


func apply_camera_limits(clamp_x: bool = true, clamp_y: bool = true) -> void:
	_cam_clamp_x = clamp_x
	_cam_clamp_y = clamp_y
	if camera == null:
		return
	var clamp_active := _is_camera_clamp_active()
	if clamp_active and (clamp_x or not allow_camera_shift_beyond_bounds) and _map_pixel_size.x > 0.0:
		camera.limit_left = 0
		camera.limit_right = int(_map_pixel_size.x)
	else:
		camera.limit_left = -CAMERA_UNCLAMPED_LIMIT
		camera.limit_right = CAMERA_UNCLAMPED_LIMIT
	if clamp_active and (clamp_y or not allow_camera_shift_beyond_bounds) and _map_pixel_size.y > 0.0:
		camera.limit_top = 0
		camera.limit_bottom = int(_map_pixel_size.y)
	else:
		camera.limit_top = -CAMERA_UNCLAMPED_LIMIT
		camera.limit_bottom = CAMERA_UNCLAMPED_LIMIT


func get_clamped_camera_rest_offset(cam_global_pos: Vector2) -> Vector2:
	if not _is_camera_clamp_active() or _map_pixel_size.x <= 0.0 or _map_pixel_size.y <= 0.0:
		return Vector2.ZERO
	var vp := get_viewport()
	var vp_size := vp.get_visible_rect().size if vp != null else Vector2(312.0, 204.0)
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		vp_size = Vector2(312.0, 204.0)
	if camera != null and camera.zoom.x > 0.0 and camera.zoom.y > 0.0:
		vp_size = Vector2(vp_size.x / camera.zoom.x, vp_size.y / camera.zoom.y)
	var half_w := vp_size.x * 0.5
	var half_h := vp_size.y * 0.5
	var cx: float = half_w if _map_pixel_size.x <= half_w * 2.0 else clampf(cam_global_pos.x, half_w, _map_pixel_size.x - half_w)
	var cy: float = half_h if _map_pixel_size.y <= half_h * 2.0 else clampf(cam_global_pos.y, half_h, _map_pixel_size.y - half_h)
	return Vector2(cx - cam_global_pos.x, cy - cam_global_pos.y)


func is_camera_axis_clamped(axis: int) -> bool:
	if not _is_camera_clamp_active() or _map_pixel_size.x <= 0.0 or _map_pixel_size.y <= 0.0:
		return false
	return _cam_clamp_x if axis == 0 else _cam_clamp_y


func should_allow_camera_shift_beyond_bounds() -> bool:
	return (not _is_camera_clamp_active()) or allow_camera_shift_beyond_bounds


func _setup_title_ui() -> void:
	var te := GameRegistry.title_edit
	if _title_bg_tex != null:
		var bg_id := int(te.get("bg_id", 1))
		var tex := ScreenFX.load_psx_title_bg(bg_id)
		if tex == null:
			tex = ScreenFX.load_psx_title_bg(1)
		_title_bg_tex.texture = tex
		_title_bg_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_title_bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_title_bg_tex.modulate = Color(0.55, 0.58, 0.65, 0.72)
	if _title_lbl != null:
		var text_enabled := bool(te.get("text_enabled", true))
		var raw_title := String(te.get("title_text", "")).strip_edges()
		var menu_title := raw_title if not raw_title.is_empty() else String(GameRegistry.game_title)
		var color_idx := int(te.get("color", 0))
		var place_idx := int(te.get("place", 0))
		_title_lbl.visible = text_enabled and not menu_title.is_empty()
		if _title_lbl.visible:
			ScreenFX.apply_psx_title_label_style(_title_lbl, String(te.get("title_text", menu_title)), color_idx)
			_title_lbl.modulate = Color(0.90, 0.92, 0.96, 0.82)
			var vp_rect := get_viewport().get_visible_rect() if get_viewport() != null else Rect2(0.0, 0.0, 312.0, 204.0)
			var vp := vp_rect.size if vp_rect.size.x > 0.0 and vp_rect.size.y > 0.0 else Vector2(312.0, 204.0)
			var target_y := minf(ScreenFX.get_psx_title_y(place_idx, vp.y) - 12.0, vp.y - 68.0)
			_title_lbl.size = Vector2(vp.x, 28.0)
			_title_lbl.position = Vector2(0.0, maxf(12.0, target_y))


func _setup_field_ui() -> void:
	_field_layer = CanvasLayer.new()
	_field_layer.name = "FieldMapLayer"
	_field_layer.layer = 30
	_field_layer.visible = false
	add_child(_field_layer)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.05, 0.08, 0.14, 1.0)
	_field_layer.add_child(bg)

	_field_panel = PanelContainer.new()
	_field_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_field_panel.offset_left = 8.0
	_field_panel.offset_top = 8.0
	_field_panel.offset_right = -8.0
	_field_panel.offset_bottom = -8.0
	_field_layer.add_child(_field_panel)

	var vbox := VBoxContainer.new()
	_field_panel.add_child(vbox)

	_field_title_lbl = Label.new()
	_field_title_lbl.add_theme_font_size_override("font_size", 10)
	_field_title_lbl.add_theme_color_override("font_color", Color(0.97, 0.82, 0.28, 1.0))
	vbox.add_child(_field_title_lbl)

	_field_canvas = Control.new()
	_field_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_field_canvas.draw.connect(_on_field_canvas_draw)
	vbox.add_child(_field_canvas)

	_field_hint_lbl = Label.new()
	_field_hint_lbl.add_theme_font_size_override("font_size", 8)
	vbox.add_child(_field_hint_lbl)


func _refresh_title_menu() -> void:
	if _title_menu_lbl == null:
		return
	var show_dbg := GameRegistry.is_playtest_debug_available()
	var opt_count := 4 if show_dbg else 3
	_title_cursor = clampi(_title_cursor, 0, opt_count - 1)
	var new_pre := "▶ " if _title_cursor == 0 else "  "
	var load_pre := "▶ " if _title_cursor == 1 else "  "
	var set_pre := "▶ " if _title_cursor == 2 else "  "
	var load_txt := "%sLoad Game" % load_pre if GameRegistry.has_any_save() else "%sLoad (Empty)" % load_pre
	var base_txt := "%sNew Game  |  %s  |  %sSettings" % [new_pre, load_txt, set_pre]
	if show_dbg:
		var dbg_pre := "▶ " if _title_cursor == 3 else "  "
		base_txt += "  |  %sDebug" % dbg_pre
	_title_menu_lbl.text = base_txt


func return_to_title() -> void:
	on_title = true
	in_field_map = false
	_walking_loop = false
	ScreenFX.reset_pre_fade_intro()
	ScreenFX.set_blackout_immediate(false)
	ScreenFX.reset_screen_colors_immediate()
	ScreenFX.cleanup_title_animation(_title_lbl)
	ScreenFX.clear_camera_shift_state()
	_map_pixel_size = Vector2.ZERO
	_camera_clamp_bypassed_for_oob = false
	clamp_camera_to_map = _default_clamp_camera_to_map
	if camera != null:
		camera.offset = Vector2.ZERO
		camera.reset_smoothing()
	apply_camera_limits(true, true)
	if _field_layer != null:
		_field_layer.visible = false
	if current_map_node != null:
		map_container.remove_child(current_map_node)
		current_map_node.queue_free()
		current_map_node = null
	EventDirector.bind_map(null)
	EventDirector.reset_runtime_state()
	PartyCaterpillar.is_stepping = false
	PartyCaterpillar.set_debug_noclip_visual(false)
	player_leader.visible = false
	player_leader.modulate = Color.WHITE
	actor_container.visible = false
	actor_container.modulate = Color.WHITE
	title_layer.visible = not use_custom_title_screen
	_title_cursor = 0
	if not use_custom_title_screen:
		_setup_title_ui()
		_refresh_title_menu()
	AudioDirector.play_bgm(0)
	title_entered.emit()
	MapDirector.notify_title_entered()


func start_new_game() -> void:
	GameRegistry.reset_for_new_game()
	ScreenFX.reset_screen_colors_immediate()
	PartyCaterpillar.set_hero_visible(true)
	var su := GameRegistry.startup
	await load_map_scene(
		int(su.get("map_id", 1)),
		Vector2i(int(su.get("x", 0)), int(su.get("y", 0))),
		0,
		int(su.get("facing", 2)),
		true
	)


func load_saved_game(slot: int = 0) -> void:
	var loaded := GameRegistry.load_game(slot)
	if loaded.is_empty():
		return
	EventDirector.reset_runtime_state()
	var saved_colors: Variant = loaded.get("screen_colors", {})
	ScreenFX.restore_persisted_color_state(saved_colors if typeof(saved_colors) == TYPE_DICTIONARY else {})
	var raw_gfx: Variant = loaded.get("hero_gfx_override", {})
	PartyCaterpillar.restore_persisted_state(
		bool(loaded.get("hero_visible", true)),
		bool(loaded.get("hero_ghost", false)),
		raw_gfx as Dictionary if typeof(raw_gfx) == TYPE_DICTIONARY else {}
	)
	if bool(loaded.get("in_field_map", false)) and int(loaded.get("active_field_id", 0)) > 0:
		await enter_field_map(
			int(loaded["active_field_id"]),
			int(loaded.get("active_field_town_idx", 0)),
			-1
		)
	else:
		await load_map_scene(
			int(loaded.get("map_id", 1)),
			loaded.get("tile", Vector2i.ZERO),
			0,
			int(loaded.get("facing", 2)),
			false,
			true
		)
	var raw_audio: Variant = loaded.get("audio_state", {})
	if typeof(raw_audio) == TYPE_DICTIONARY and not (raw_audio as Dictionary).is_empty():
		AudioDirector.restore_persisted_audio_state(raw_audio as Dictionary)


func enter_field_map(field_id: int, town_idx: int = 0, transition: int = 0) -> void:
	var fm: Dictionary = GameRegistry.field_maps_by_id.get(field_id, {})
	if fm.is_empty():
		return
	var had_map := current_map_node != null
	AudioDirector.clear_pending_map_bgm()
	if had_map and transition >= 0:
		if is_inside_tree() and DisplayServer.get_name() != "headless":
			await get_tree().process_frame
		await ScreenFX.play_teleport_out(transition, ScreenFX.teleport_fade_sec)
	var was_on_title := on_title
	in_field_map = true
	on_title = false
	title_layer.visible = false
	if was_on_title:
		title_exited.emit()
		MapDirector.notify_title_exited()
	player_leader.visible = false
	actor_container.visible = false
	GameRegistry.active_field_id = field_id
	_active_field_data = fm

	var visible_towns := _get_visible_field_towns(fm)
	var chosen := town_idx
	if not visible_towns.has(chosen) and not visible_towns.is_empty():
		chosen = visible_towns[0]
	_active_town_idx = chosen
	GameRegistry.active_field_town_idx = _active_town_idx
	if _field_layer != null:
		_field_layer.visible = true
	_refresh_field_ui()
	if had_map and transition >= 0:
		await ScreenFX.play_teleport_in(transition, ScreenFX.teleport_fade_sec)


func _get_visible_field_towns(fm: Dictionary) -> Array[int]:
	var res: Array[int] = []
	var towns: Array = fm.get("towns", [])
	for i in range(towns.size()):
		var t: Dictionary = towns[i]
		var sw := int(t.get("appear_switch", 0))
		if sw == 0 or GameRegistry.get_switch(sw):
			res.append(int(t.get("town_idx", i)))
	return res


func _is_path_visible(p: Dictionary) -> bool:
	var sw := int(p.get("appear_switch", 0))
	return sw == 0 or GameRegistry.get_switch(sw)


func _is_path_traversable(p: Dictionary) -> bool:
	if not _is_path_visible(p):
		return false
	var msw := int(p.get("move_switch", 0))
	return msw == 0 or GameRegistry.get_switch(msw)


func _refresh_field_ui() -> void:
	if _active_field_data.is_empty():
		return
	var towns: Array = _active_field_data.get("towns", [])
	var cur_name := ""
	if _active_town_idx >= 0 and _active_town_idx < towns.size():
		cur_name = String((towns[_active_town_idx] as Dictionary).get("name", ""))
	if _field_title_lbl != null:
		_field_title_lbl.text = "World Map: %s   |   Location: %s" % [
			String(_active_field_data.get("name", "Field")),
			cur_name,
		]
	if _field_hint_lbl != null:
		var menu_hint := "Esc/M: Menu" if open_pause_on_cancel else "M: Menu"
		_field_hint_lbl.text = "[Arrows: Travel Path | Enter: Enter Location | %s]" % menu_hint
	if _field_canvas != null:
		_field_canvas.queue_redraw()


func _on_field_canvas_draw() -> void:
	if _field_canvas == null or _active_field_data.is_empty():
		return
	var sz := _field_canvas.size
	var cols := 20.0
	var rows := 13.0
	var cell_w := sz.x / cols
	var cell_h := sz.y / rows
	if not _field_tex_loaded:
		_field_tex_loaded = true
		_field_tileset_tex = GameRegistry.load_texture("res://assets/tilesets/field_tileset.png")
	var terrain: Array = _active_field_data.get("terrain_tiles", [])
	var tex_h := _field_tileset_tex.get_height() if _field_tileset_tex != null else 0
	if _field_tileset_tex != null:
		_field_canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for ty in range(13):
		for tx in range(20):
			var idx := ty * 20 + tx
			var tid := int(terrain[idx]) if idx < terrain.size() else 0
			var src_x := float((tid % 10) * 24)
			var src_y := float((tid / 10) * 24)
			if _field_tileset_tex != null and src_y + 24.0 <= float(tex_h):
				_field_canvas.draw_texture_rect_region(
					_field_tileset_tex,
					Rect2(tx * cell_w, ty * cell_h, cell_w, cell_h),
					Rect2(src_x, src_y, 24.0, 24.0)
				)
			else:
				var col := Color(0.11, 0.25, 0.48, 1.0)
				if tid > 0:
					var tone := float((tid * 37) % 100) / 255.0
					col = Color(0.18 + tone * 0.4, 0.38 + (float((tid * 19) % 60) / 255.0), 0.16, 1.0)
				_field_canvas.draw_rect(Rect2(tx * cell_w, ty * cell_h, cell_w - 1.0, cell_h - 1.0), col)

	var towns: Array = _active_field_data.get("towns", [])
	for raw_p in _active_field_data.get("paths", []):
		var p: Dictionary = raw_p
		if not _is_path_visible(p):
			continue
		var ta := int(p.get("town_a", 0))
		var tb := int(p.get("town_b", 0))
		if ta >= 0 and ta < towns.size() and tb >= 0 and tb < towns.size():
			var dta: Dictionary = towns[ta]
			var dtb: Dictionary = towns[tb]
			var pa := Vector2((float(dta.get("x", 0)) + 0.5) * cell_w, (float(dta.get("y", 0)) + 0.5) * cell_h)
			var pb := Vector2((float(dtb.get("x", 0)) + 0.5) * cell_w, (float(dtb.get("y", 0)) + 0.5) * cell_h)
			var pcol := Color(0.95, 0.85, 0.45, 0.95) if _is_path_traversable(p) else Color(0.45, 0.45, 0.5, 0.65)
			_field_canvas.draw_line(pa, pb, pcol, 2.0)

	var vis_towns := _get_visible_field_towns(_active_field_data)
	for tidx in vis_towns:
		if tidx < 0 or tidx >= towns.size():
			continue
		var td: Dictionary = towns[tidx]
		var center := Vector2((float(td.get("x", 0)) + 0.5) * cell_w, (float(td.get("y", 0)) + 0.5) * cell_h)
		var is_cur := (tidx == _active_town_idx)
		_field_canvas.draw_circle(center, 5.0 if is_cur else 3.5, Color(1.0, 0.88, 0.25) if is_cur else Color(0.9, 0.92, 0.98))


func _try_move_field_town(dir_vec: Vector2) -> void:
	var towns: Array = _active_field_data.get("towns", [])
	if _active_town_idx < 0 or _active_town_idx >= towns.size():
		return
	var cur_t: Dictionary = towns[_active_town_idx]
	var cur_pos := Vector2(float(cur_t.get("x", 0)), float(cur_t.get("y", 0)))
	var best_idx := -1
	var best_score := -1e9
	var vis := _get_visible_field_towns(_active_field_data)
	for raw_p in _active_field_data.get("paths", []):
		var p: Dictionary = raw_p
		if not _is_path_traversable(p):
			continue
		var ta := int(p.get("town_a", -1))
		var tb := int(p.get("town_b", -1))
		var other := -1
		if ta == _active_town_idx:
			other = tb
		elif tb == _active_town_idx:
			other = ta
		if other < 0 or other >= towns.size() or not vis.has(other):
			continue
		var ot: Dictionary = towns[other]
		var diff := Vector2(float(ot.get("x", 0)), float(ot.get("y", 0))) - cur_pos
		if diff.length_squared() < 0.01:
			continue
		var dot_val := diff.normalized().dot(dir_vec.normalized())
		if dot_val > 0.25 and dot_val > best_score:
			best_score = dot_val
			best_idx = other
	if best_idx >= 0:
		_active_town_idx = best_idx
		GameRegistry.active_field_town_idx = best_idx
		AudioDirector.play_sfx(2, 10)
		_refresh_field_ui()


func load_map_scene(
	map_id: int,
	spawn_tile: Vector2i,
	transition: int = 0,
	facing: int = -1,
	run_intro: bool = true,
	preserve_loaded_state: bool = false
) -> void:
	in_field_map = false
	if _field_layer != null:
		_field_layer.visible = false
	var scene_path := GameRegistry.get_map_scene_path(map_id)
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return
	var is_headless := (DisplayServer.get_name() == "headless")
	var old_map := current_map_node
	var had_map := old_map != null
	if not is_headless:
		ResourceLoader.load_threaded_request(scene_path)
	if had_map and transition >= 0:
		if is_inside_tree() and not is_headless:
			await get_tree().process_frame
		await ScreenFX.play_teleport_out(transition, ScreenFX.teleport_fade_sec)
	else:
		ScreenFX.set_blackout_immediate(true)

	var packed: Resource = null
	if not is_headless:
		while ResourceLoader.load_threaded_get_status(scene_path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			if not is_inside_tree():
				break
			await get_tree().process_frame
		if ResourceLoader.load_threaded_get_status(scene_path) == ResourceLoader.THREAD_LOAD_LOADED:
			packed = ResourceLoader.load_threaded_get(scene_path)
	if packed == null:
		packed = ResourceLoader.load(scene_path)
	if not (packed is PackedScene):
		ScreenFX.reset_pre_fade_intro()
		ScreenFX.set_blackout_immediate(false)
		return
	var cover_col := Color(1.0, 1.0, 1.0, 1.0) if (had_map and ScreenFX.is_white_transition(transition)) else Color(0.0, 0.0, 0.0, 1.0)
	var was_on_title := on_title
	on_title = false
	title_layer.visible = false
	ScreenFX.cleanup_title_animation(_title_lbl)
	if was_on_title:
		title_exited.emit()
		MapDirector.notify_title_exited()
	player_leader.visible = true
	actor_container.visible = true
	if old_map != null and is_instance_valid(old_map):
		if old_map.get_parent() == map_container:
			map_container.remove_child(old_map)
		old_map.visible = false
		current_map_node = null
	current_map_node = (packed as PackedScene).instantiate() as Node2D
	if current_map_node == null:
		if old_map != null and is_instance_valid(old_map):
			old_map.call_deferred("queue_free")
		ScreenFX.reset_pre_fade_intro()
		ScreenFX.set_blackout_immediate(false)
		return
	map_container.add_child(current_map_node)
	fit_map_wallpaper(current_map_node)
	GameRegistry.current_map_id = map_id

	var mw := maxi(1, int(current_map_node.get("map_width")))
	var mh := maxi(1, int(current_map_node.get("map_height")))
	var target_tile := Vector2i(maxi(0, spawn_tile.x), maxi(0, spawn_tile.y))
	_camera_clamp_bypassed_for_oob = (target_tile.x >= mw or target_tile.y >= mh)
	ScreenFX.clear_camera_shift_state()
	_map_pixel_size = Vector2(float(mw * PartyCaterpillar.tile_size), float(mh * PartyCaterpillar.tile_size))
	apply_camera_limits(true, true)
	camera.offset = Vector2.ZERO

	PartyCaterpillar.reset_trail(target_tile, facing if (facing >= 0 and facing <= 3) else PartyCaterpillar.leader_facing)
	camera.reset_smoothing()
	EventDirector.bind_map(current_map_node, preserve_loaded_state)
	ScreenFX.apply_persisted_colors_to_current_map()
	MapDirector.notify_map_changed(map_id, current_map_node)
	var map_bgm := int(current_map_node.get("bgm_id"))
	var reveal_sec := ScreenFX.teleport_fade_sec if (had_map and transition >= 0) else 0.0
	if run_intro:
		AudioDirector.set_pending_map_bgm(map_bgm)
		ScreenFX.begin_pre_fade_intro(reveal_sec, cover_col)
		await EventDirector.run_map_intro(current_map_node)
		await ScreenFX.finish_pre_fade_intro()
		AudioDirector.commit_pending_map_bgm()
	else:
		AudioDirector.clear_pending_map_bgm()
		if map_bgm > 0:
			AudioDirector.play_bgm(map_bgm)
		if reveal_sec > 0.0:
			await ScreenFX.play_teleport_in(transition, reveal_sec)
		else:
			ScreenFX.set_blackout_immediate(false)
	if old_map != null and is_instance_valid(old_map):
		old_map.call_deferred("queue_free")


func _open_title_load_menu() -> void:
	await MenuStack.open_load_menu("title")
	if on_title and not use_custom_title_screen:
		_refresh_title_menu()


func _open_title_settings_menu() -> void:
	await MenuStack.open_title_settings_menu()
	if on_title and not use_custom_title_screen:
		_refresh_title_menu()


func _open_debug_menu_from_main(source: String) -> void:
	await MenuStack.open_debug_menu(source)
	if on_title and not use_custom_title_screen:
		_refresh_title_menu()


func _unhandled_input(event: InputEvent) -> void:
	if GameRegistry.is_playtest_debug_available() and not BattleSystem.is_active():
		if event.is_action_pressed(GameRegistry.ACTION_DEBUG_HUD):
			GameRegistry.set_debug_hud_visible(not GameRegistry.debug_hud_visible)
			MenuStack.show_debug_toast("Debug HUD: %s" % ("ON" if GameRegistry.debug_hud_visible else "OFF"))
			get_viewport().set_input_as_handled()
			return
		if not MenuStack.has_active_menu() and not EventDirector.is_busy():
			if event.is_action_pressed(GameRegistry.ACTION_DEBUG_MENU):
				var src := "title" if on_title else ("field" if in_field_map else "map")
				_open_debug_menu_from_main(src)
				get_viewport().set_input_as_handled()
				return
			if event.is_action_pressed(GameRegistry.ACTION_DEBUG_INSPECT) and not on_title and not in_field_map and current_map_node != null:
				var ev_idx := EventDirector.find_inspectable_event_index(PartyCaterpillar.leader_tile, PartyCaterpillar.leader_facing)
				if ev_idx >= 0:
					var res := EventDirector.request_editor_inspect_event(ev_idx)
					MenuStack.show_debug_toast(String(res.get("reason", "Inspected event.")))
				else:
					MenuStack.show_debug_toast("No event nearby to inspect.")
				get_viewport().set_input_as_handled()
				return
	if MenuStack.has_active_menu() or EventDirector.is_busy() or BattleSystem.is_active():
		return
	if on_title:
		if use_custom_title_screen:
			return
		var opt_count := 4 if GameRegistry.is_playtest_debug_available() else 3
		if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up"):
			_title_cursor = (_title_cursor + opt_count - 1) % opt_count
			AudioDirector.play_sfx(2, 10)
			_refresh_title_menu()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down"):
			_title_cursor = (_title_cursor + 1) % opt_count
			AudioDirector.play_sfx(2, 10)
			_refresh_title_menu()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
			if _title_cursor == 3 and opt_count >= 4:
				_open_debug_menu_from_main("title")
			elif _title_cursor == 2:
				_open_title_settings_menu()
			elif _title_cursor == 1 and GameRegistry.has_any_save():
				AudioDirector.play_sfx(1, 10)
				_open_title_load_menu()
			else:
				AudioDirector.play_sfx(1, 10)
				start_new_game()
			get_viewport().set_input_as_handled()
		return
	if in_field_map:
		var handled := true
		if event.is_action_pressed("ui_up"):
			_try_move_field_town(Vector2(0, -1))
		elif event.is_action_pressed("ui_right"):
			_try_move_field_town(Vector2(1, 0))
		elif event.is_action_pressed("ui_down"):
			_try_move_field_town(Vector2(0, 1))
		elif event.is_action_pressed("ui_left"):
			_try_move_field_town(Vector2(-1, 0))
		elif GameRegistry.is_menu_action_pressed(event) or (open_pause_on_cancel and event.is_action_pressed("ui_cancel")):
			MenuStack.open_pause_menu()
		elif event.is_action_pressed("ui_accept"):
			var towns: Array = _active_field_data.get("towns", [])
			if _active_town_idx >= 0 and _active_town_idx < towns.size():
				var td: Dictionary = towns[_active_town_idx]
				var dest_map := int(td.get("dest_map_id", 0))
				if dest_map > 0:
					AudioDirector.play_sfx(1, 10)
					load_map_scene(dest_map, Vector2i(int(td.get("dest_x", 0)), int(td.get("dest_y", 0))), 0, -1, true)
		else:
			handled = false
		if handled:
			get_viewport().set_input_as_handled()
		return
	if current_map_node == null or PartyCaterpillar.is_stepping:
		return
	if GameRegistry.is_menu_action_pressed(event) or (open_pause_on_cancel and event.is_action_pressed("ui_cancel")):
		MenuStack.open_pause_menu()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		EventDirector.trigger_check_at(PartyCaterpillar.leader_tile, PartyCaterpillar.leader_facing)
		get_viewport().set_input_as_handled()


func _get_held_move_dir() -> int:
	if Input.is_action_pressed("ui_up"):
		return 0
	if Input.is_action_pressed("ui_right"):
		return 1
	if Input.is_action_pressed("ui_down"):
		return 2
	if Input.is_action_pressed("ui_left"):
		return 3
	return -1


func _can_player_walk() -> bool:
	return grid_movement_enabled and not (on_title or in_field_map or current_map_node == null or EventDirector.is_busy() or MenuStack.has_active_menu() or BattleSystem.is_active() or PartyCaterpillar.is_stepping)


func _process(_delta: float) -> void:
	var noclip_vis := (not on_title and not in_field_map and current_map_node != null and GameRegistry.is_debug_noclip_active())
	PartyCaterpillar.set_debug_noclip_visual(noclip_vis)
	if _walking_loop or not _can_player_walk():
		return
	var hdir := _get_held_move_dir()
	if hdir >= 0:
		_run_walk_loop(hdir)


func _run_walk_loop(initial_dir: int) -> void:
	_walking_loop = true
	var move_dir := initial_dir
	while move_dir >= 0 and _can_player_walk():
		PartyCaterpillar.set_leader_facing(move_dir)
		var next_tile := PartyCaterpillar.leader_tile + PartyCaterpillar.PS1_DIRS[move_dir & 3]
		var noclip := GameRegistry.is_debug_noclip_active()
		if noclip:
			var mb := EventDirector.get_map_size()
			if mb.x > 0 and mb.y > 0 and (next_tile.x < 0 or next_tile.y < 0 or next_tile.x >= mb.x or next_tile.y >= mb.y):
				break
			GameRegistry.mark_debug_tainted("noclip")
		else:
			if EventDirector.check_blocking_touch_at(next_tile, move_dir):
				break
			if not EventDirector.is_tile_passable(next_tile):
				var col_sfx := int(GameRegistry.config.get("collision_sfx", 0))
				var now_ms := Time.get_ticks_msec()
				if col_sfx > 0 and now_ms - _last_bump_sfx_ms >= 320:
					_last_bump_sfx_ms = now_ms
					AudioDirector.play_sfx(col_sfx, 10)
				break
		await PartyCaterpillar.step_direction(move_dir)
		GameRegistry.step_count += 1
		GameRegistry.steps_since_battle += 1
		if not noclip:
			GameRegistry.tick_overworld_poison()
			await _check_random_encounter(PartyCaterpillar.leader_tile)
		if not _can_player_walk():
			break
		move_dir = _get_held_move_dir()
	_walking_loop = false
	if not PartyCaterpillar.is_stepping:
		PartyCaterpillar.reset_walk_idle()


func _build_random_encounter_group(matched_mids: Array, party_size_override: int = -1) -> Array:
	if matched_mids.is_empty():
		return []
	var psize := GameRegistry.party.size() if party_size_override < 0 else party_size_override
	var count := clampi(psize + randi_range(0, 2), 1, 6)
	var distinct := randi_range(1, count)
	var picked: Array = []
	for _i in range(distinct):
		picked.append(int(matched_mids[randi() % matched_mids.size()]))
	var candidates: Array = []
	for k in range(count):
		if k < picked.size():
			candidates.append(picked[k])
		else:
			candidates.append(picked[randi() % picked.size()])
	if candidates.is_empty():
		return []
	if GameRegistry.is_extra_large_monster(candidates[0]):
		return [int(candidates[0])]
	var group: Array = []
	var total_w := 0
	for raw_cid in candidates:
		var cid := int(raw_cid)
		if GameRegistry.is_extra_large_monster(cid):
			continue
		var mw := GameRegistry.get_monster_width(cid)
		if not group.is_empty() and total_w + 2 + mw > 312:
			break
		group.append(cid)
		total_w += (2 if group.size() > 1 else 0) + mw
	return group


func _collect_encounter_zone_nodes(map_node: Node) -> Array[Node]:
	var found: Array[Node] = []
	if map_node == null:
		return found
	var ez_container := map_node.get_node_or_null("EncounterZones")
	if ez_container != null:
		for ch in ez_container.get_children():
			if ch.has_method("contains_tile") and ch.has_method("get_resolved_monster_ids"):
				found.append(ch)
	for ch in map_node.get_children():
		if ch == ez_container:
			continue
		if ch.has_method("contains_tile") and ch.has_method("get_resolved_monster_ids"):
			found.append(ch)
	return found


func _resolve_encounter_at_tile(tile_pos: Vector2i) -> Dictionary:
	if current_map_node == null:
		return {"matched_mids": [], "prob_level": 0, "battle_bgm_id": 0}
	var ez_container := current_map_node.get_node_or_null("EncounterZones")
	var zone_nodes := _collect_encounter_zone_nodes(current_map_node)
	if ez_container != null or not zone_nodes.is_empty():
		for zn in zone_nodes:
			if not bool(zn.get("enabled")):
				continue
			var zmids_var: Variant = zn.call("get_resolved_monster_ids")
			var zmids: Array = zmids_var if typeof(zmids_var) == TYPE_ARRAY else []
			if zmids.is_empty():
				continue
			if bool(zn.call("contains_tile", tile_pos)):
				return {
					"matched_mids": zmids,
					"prob_level": int(zn.get("prob_level")),
					"battle_bgm_id": int(zn.get("battle_bgm_id")),
				}
		return {"matched_mids": [], "prob_level": 0, "battle_bgm_id": 0}

	var ez_val: Variant = current_map_node.get("encounter_zone")
	var ez: Dictionary = ez_val if typeof(ez_val) == TYPE_DICTIONARY else {}
	if ez.is_empty():
		var minfo := GameRegistry.get_map_info(GameRegistry.current_map_id)
		var sy := int(minfo.get("sys_index", 0))
		if sy > 0:
			ez = GameRegistry.encounter_zones_by_sys.get(sy, {})
	if ez.is_empty():
		return {"matched_mids": [], "prob_level": 0, "battle_bgm_id": 0}
	var matched_mids: Array = []
	var prob_lv := 0
	var battle_bgm_id := int(ez.get("battle_bgm_id", 0))
	var zones: Array = ez.get("zones", [])
	for raw_z in zones:
		var z: Dictionary = raw_z
		if not bool(z.get("enabled", true)):
			continue
		var zmids: Array = z.get("monster_ids", [])
		if zmids.is_empty():
			continue
		var in_zone := bool(z.get("is_auto", false))
		if not in_zone:
			var zx := int(z.get("x", 0))
			var zy := int(z.get("y", 0))
			var zw := int(z.get("w", 0))
			var zh := int(z.get("h", 0))
			in_zone = (tile_pos.x >= zx and tile_pos.x < zx + zw and tile_pos.y >= zy and tile_pos.y < zy + zh)
		if in_zone:
			matched_mids = zmids
			prob_lv = int(z.get("prob_level", 0))
			break
	if matched_mids.is_empty() and ez.has("rate"):
		matched_mids = ez.get("monster_ids", [])
		prob_lv = clampi(int(ez.get("rate", 0)), 0, 9)
	return {"matched_mids": matched_mids, "prob_level": prob_lv, "battle_bgm_id": battle_bgm_id}


func get_encounter_zone_debug_info(tile_pos: Vector2i) -> Dictionary:
	var resolved := _resolve_encounter_at_tile(tile_pos)
	var matched_mids: Array = resolved.get("matched_mids", [])
	var prob_lv := int(resolved.get("prob_level", 0))
	if prob_lv <= 0 or matched_mids.is_empty():
		return {"prob_level": 0, "threshold": 0, "monster_count": 0}
	var tbl: Array = GameRegistry.engine_formulas.get("encounter_prob_table", DEFAULT_ENCOUNTER_PROB_TABLE)
	var row: Array = tbl[clampi(prob_lv - 1, 0, tbl.size() - 1)]
	var step_idx := clampi(GameRegistry.steps_since_battle, 0, row.size() - 1)
	return {
		"prob_level": prob_lv,
		"threshold": int(row[step_idx]),
		"monster_count": matched_mids.size(),
	}


func _check_random_encounter(tile_pos: Vector2i) -> void:
	if not GameRegistry.are_encounters_active() or current_map_node == null or EventDirector.is_busy():
		return
	var resolved := _resolve_encounter_at_tile(tile_pos)
	var matched_mids: Array = resolved.get("matched_mids", [])
	var prob_lv := int(resolved.get("prob_level", 0))
	var battle_bgm_id := int(resolved.get("battle_bgm_id", 0))
	if prob_lv <= 0 or matched_mids.is_empty():
		return

	var tbl: Array = GameRegistry.engine_formulas.get("encounter_prob_table", DEFAULT_ENCOUNTER_PROB_TABLE)
	var row: Array = tbl[clampi(prob_lv - 1, 0, tbl.size() - 1)]
	var step_idx := clampi(GameRegistry.steps_since_battle, 0, row.size() - 1)
	var threshold := int(row[step_idx])
	if (randi() & 0xFF) >= threshold:
		return

	GameRegistry.steps_since_battle = 0
	var group := _build_random_encounter_group(matched_mids)
	await BattleSystem.run_battle(group, battle_bgm_id, false, 0)
