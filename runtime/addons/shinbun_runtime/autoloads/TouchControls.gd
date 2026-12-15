extends CanvasLayer
## Transparent mobile on-screen controller overlay for touch gameplay and testing.
## Automatically enables on mobile platforms or when mouse-touch emulation is active,
## frames the base viewport and visual runtime layers inside a centered SubViewport,
## and forwards multi-touch D-pad and action inputs.

const OVERLAY_LAYER: int = 100
const FRAME_LAYER: int = 0
const MOUSE_FINGER_ID: int = -100
const BASE_VIEWPORT_SIZE := Vector2(312.0, 204.0)
const BASE_VIEWPORT_SIZE_I := Vector2i(312, 204)
const TOUCH_SETTINGS_PATH: String = "user://touch_controls_settings.json"

signal display_mode_changed(mode: int)
enum DisplayMode { AUTO = 0, ON = 1, OFF = 2 }
const DISPLAY_MODE_LABELS: Array[String] = ["Auto", "On", "Off"]
const IGNORED_JOYPAD_NAME_SUBSTRINGS: Array[String] = [
	"fingerprint", "gpio", "touchscreen", "touchpad", "accelerometer",
	"gyroscope", "sensor", "headset", "earphone", "audio", "pen", "stylus",
	"uinput-fpc", "pwrkey", "virtual",
]
const IGNORED_SYSTEM_KEYS: Array[Key] = [
	KEY_UNKNOWN, KEY_BACK, KEY_HOME, KEY_MENU, KEY_VOLUMEUP,
	KEY_VOLUMEDOWN, KEY_VOLUMEMUTE, KEY_STANDBY,
]
const DEFAULT_FRAMED_AUTOLOAD_NAMES: Array[String] = [
	"ScreenFX",
	"BattleSystem",
	"MenuStack",
	"EventDirector",
]

const FILL_IDLE := Color(1.0, 1.0, 1.0, 0.05)
const FILL_PRESSED := Color(1.0, 1.0, 1.0, 0.24)
const HALO_IDLE := Color(0.0, 0.0, 0.0, 0.28)
const OUTLINE_IDLE := Color(1.0, 1.0, 1.0, 0.36)
const OUTLINE_PRESSED := Color(1.0, 1.0, 1.0, 0.78)
const LABEL_IDLE := Color(1.0, 1.0, 1.0, 0.48)
const LABEL_PRESSED := Color(1.0, 1.0, 1.0, 0.90)
const LABEL_SHADOW := Color(0.0, 0.0, 0.0, 0.35)

const DPAD_ACTIONS: Array[String] = ["ui_up", "ui_right", "ui_down", "ui_left"]
const BUTTON_SPECS: Array[Dictionary] = [
	{
		"id": "ok",
		"label": "OK",
		"offset": Vector2(0.0, 1.0),
		"kind": "action",
		"action": "ui_accept",
	},
	{
		"id": "back",
		"label": "BACK",
		"offset": Vector2(1.0, 0.0),
		"kind": "action",
		"action": "ui_cancel",
	},
	{
		"id": "menu",
		"label": "MENU",
		"offset": Vector2(-1.0, 0.0),
		"kind": "action",
		"action": "shinbun_menu",
		"fallback_keycode": KEY_M,
	},
	{
		"id": "drop",
		"label": "DROP",
		"offset": Vector2(0.0, -1.0),
		"kind": "action",
		"action": "shinbun_drop",
		"fallback_keycode": KEY_X,
	},
	{
		"id": "l1",
		"label": "L1",
		"shape": "shoulder",
		"side": "left",
		"kind": "action",
		"action": "shinbun_l1",
		"fallback_keycode": KEY_Q,
	},
	{
		"id": "r1",
		"label": "R1",
		"shape": "shoulder",
		"side": "right",
		"kind": "action",
		"action": "shinbun_r1",
		"fallback_keycode": KEY_E,
	},
]

@export var extra_framed_autoloads: Array[String] = []
@export var auto_hide_on_external_input: bool = true

var _base_viewport_size: Vector2 = BASE_VIEWPORT_SIZE
var _base_viewport_size_i: Vector2i = BASE_VIEWPORT_SIZE_I

var _canvas: Control = null
var _frame_layer: CanvasLayer = null
var _frame_backdrop: ColorRect = null
var _game_viewport: SubViewport = null
var _game_display: TextureRect = null

var _default_scale_aspect: Window.ContentScaleAspect = Window.CONTENT_SCALE_ASPECT_KEEP
var _force_mode: int = 0
var _display_mode: int = DisplayMode.AUTO
var _joypad_input_detected: bool = false
var _keyboard_input_detected: bool = false
var _test_joypads_override: Variant = null
var _test_mobile_override: Variant = null
var _overlay_enabled: bool = false
var _game_frame_active: bool = false
var _frame_sync_queued: bool = false
var _framed_nodes: Array[Node] = []
var _framed_current_scene: Node = null
var _registered_overlay_names: Array[String] = []
var _registered_overlay_nodes: Array[Node] = []
var _game_display_rect: Rect2 = Rect2(Vector2.ZERO, BASE_VIEWPORT_SIZE)

var _vp_size: Vector2 = BASE_VIEWPORT_SIZE
var _win_size_px: Vector2 = BASE_VIEWPORT_SIZE
var _final_xform: Transform2D = Transform2D.IDENTITY
var _safe_area_px: Rect2 = Rect2(Vector2.ZERO, BASE_VIEWPORT_SIZE)

var _test_metrics_active: bool = false
var _test_vp_size: Vector2 = BASE_VIEWPORT_SIZE
var _test_win_size_px: Vector2 = BASE_VIEWPORT_SIZE
var _test_final_xform: Transform2D = Transform2D.IDENTITY
var _test_safe_area_px: Rect2 = Rect2(Vector2.ZERO, BASE_VIEWPORT_SIZE)

var _ui_scale: float = 1.0
var _dpad_center: Vector2 = Vector2.ZERO
var _dpad_arm_thickness: float = 26.0
var _dpad_arm_extent: float = 39.0
var _dpad_hit_radius: float = 47.0
var _dpad_deadzone: float = 7.0

var _diamond_center: Vector2 = Vector2.ZERO
var _btn_radius: float = 14.5
var _btn_hit_radius: float = 17.5
var _diamond_orbit: float = 26.0
var _button_centers: Dictionary = {}
var _shoulder_size: Vector2 = Vector2(46.0, 20.0)
var _shoulder_corner_radius: float = 8.0
var _shoulder_hit_pad: float = 5.0
var _button_rects: Dictionary = {}

var _dpad_finger: int = -1
var _dpad_action: String = ""
var _button_fingers: Dictionary = {}
var _button_press_counts: Dictionary = {}
var _mouse_pressed: bool = false


func _ready() -> void:
	layer = OVERLAY_LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_read_base_viewport_size()
	_setup_game_frame()

	_canvas = Control.new()
	_canvas.name = "TouchOverlayCanvas"
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.draw.connect(_draw_overlay)
	add_child(_canvas)

	if get_tree() != null and get_tree().root != null:
		var root := get_tree().root
		_default_scale_aspect = root.content_scale_aspect
		if not root.child_entered_tree.is_connected(_on_root_child_entered):
			root.child_entered_tree.connect(_on_root_child_entered)

	var vp := get_viewport()
	if vp != null and not vp.size_changed.is_connected(_recompute_layout):
		vp.size_changed.connect(_recompute_layout)

	if not Input.joy_connection_changed.is_connected(_on_joy_connection_changed):
		Input.joy_connection_changed.connect(_on_joy_connection_changed)

	load_touch_settings()
	_recompute_layout()
	_refresh_enabled_state()


func _process(_delta: float) -> void:
	if not _overlay_enabled or _test_metrics_active:
		return
	var metrics := _query_display_metrics()
	if (
		metrics["vp_size"] != _vp_size
		or metrics["win_size"] != _win_size_px
		or metrics["final_xform"] != _final_xform
		or metrics["safe_area"] != _safe_area_px
	):
		_recompute_layout()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		_release_all_inputs()
	elif what == NOTIFICATION_EXIT_TREE:
		_release_all_inputs()
		if Input.joy_connection_changed.is_connected(_on_joy_connection_changed):
			Input.joy_connection_changed.disconnect(_on_joy_connection_changed)
		if DisplayServer.get_name() != "headless" and get_tree() != null:
			var root := get_tree().root
			if root != null:
				root.content_scale_aspect = _default_scale_aspect


func _input(event: InputEvent) -> void:
	_track_external_input(event)
	if not _overlay_enabled or _canvas == null:
		return
	if event is InputEventScreenTouch:
		_handle_screen_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		_handle_screen_drag(event as InputEventScreenDrag)
	elif event is InputEventMouseButton:
		_handle_mouse_button(event as InputEventMouseButton)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event as InputEventMouseMotion)


func _track_external_input(event: InputEvent) -> void:
	if event == null:
		return
	if event is InputEventJoypadButton:
		if (event as InputEventJoypadButton).pressed and not _joypad_input_detected:
			_joypad_input_detected = true
			_refresh_enabled_state()
	elif event is InputEventJoypadMotion:
		if absf((event as InputEventJoypadMotion).axis_value) >= 0.45 and not _joypad_input_detected:
			_joypad_input_detected = true
			_refresh_enabled_state()
	elif event is InputEventKey:
		var ek := event as InputEventKey
		if (
			ek.pressed
			and not ek.echo
			and ek.device != InputEvent.DEVICE_ID_EMULATION
			and not (ek.keycode in IGNORED_SYSTEM_KEYS)
		):
			if not _keyboard_input_detected:
				_keyboard_input_detected = true
				_refresh_enabled_state()
	elif event is InputEventScreenTouch:
		if (
			(event as InputEventScreenTouch).pressed
			and _keyboard_input_detected
			and not has_connected_joypad()
			and not _joypad_input_detected
		):
			_keyboard_input_detected = false
			_refresh_enabled_state()


func _unhandled_input(event: InputEvent) -> void:
	if not _game_frame_active or _game_viewport == null:
		return
	if (
		event is InputEventKey
		or event is InputEventJoypadButton
		or event is InputEventJoypadMotion
		or event is InputEventAction
	):
		_game_viewport.push_input(event, true)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var pos := _to_local_pos(mb.position)
		if (
			_game_display_rect.has_point(pos)
			and _game_display_rect.size.x > 0.0
			and _game_display_rect.size.y > 0.0
		):
			var dup := mb.duplicate() as InputEventMouseButton
			var rel := (pos - _game_display_rect.position) / _game_display_rect.size
			dup.position = rel * _base_viewport_size
			_game_viewport.push_input(dup, true)
			get_viewport().set_input_as_handled()


## Returns true when running on a mobile OS or mobile web runtime.
func is_mobile_device() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	for feat in ["mobile", "android", "ios", "web_android", "web_ios"]:
		if OS.has_feature(feat):
			return true
	return OS.get_name() in ["Android", "iOS"]


## Returns whether the touch overlay should currently be active.
func should_enable_overlay() -> bool:
	if _force_mode == 1:
		return true
	if _force_mode == -1:
		return false
	if DisplayServer.get_name() == "headless" and _test_mobile_override == null:
		return false
	if _display_mode == DisplayMode.OFF:
		return false
	if _display_mode == DisplayMode.ON:
		return true
	var emu_touch := bool(
		ProjectSettings.get_setting("input_devices/pointing/emulate_touch_from_mouse", false)
	)
	var mobile_or_emu := bool(_test_mobile_override) if _test_mobile_override != null else (is_mobile_device() or emu_touch)
	if not mobile_or_emu:
		return false
	if is_auto_hidden_by_external_input():
		return false
	return true


func load_touch_settings() -> void:
	if not FileAccess.file_exists(TOUCH_SETTINGS_PATH):
		return
	var sf := FileAccess.open(TOUCH_SETTINGS_PATH, FileAccess.READ)
	if sf == null:
		return
	var parsed: Variant = JSON.parse_string(sf.get_as_text())
	sf.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		var d := parsed as Dictionary
		if d.has("display_mode"):
			_display_mode = clampi(int(d["display_mode"]), DisplayMode.AUTO, DisplayMode.OFF)


func save_touch_settings() -> void:
	var sf := FileAccess.open(TOUCH_SETTINGS_PATH, FileAccess.WRITE)
	if sf == null:
		return
	sf.store_string(JSON.stringify({"display_mode": _display_mode}))
	sf.close()


func get_display_mode() -> int:
	return _display_mode


func get_display_mode_label() -> String:
	return DISPLAY_MODE_LABELS[clampi(_display_mode, 0, DISPLAY_MODE_LABELS.size() - 1)]


func set_display_mode(mode: int, persist: bool = true) -> void:
	var clamped := clampi(mode, DisplayMode.AUTO, DisplayMode.OFF)
	if clamped in [DisplayMode.AUTO, DisplayMode.ON]:
		_keyboard_input_detected = false
	_display_mode = clamped
	if persist:
		save_touch_settings()
	display_mode_changed.emit(_display_mode)
	_refresh_enabled_state()


func cycle_display_mode(step: int = 1, persist: bool = true) -> int:
	var next_mode := posmod(_display_mode + step, DISPLAY_MODE_LABELS.size())
	set_display_mode(next_mode, persist)
	return _display_mode


func _is_real_joypad(device_id: int) -> bool:
	if Input.is_joy_known(device_id):
		return true
	var jname := Input.get_joy_name(device_id).strip_edges().to_lower()
	if jname.is_empty():
		return false
	for sub in IGNORED_JOYPAD_NAME_SUBSTRINGS:
		if jname.contains(sub):
			return false
	return true


func has_connected_joypad() -> bool:
	if _test_joypads_override != null:
		return not (_test_joypads_override as Array).is_empty()
	for jid in Input.get_connected_joypads():
		if _is_real_joypad(int(jid)):
			return true
	return false


func is_auto_hidden_by_external_input() -> bool:
	return auto_hide_on_external_input and (has_connected_joypad() or _joypad_input_detected or _keyboard_input_detected)


func set_test_connected_joypads(joypads: Variant) -> void:
	_test_joypads_override = joypads
	if joypads == null or (joypads as Array).is_empty():
		_joypad_input_detected = false
	_refresh_enabled_state()


func set_test_mobile_override(val: Variant) -> void:
	_test_mobile_override = val
	_refresh_enabled_state()


func reset_external_input_detection() -> void:
	_joypad_input_detected = false
	_keyboard_input_detected = false
	_refresh_enabled_state()


func _on_joy_connection_changed(_device: int, connected: bool) -> void:
	if not connected and not has_connected_joypad():
		_joypad_input_detected = false
	_refresh_enabled_state()


## Forces the overlay on or off regardless of platform detection.
func set_force_enabled(enabled: bool) -> void:
	_force_mode = 1 if enabled else -1
	_refresh_enabled_state()


## Clears any forced override and restores automatic device detection.
func clear_force_enabled() -> void:
	_force_mode = 0
	_refresh_enabled_state()


## Registers a custom overlay Node or root-child/autoload name to be framed inside the SubViewport.
func register_framed_overlay(target: Variant) -> void:
	var changed := false
	if target is String or target is StringName:
		var name_str := String(target).strip_edges()
		if not name_str.is_empty() and name_str not in _registered_overlay_names:
			_registered_overlay_names.append(name_str)
			changed = true
	elif target is Node:
		var node := target as Node
		if (
			node != null
			and is_instance_valid(node)
			and node != self
			and node != _frame_layer
			and node not in _registered_overlay_nodes
		):
			_registered_overlay_nodes.append(node)
			changed = true
	if changed and (_overlay_enabled or _game_frame_active):
		_schedule_frame_sync()


## Unregisters a previously registered custom overlay Node or name and restores it if framed.
func unregister_framed_overlay(target: Variant) -> void:
	var root := get_tree().root if get_tree() != null else null
	if target is String or target is StringName:
		var name_str := String(target).strip_edges()
		_registered_overlay_names.erase(name_str)
		if not name_str.is_empty() and _should_restore_by_name(name_str):
			for i in range(_framed_nodes.size() - 1, -1, -1):
				var node := _framed_nodes[i]
				if node != null and is_instance_valid(node) and String(node.name) == name_str:
					if root != null and node.get_parent() == _game_viewport:
						node.reparent(root, false)
					_framed_nodes.remove_at(i)
	elif target is Node:
		var node := target as Node
		_registered_overlay_nodes.erase(node)
		if node != null and is_instance_valid(node):
			if root != null and node.get_parent() == _game_viewport:
				node.reparent(root, false)
			_framed_nodes.erase(node)


## Returns all currently framed valid nodes.
func get_framed_nodes() -> Array[Node]:
	var out: Array[Node] = []
	for node in _framed_nodes:
		if node != null and is_instance_valid(node):
			out.append(node)
	return out


## Returns the SubViewport used to frame the game and overlay layers.
func get_game_viewport() -> SubViewport:
	return _game_viewport


## Overrides display metrics for headless layout verification.
func set_test_display_metrics(
	vp_size: Vector2, win_size: Vector2, final_xform: Transform2D, safe_area: Rect2
) -> void:
	_test_metrics_active = true
	_test_vp_size = vp_size
	_test_win_size_px = win_size
	_test_final_xform = final_xform
	_test_safe_area_px = safe_area
	_recompute_layout()


## Clears test display metric overrides and restores live viewport queries.
func clear_test_display_metrics() -> void:
	_test_metrics_active = false
	_recompute_layout()


## Returns true when the touch overlay is currently enabled and visible.
func is_overlay_enabled() -> bool:
	return _overlay_enabled


## Returns true when the centered game SubViewport frame is active.
func is_game_frame_active() -> bool:
	return _game_frame_active


## Returns the centered game display rectangle in overlay canvas coordinates.
func get_game_display_rect() -> Rect2:
	return _game_display_rect


## Returns the center position of the D-pad in overlay canvas coordinates.
func get_dpad_center() -> Vector2:
	return _dpad_center


## Returns the center position of the 4-button diamond in overlay canvas coordinates.
func get_diamond_center() -> Vector2:
	return _diamond_center


## Returns the center position of a named action button ("ok", "back", "menu", "drop", "l1", "r1").
func get_button_center(button_id: String) -> Vector2:
	return _button_centers.get(button_id, Vector2.ZERO)


## Returns the hit/draw rectangle of a shoulder button ("l1", "r1"), or an empty Rect2.
func get_button_rect(button_id: String) -> Rect2:
	return _button_rects.get(button_id, Rect2())


func _read_base_viewport_size() -> void:
	var w := maxi(
		1, int(ProjectSettings.get_setting("display/window/size/viewport_width", BASE_VIEWPORT_SIZE_I.x))
	)
	var h := maxi(
		1, int(ProjectSettings.get_setting("display/window/size/viewport_height", BASE_VIEWPORT_SIZE_I.y))
	)
	_base_viewport_size_i = Vector2i(w, h)
	_base_viewport_size = Vector2(float(w), float(h))
	_game_display_rect = Rect2(Vector2.ZERO, _base_viewport_size)
	_vp_size = _base_viewport_size
	_win_size_px = _base_viewport_size
	_safe_area_px = Rect2(Vector2.ZERO, _base_viewport_size)


func _setup_game_frame() -> void:
	_frame_layer = CanvasLayer.new()
	_frame_layer.name = "GameFrameLayer"
	_frame_layer.layer = FRAME_LAYER
	_frame_layer.visible = false
	add_child(_frame_layer)

	_frame_backdrop = ColorRect.new()
	_frame_backdrop.name = "BlackBackdrop"
	_frame_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frame_backdrop.color = Color(0.0, 0.0, 0.0, 1.0)
	_frame_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame_layer.add_child(_frame_backdrop)

	_game_viewport = SubViewport.new()
	_game_viewport.name = "GameViewport"
	_game_viewport.disable_3d = true
	_game_viewport.transparent_bg = false
	_game_viewport.handle_input_locally = true
	_game_viewport.canvas_item_default_texture_filter = (
		Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	)
	_game_viewport.size = _base_viewport_size_i
	_game_viewport.size_2d_override = _base_viewport_size_i
	_game_viewport.size_2d_override_stretch = true
	_game_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_frame_layer.add_child(_game_viewport)

	_game_display = TextureRect.new()
	_game_display.name = "GameDisplay"
	_game_display.texture = _game_viewport.get_texture()
	_game_display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_game_display.stretch_mode = TextureRect.STRETCH_SCALE
	_game_display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_game_display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame_layer.add_child(_game_display)


func _refresh_enabled_state() -> void:
	var next_enabled := should_enable_overlay()
	if not next_enabled:
		_release_all_inputs()
	_overlay_enabled = next_enabled
	visible = _overlay_enabled
	_schedule_frame_sync()
	if _canvas != null:
		_canvas.queue_redraw()


func _schedule_frame_sync() -> void:
	if _frame_sync_queued:
		return
	_frame_sync_queued = true
	_sync_game_frame.call_deferred()


func _should_frame_root_node(node: Node) -> bool:
	if node == null or node == self or node == _frame_layer:
		return false
	var tree := get_tree()
	if tree != null and node == tree.current_scene:
		return true
	var nname := String(node.name)
	if nname in DEFAULT_FRAMED_AUTOLOAD_NAMES or nname in extra_framed_autoloads:
		return true
	if nname in _registered_overlay_names or node in _registered_overlay_nodes:
		return true
	return false


func _should_restore_by_name(name_str: String) -> bool:
	if name_str in DEFAULT_FRAMED_AUTOLOAD_NAMES or name_str in extra_framed_autoloads:
		return false
	var cur := get_tree().current_scene if get_tree() != null else null
	if cur != null and String(cur.name) == name_str:
		return false
	if _framed_current_scene != null and is_instance_valid(_framed_current_scene) and String(_framed_current_scene.name) == name_str:
		return false
	return true


func _on_root_child_entered(node: Node) -> void:
	if not _game_frame_active or node == null or node == self or node == _frame_layer:
		return
	if (
		get_tree() != null
		and node.get_parent() == get_tree().root
		and node not in _framed_nodes
		and _should_frame_root_node(node)
	):
		_schedule_frame_sync()


func _sync_game_frame() -> void:
	_frame_sync_queued = false
	if not is_inside_tree() or get_tree() == null or get_tree().root == null:
		return
	var root := get_tree().root

	if _overlay_enabled:
		_frame_layer.visible = true
		_game_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		for autoload_name in DEFAULT_FRAMED_AUTOLOAD_NAMES:
			_frame_node(root.get_node_or_null(autoload_name))
		for extra_name in extra_framed_autoloads:
			if not extra_name.is_empty():
				_frame_node(root.get_node_or_null(extra_name))
		for reg_name in _registered_overlay_names:
			_frame_node(root.get_node_or_null(reg_name))
		var valid_nodes: Array[Node] = []
		for reg_node in _registered_overlay_nodes:
			if reg_node != null and is_instance_valid(reg_node):
				valid_nodes.append(reg_node)
				_frame_node(reg_node)
		_registered_overlay_nodes = valid_nodes
		var cur_scene := get_tree().current_scene
		if cur_scene != null and cur_scene != self and cur_scene != _frame_layer:
			_framed_current_scene = cur_scene
			_frame_node(cur_scene)
		elif _framed_current_scene != null and is_instance_valid(_framed_current_scene):
			_frame_node(_framed_current_scene)
		_game_frame_active = true
		_apply_window_scale_aspect()
		_recompute_layout()
	else:
		_game_frame_active = false
		_restore_framed_nodes(root)
		_game_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_frame_layer.visible = false
		_apply_window_scale_aspect()
		_recompute_layout()


func _frame_node(node: Node) -> void:
	if node == null or not is_instance_valid(node) or _game_viewport == null:
		return
	if node == self or node == _frame_layer:
		return
	if node.get_parent() != _game_viewport:
		node.reparent(_game_viewport, false)
	if node not in _framed_nodes:
		_framed_nodes.append(node)


func _restore_framed_nodes(root: Window) -> void:
	for node in _framed_nodes:
		if node != null and is_instance_valid(node) and node.get_parent() == _game_viewport:
			node.reparent(root, false)
	_framed_nodes.clear()
	if (
		_framed_current_scene != null
		and is_instance_valid(_framed_current_scene)
		and _framed_current_scene.get_parent() == root
		and get_tree() != null
		and get_tree().current_scene == null
	):
		get_tree().current_scene = _framed_current_scene
	_framed_current_scene = null


func _apply_window_scale_aspect() -> void:
	if DisplayServer.get_name() == "headless" or _test_metrics_active:
		return
	if get_tree() == null:
		return
	var root := get_tree().root
	if root == null:
		return
	root.content_scale_aspect = (
		Window.CONTENT_SCALE_ASPECT_EXPAND if _overlay_enabled else _default_scale_aspect
	)


func _query_display_metrics() -> Dictionary:
	if _test_metrics_active:
		return {
			"vp_size": _test_vp_size,
			"win_size": _test_win_size_px,
			"final_xform": _test_final_xform,
			"safe_area": _test_safe_area_px,
		}

	var vp := get_viewport()
	var vp_size := vp.get_visible_rect().size if vp != null else _base_viewport_size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		vp_size = _base_viewport_size

	var final_xform := vp.get_final_transform() if vp != null else Transform2D.IDENTITY
	var win_size := Vector2(DisplayServer.window_get_size())
	if win_size.x <= 0.0 or win_size.y <= 0.0:
		win_size = Vector2(vp.size) if vp != null else vp_size
	if win_size.x <= 0.0 or win_size.y <= 0.0:
		win_size = vp_size

	var raw_safe := Rect2(DisplayServer.get_display_safe_area())
	var full_win := Rect2(Vector2.ZERO, win_size)
	var safe_area := full_win
	if raw_safe.size.x > 0.0 and raw_safe.size.y > 0.0:
		var clipped := raw_safe.intersection(full_win)
		if clipped.size.x > 0.0 and clipped.size.y > 0.0:
			safe_area = clipped

	return {
		"vp_size": vp_size,
		"win_size": win_size,
		"final_xform": final_xform,
		"safe_area": safe_area,
	}


func _recompute_layout() -> void:
	var metrics := _query_display_metrics()
	_vp_size = metrics["vp_size"]
	_win_size_px = metrics["win_size"]
	_final_xform = metrics["final_xform"]
	_safe_area_px = metrics["safe_area"]

	var min_ratio := minf(
		_vp_size.x / _base_viewport_size.x, _vp_size.y / _base_viewport_size.y
	)
	_ui_scale = clampf(min_ratio, 0.75, 1.5)

	var game_sz := _base_viewport_size * min_ratio
	var game_pos := (_vp_size - game_sz) * 0.5
	_game_display_rect = Rect2(game_pos, game_sz)
	if _game_display != null:
		_game_display.position = game_pos
		_game_display.size = game_sz
	if not _test_metrics_active and _game_viewport != null:
		var sx := _final_xform.x.x if _final_xform.x.x > 0.001 else 1.0
		var sy := _final_xform.y.y if _final_xform.y.y > 0.001 else 1.0
		var target_vp_sz := Vector2i(
			clampi(int(roundf(game_sz.x * sx)), _base_viewport_size_i.x, 4096),
			clampi(int(roundf(game_sz.y * sy)), _base_viewport_size_i.y, 4096),
		)
		if _game_viewport.size != target_vp_sz:
			_game_viewport.size = target_vp_sz

	var side_margin := 5.0 * _ui_scale
	var bottom_margin := 12.0 * _ui_scale

	_dpad_arm_thickness = 26.0 * _ui_scale
	_dpad_arm_extent = 39.0 * _ui_scale
	_dpad_hit_radius = 47.0 * _ui_scale
	_dpad_deadzone = 7.0 * _ui_scale

	_btn_radius = 14.5 * _ui_scale
	_btn_hit_radius = 17.5 * _ui_scale
	_diamond_orbit = 26.0 * _ui_scale
	_shoulder_size = Vector2(46.0, 20.0) * _ui_scale
	_shoulder_corner_radius = 8.0 * _ui_scale
	_shoulder_hit_pad = 5.0 * _ui_scale

	var bounds := _compute_logical_bounds()
	var safe_left: float = bounds.x
	var safe_top: float = bounds.y
	var safe_right: float = bounds.z
	var safe_bottom: float = bounds.w

	var dpad_w := _dpad_arm_extent * 2.0
	var dpad_x := safe_left + side_margin + _dpad_arm_extent
	if game_pos.x - safe_left >= dpad_w + side_margin * 2.0:
		dpad_x = (safe_left + game_pos.x) * 0.5
	_dpad_center = Vector2(dpad_x, safe_bottom - bottom_margin - _dpad_arm_extent)

	var diamond_span := _diamond_orbit + _btn_radius
	var diamond_w := diamond_span * 2.0
	var game_right := game_pos.x + game_sz.x
	var diamond_x := safe_right - side_margin - diamond_span
	if safe_right - game_right >= diamond_w + side_margin * 2.0:
		diamond_x = (game_right + safe_right) * 0.5
	_diamond_center = Vector2(diamond_x, safe_bottom - bottom_margin - diamond_span)

	var top_margin := 12.0 * _ui_scale
	var min_shoulder_y := safe_top + 2.0 * _ui_scale + _shoulder_size.y * 0.5
	var max_shoulder_y := minf(_dpad_center.y - _dpad_hit_radius, _diamond_center.y - _diamond_orbit - _btn_hit_radius) - _shoulder_size.y * 0.5 - 4.0 * _ui_scale
	var shoulder_y := clampf(safe_top + top_margin + _shoulder_size.y * 0.5, min_shoulder_y, maxf(min_shoulder_y, max_shoulder_y))

	_button_centers.clear()
	_button_rects.clear()
	for spec in BUTTON_SPECS:
		var bid := String(spec["id"])
		if String(spec.get("shape", "circle")) == "shoulder":
			var cx := _dpad_center.x if String(spec.get("side", "left")) == "left" else _diamond_center.x
			cx = clampf(cx, safe_left + side_margin + _shoulder_size.x * 0.5, safe_right - side_margin - _shoulder_size.x * 0.5)
			var center := Vector2(cx, shoulder_y)
			_button_centers[bid] = center
			_button_rects[bid] = Rect2(center - _shoulder_size * 0.5, _shoulder_size)
		else:
			var offset: Vector2 = spec["offset"]
			_button_centers[bid] = _diamond_center + offset * _diamond_orbit

	if _canvas != null:
		_canvas.queue_redraw()


func _compute_logical_bounds() -> Vector4:
	var sx := _final_xform.x.x
	var sy := _final_xform.y.y
	var ox := _final_xform.origin.x
	var oy := _final_xform.origin.y

	if sx <= 0.001 or sy <= 0.001:
		return Vector4(0.0, 0.0, _vp_size.x, _vp_size.y)

	var safe_left := clampf((_safe_area_px.position.x - ox) / sx, 0.0, _vp_size.x * 0.25)
	var safe_top := clampf((_safe_area_px.position.y - oy) / sy, 0.0, _vp_size.y * 0.25)
	var safe_right := clampf((_safe_area_px.end.x - ox) / sx, _vp_size.x * 0.75, _vp_size.x)
	var safe_bottom := clampf((_safe_area_px.end.y - oy) / sy, _vp_size.y * 0.5, _vp_size.y)
	return Vector4(safe_left, safe_top, safe_right, safe_bottom)


func _to_local_pos(event_pos: Vector2) -> Vector2:
	if _canvas == null:
		return event_pos
	return _canvas.get_global_transform_with_canvas().affine_inverse() * event_pos


func _handle_screen_touch(ev: InputEventScreenTouch) -> void:
	var pos := _to_local_pos(ev.position)
	if ev.pressed:
		if _press_pointer(ev.index, pos):
			get_viewport().set_input_as_handled()
	else:
		if _release_pointer(ev.index):
			get_viewport().set_input_as_handled()


func _handle_screen_drag(ev: InputEventScreenDrag) -> void:
	var pos := _to_local_pos(ev.position)
	if _drag_pointer(ev.index, pos):
		get_viewport().set_input_as_handled()


func _handle_mouse_button(ev: InputEventMouseButton) -> void:
	var pos := _to_local_pos(ev.position)
	if ev.device == InputEvent.DEVICE_ID_EMULATION:
		if _dpad_finger != -1 or not _button_fingers.is_empty() or _point_hits_any_control(pos):
			get_viewport().set_input_as_handled()
		return

	if ev.button_index != MOUSE_BUTTON_LEFT:
		return
	var emu_touch := bool(
		ProjectSettings.get_setting("input_devices/pointing/emulate_touch_from_mouse", false)
	)
	if emu_touch:
		if _dpad_finger != -1 or not _button_fingers.is_empty() or _point_hits_any_control(pos):
			get_viewport().set_input_as_handled()
		return

	if ev.pressed:
		if _press_pointer(MOUSE_FINGER_ID, pos):
			_mouse_pressed = true
			get_viewport().set_input_as_handled()
	elif _mouse_pressed:
		_mouse_pressed = false
		if _release_pointer(MOUSE_FINGER_ID):
			get_viewport().set_input_as_handled()


func _handle_mouse_motion(ev: InputEventMouseMotion) -> void:
	var pos := _to_local_pos(ev.position)
	if ev.device == InputEvent.DEVICE_ID_EMULATION:
		if _dpad_finger != -1 or not _button_fingers.is_empty() or _point_hits_any_control(pos):
			get_viewport().set_input_as_handled()
		return

	var emu_touch := bool(
		ProjectSettings.get_setting("input_devices/pointing/emulate_touch_from_mouse", false)
	)
	if emu_touch:
		if _dpad_finger != -1 or not _button_fingers.is_empty():
			get_viewport().set_input_as_handled()
		return

	if _mouse_pressed and _drag_pointer(MOUSE_FINGER_ID, pos):
		get_viewport().set_input_as_handled()


func _press_pointer(finger_id: int, pos: Vector2) -> bool:
	var btn_id := _hit_test_button(pos)
	if not btn_id.is_empty():
		_assign_button_finger(finger_id, btn_id)
		return true

	if _dpad_finger == -1 and pos.distance_to(_dpad_center) <= _dpad_hit_radius:
		_dpad_finger = finger_id
		var next_dir := _hit_test_dpad_dir(pos, false)
		_set_dpad_action(next_dir)
		if _canvas != null:
			_canvas.queue_redraw()
		return true

	return false


func _drag_pointer(finger_id: int, pos: Vector2) -> bool:
	if finger_id == _dpad_finger:
		var next_dir := _hit_test_dpad_dir(pos, true)
		_set_dpad_action(next_dir)
		return true

	if _button_fingers.has(finger_id):
		var hovered := _hit_test_button(pos)
		var prev := String(_button_fingers[finger_id])
		if hovered != prev:
			_unassign_button_finger(finger_id)
			if not hovered.is_empty():
				_assign_button_finger(finger_id, hovered)
		return true

	return false


func _release_pointer(finger_id: int) -> bool:
	var consumed := false
	if finger_id == _dpad_finger:
		_dpad_finger = -1
		_set_dpad_action("")
		if _canvas != null:
			_canvas.queue_redraw()
		consumed = true

	if _button_fingers.has(finger_id):
		_unassign_button_finger(finger_id)
		consumed = true

	return consumed


func _point_hits_any_control(pos: Vector2) -> bool:
	if not _hit_test_button(pos).is_empty():
		return true
	return pos.distance_to(_dpad_center) <= _dpad_hit_radius


func _hit_test_button(pos: Vector2) -> String:
	var best_id := ""
	var best_dist := INF
	for spec in BUTTON_SPECS:
		var bid := String(spec["id"])
		var center: Vector2 = _button_centers.get(bid, Vector2.ZERO)
		var dist := pos.distance_to(center)
		if String(spec.get("shape", "circle")) == "shoulder":
			var rect: Rect2 = _button_rects.get(bid, Rect2())
			if rect.size != Vector2.ZERO and rect.grow(_shoulder_hit_pad).has_point(pos) and dist < best_dist:
				best_dist = dist
				best_id = bid
		elif dist <= _btn_hit_radius and dist < best_dist:
			best_dist = dist
			best_id = bid
	return best_id


func _hit_test_dpad_dir(pos: Vector2, allow_outside: bool) -> String:
	var delta := pos - _dpad_center
	var dist := delta.length()
	if not allow_outside and dist > _dpad_hit_radius:
		return ""
	if dist < _dpad_deadzone:
		return ""
	if absf(delta.x) >= absf(delta.y):
		return "ui_right" if delta.x > 0.0 else "ui_left"
	return "ui_down" if delta.y > 0.0 else "ui_up"


func _set_dpad_action(next_action: String) -> void:
	if _dpad_action == next_action:
		return
	if not _dpad_action.is_empty():
		_emit_action_event(_dpad_action, false)
	_dpad_action = next_action
	if not _dpad_action.is_empty():
		_emit_action_event(_dpad_action, true)
	if _canvas != null:
		_canvas.queue_redraw()


func _assign_button_finger(finger_id: int, button_id: String) -> void:
	_button_fingers[finger_id] = button_id
	var prev_count := int(_button_press_counts.get(button_id, 0))
	_button_press_counts[button_id] = prev_count + 1
	if prev_count == 0:
		_emit_button_spec(button_id, true)
	if _canvas != null:
		_canvas.queue_redraw()


func _unassign_button_finger(finger_id: int) -> void:
	if not _button_fingers.has(finger_id):
		return
	var button_id := String(_button_fingers[finger_id])
	_button_fingers.erase(finger_id)
	var next_count := maxi(0, int(_button_press_counts.get(button_id, 0)) - 1)
	_button_press_counts[button_id] = next_count
	if next_count == 0:
		_emit_button_spec(button_id, false)
	if _canvas != null:
		_canvas.queue_redraw()


func _emit_button_spec(button_id: String, pressed: bool) -> void:
	for spec in BUTTON_SPECS:
		if String(spec["id"]) == button_id:
			if String(spec["kind"]) == "action":
				var act := String(spec["action"])
				if InputMap.has_action(act):
					_emit_action_event(act, pressed)
				elif spec.has("fallback_keycode"):
					_emit_key_event(int(spec["fallback_keycode"]) as Key, pressed)
			else:
				_emit_key_event(int(spec["keycode"]) as Key, pressed)
			return


func _emit_action_event(action_name: String, pressed: bool) -> void:
	if InputMap.has_action(action_name):
		if pressed:
			Input.action_press(action_name)
		else:
			Input.action_release(action_name)
	var ev := InputEventAction.new()
	ev.action = action_name
	ev.pressed = pressed
	ev.strength = 1.0 if pressed else 0.0
	_push_viewport_input.call_deferred(ev)


func _emit_key_event(keycode: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.device = InputEvent.DEVICE_ID_EMULATION
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.pressed = pressed
	ev.echo = false
	_push_viewport_input.call_deferred(ev)


func _push_viewport_input(ev: InputEvent) -> void:
	if not is_inside_tree():
		return
	var target_vp: Viewport = (
		_game_viewport if _game_frame_active and _game_viewport != null else get_viewport()
	)
	if target_vp != null:
		target_vp.push_input(ev, true)


func _release_all_inputs() -> void:
	var changed := false
	if _dpad_finger != -1 or not _dpad_action.is_empty():
		_dpad_finger = -1
		_set_dpad_action("")
		changed = true
	if not _button_fingers.is_empty():
		var active_ids := _button_fingers.keys()
		for fid in active_ids:
			_unassign_button_finger(int(fid))
		changed = true
	_mouse_pressed = false
	if changed and _canvas != null:
		_canvas.queue_redraw()


func _draw_overlay() -> void:
	if not _overlay_enabled or _canvas == null:
		return
	_draw_dpad()
	_draw_action_buttons()


func _draw_dpad() -> void:
	var h := _dpad_arm_thickness * 0.5
	var e := _dpad_arm_extent
	var c := _dpad_center

	var cross_pts := PackedVector2Array([
		c + Vector2(-h, -e),
		c + Vector2(h, -e),
		c + Vector2(h, -h),
		c + Vector2(e, -h),
		c + Vector2(e, h),
		c + Vector2(h, h),
		c + Vector2(h, e),
		c + Vector2(-h, e),
		c + Vector2(-h, h),
		c + Vector2(-e, h),
		c + Vector2(-e, -h),
		c + Vector2(-h, -h),
	])
	_canvas.draw_colored_polygon(cross_pts, FILL_IDLE)

	var active_rect := _get_dpad_arm_rect(_dpad_action, h, e)
	if active_rect.size != Vector2.ZERO:
		_canvas.draw_rect(active_rect, FILL_PRESSED, true)

	var closed := PackedVector2Array(cross_pts)
	closed.append(cross_pts[0])
	_canvas.draw_polyline(closed, HALO_IDLE, 1.8 * _ui_scale, true)
	var border_col := OUTLINE_PRESSED if not _dpad_action.is_empty() else OUTLINE_IDLE
	_canvas.draw_polyline(closed, border_col, 1.0 * _ui_scale, true)

	_canvas.draw_arc(c, 4.0 * _ui_scale, 0.0, TAU, 18, OUTLINE_IDLE, 0.9 * _ui_scale, true)

	for dir_name in DPAD_ACTIONS:
		_draw_dpad_chevron(dir_name, dir_name == _dpad_action)


func _get_dpad_arm_rect(dir_name: String, h: float, e: float) -> Rect2:
	var c := _dpad_center
	match dir_name:
		"ui_up":
			return Rect2(c + Vector2(-h, -e), Vector2(h * 2.0, e - h))
		"ui_right":
			return Rect2(c + Vector2(h, -h), Vector2(e - h, h * 2.0))
		"ui_down":
			return Rect2(c + Vector2(-h, h), Vector2(h * 2.0, e - h))
		"ui_left":
			return Rect2(c + Vector2(-e, -h), Vector2(e - h, h * 2.0))
	return Rect2()


func _draw_dpad_chevron(dir_name: String, pressed: bool) -> void:
	var arm_mid := (_dpad_arm_thickness * 0.5 + _dpad_arm_extent) * 0.5
	var tip := 3.8 * _ui_scale
	var base := 3.1 * _ui_scale
	var c := _dpad_center
	var pts := PackedVector2Array()

	match dir_name:
		"ui_up":
			var p := c + Vector2(0.0, -arm_mid)
			pts = PackedVector2Array([
				p + Vector2(0.0, -tip), p + Vector2(base, base), p + Vector2(-base, base)
			])
		"ui_right":
			var p := c + Vector2(arm_mid, 0.0)
			pts = PackedVector2Array([
				p + Vector2(tip, 0.0), p + Vector2(-base, base), p + Vector2(-base, -base)
			])
		"ui_down":
			var p := c + Vector2(0.0, arm_mid)
			pts = PackedVector2Array([
				p + Vector2(0.0, tip), p + Vector2(-base, -base), p + Vector2(base, -base)
			])
		"ui_left":
			var p := c + Vector2(-arm_mid, 0.0)
			pts = PackedVector2Array([
				p + Vector2(-tip, 0.0), p + Vector2(base, -base), p + Vector2(base, base)
			])

	_canvas.draw_colored_polygon(pts, LABEL_PRESSED if pressed else LABEL_IDLE)


func _build_rounded_rect_points(rect: Rect2, radius: float) -> PackedVector2Array:
	var r := clampf(radius, 0.0, minf(rect.size.x, rect.size.y) * 0.5)
	var pts := PackedVector2Array()
	if r <= 0.1:
		pts.append(rect.position)
		pts.append(Vector2(rect.end.x, rect.position.y))
		pts.append(rect.end)
		pts.append(Vector2(rect.position.x, rect.end.y))
		return pts
	var corners: Array[Dictionary] = [
		{"c": rect.position + Vector2(r, r), "a0": PI, "a1": PI * 1.5},
		{"c": Vector2(rect.end.x - r, rect.position.y + r), "a0": PI * 1.5, "a1": TAU},
		{"c": rect.end - Vector2(r, r), "a0": 0.0, "a1": PI * 0.5},
		{"c": Vector2(rect.position.x + r, rect.end.y - r), "a0": PI * 0.5, "a1": PI},
	]
	var steps := 5
	for corner in corners:
		var c: Vector2 = corner["c"]
		var a0: float = corner["a0"]
		var a1: float = corner["a1"]
		for i in range(steps + 1):
			var ang := lerpf(a0, a1, float(i) / float(steps))
			pts.append(c + Vector2(cos(ang), sin(ang)) * r)
	return pts


func _draw_action_buttons() -> void:
	var font := ThemeDB.fallback_font
	for spec in BUTTON_SPECS:
		var bid := String(spec["id"])
		var label := String(spec["label"])
		var center: Vector2 = _button_centers.get(bid, Vector2.ZERO)
		var pressed := int(_button_press_counts.get(bid, 0)) > 0
		var is_shoulder := String(spec.get("shape", "circle")) == "shoulder"
		var ring_col := OUTLINE_PRESSED if pressed else OUTLINE_IDLE
		var ring_w := (1.2 if pressed else 1.0) * _ui_scale
		var max_label_w := _btn_radius * 1.7

		if is_shoulder:
			var rect: Rect2 = _button_rects.get(bid, Rect2(center - _shoulder_size * 0.5, _shoulder_size))
			max_label_w = maxf(8.0, rect.size.x - 8.0 * _ui_scale)
			var pill_pts := _build_rounded_rect_points(rect, _shoulder_corner_radius)
			_canvas.draw_colored_polygon(pill_pts, FILL_PRESSED if pressed else FILL_IDLE)
			var closed := PackedVector2Array(pill_pts)
			closed.append(pill_pts[0])
			_canvas.draw_polyline(closed, HALO_IDLE, 1.8 * _ui_scale, true)
			_canvas.draw_polyline(closed, ring_col, ring_w, true)
		else:
			_canvas.draw_circle(center, _btn_radius, FILL_PRESSED if pressed else FILL_IDLE)
			_canvas.draw_arc(center, _btn_radius, 0.0, TAU, 32, HALO_IDLE, 1.8 * _ui_scale, true)
			_canvas.draw_arc(center, _btn_radius, 0.0, TAU, 32, ring_col, ring_w, true)

		if font == null:
			continue
		var fs := maxi(5, int(round((8.5 if label.length() <= 2 else 7.0) * _ui_scale)))
		var sz := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs)
		if sz.x > max_label_w and fs > 5:
			fs -= 1
			sz = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs)
		var text_y := center.y + (font.get_ascent(fs) - font.get_descent(fs)) * 0.5
		var text_pos := Vector2(center.x - sz.x * 0.5, text_y)
		var shadow_off := Vector2(0.6, 0.6) * _ui_scale
		_canvas.draw_string(
			font, text_pos + shadow_off, label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs, LABEL_SHADOW
		)
		var lbl_col := LABEL_PRESSED if pressed else LABEL_IDLE
		_canvas.draw_string(font, text_pos, label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs, lbl_col)
