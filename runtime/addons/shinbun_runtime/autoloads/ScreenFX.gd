extends CanvasLayer
## PS1 RPG Maker ScreenFX autoload.
## Replicates PSX fade curves, screen tinting, flashes, camera shake,
## frame-accurate waits, weather/screen effects, and Message 2 banners via Tween/await.

signal fade_completed()
signal flash_completed()
signal shake_completed()
signal banner_closed()
signal title_sequence_completed()
signal _title_ov_dismissed()

const PS1_CAM_DIRS: Array[Vector2] = [
	Vector2(0.0, -1.0),
	Vector2(1.0, 0.0),
	Vector2(0.0, 1.0),
	Vector2(-1.0, 0.0),
]

@export_group("PS1 Timing & Curves")
@export var frame_duration_sec: float = 0.1
@export var default_fade_sec: float = 1.0
@export var teleport_fade_sec: float = 40.0 / 60.0
@export var color_fade_sec: float = 80.0 / 60.0
@export var swing_screen_frames: int = 16
@export var swing_screen_min_px: int = -3
@export var swing_screen_max_px: int = 4
@export var camera_shift_sec: float = 0.35
@export var banner_height_ratio: float = 0.33
@export var banner_close_sec: float = 0.24
@export var use_ps1_stepped_fade: bool = true
@export var ps1_fade_steps: int = 8

var _tint_rect: ColorRect
var _flash_rect: ColorRect
var _fx_container: Control
var _banner_panel: ColorRect
var _banner_label: Label
var _title_ov_layer: CanvasLayer
var _title_ov_root: Control
var _title_ov_bg_rect: TextureRect
var _title_ov_label: Label
var _title_ov_active: bool = false
var _current_tint: Color = Color(0.0, 0.0, 0.0, 0.0)
var _active_shake_tween: Tween


func _ready() -> void:
	layer = 50
	_tint_rect = ColorRect.new()
	_tint_rect.name = "ScreenTintRect"
	_tint_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tint_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tint_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	add_child(_tint_rect)

	_flash_rect = ColorRect.new()
	_flash_rect.name = "ScreenFlashRect"
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.color = Color(1.0, 1.0, 1.0, 0.0)
	add_child(_flash_rect)

	_fx_container = Control.new()
	_fx_container.name = "ScreenEffectContainer"
	_fx_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx_container)

	_banner_panel = ColorRect.new()
	_banner_panel.name = "Message2Banner"
	_banner_panel.visible = false
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.color = Color(0.0, 0.0, 0.0, 0.92)
	add_child(_banner_panel)

	_banner_label = Label.new()
	_banner_label.name = "Message2Label"
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_banner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_label.add_theme_font_size_override("font_size", 11)
	_banner_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_banner_label.add_theme_constant_override("outline_size", 2)
	_banner_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_banner_panel.add_child(_banner_label)

	_title_ov_layer = CanvasLayer.new()
	_title_ov_layer.name = "DisplayTitleOverlay"
	_title_ov_layer.layer = 60
	_title_ov_layer.visible = false
	add_child(_title_ov_layer)

	_title_ov_root = Control.new()
	_title_ov_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title_ov_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_ov_layer.add_child(_title_ov_root)

	var ov_black := ColorRect.new()
	ov_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov_black.color = Color(0.0, 0.0, 0.0, 1.0)
	_title_ov_root.add_child(ov_black)

	_title_ov_bg_rect = TextureRect.new()
	_title_ov_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title_ov_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_ov_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_title_ov_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_title_ov_root.add_child(_title_ov_bg_rect)

	_title_ov_label = Label.new()
	_title_ov_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_ov_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_ov_label.add_theme_font_size_override("font_size", 18)
	_title_ov_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_title_ov_label.add_theme_constant_override("outline_size", 2)
	_title_ov_root.add_child(_title_ov_label)


func _unhandled_input(event: InputEvent) -> void:
	if not _title_ov_active:
		return
	var mb := event as InputEventMouseButton
	var clicked := (mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT)
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") or clicked:
		_title_ov_dismissed.emit()
		get_viewport().set_input_as_handled()


func wait_psx_frames(frames: int) -> void:
	if frames <= 0:
		return
	await get_tree().create_timer(float(frames) * frame_duration_sec).timeout


func fade_to_black(duration_sec: float = -1.0) -> void:
	var dur := default_fade_sec if duration_sec < 0.0 else maxf(0.01, duration_sec)
	_current_tint = Color(0.0, 0.0, 0.0, 1.0)
	await _tween_overlay_color(_tint_rect, _current_tint, dur)
	fade_completed.emit()


func restore_screen(duration_sec: float = -1.0) -> void:
	var dur := default_fade_sec if duration_sec < 0.0 else maxf(0.01, duration_sec)
	_current_tint = Color(0.0, 0.0, 0.0, 0.0)
	await _tween_overlay_color(_tint_rect, _current_tint, dur)
	fade_completed.emit()


func _resolve_psx_tint_color(r_byte: int, g_byte: int, b_byte: int) -> Color:
	if r_byte <= 1 and g_byte <= 1 and b_byte <= 1:
		return Color(0.0, 0.0, 0.0, 1.0)
	if r_byte == 128 and g_byte == 128 and b_byte == 128:
		return Color(0.0, 0.0, 0.0, 0.0)
	if r_byte == g_byte and g_byte == b_byte and r_byte < 128:
		var dark_a := clampf(1.0 - (float(r_byte) / 255.0) * 2.0, 0.0, 1.0)
		return Color(0.0, 0.0, 0.0, dark_a)
	return Color(
		clampf(float(r_byte) / 255.0, 0.0, 1.0),
		clampf(float(g_byte) / 255.0, 0.0, 1.0),
		clampf(float(b_byte) / 255.0, 0.0, 1.0),
		0.45
	)


func change_color(target_mask: int, r_byte: int, g_byte: int, b_byte: int, fade: bool) -> void:
	var dur := color_fade_sec if fade else 0.0
	var mod_col := Color(
		clampf(float(r_byte) / 128.0, 0.0, 2.0),
		clampf(float(g_byte) / 128.0, 0.0, 2.0),
		clampf(float(b_byte) / 128.0, 0.0, 2.0),
		1.0
	)
	var applied_to_node := false
	var cur_map := MapDirector.get_current_map_node()
	if cur_map != null:
		if (target_mask & 0x01) != 0:
			for lname in ["SubGroundLayer0", "GroundLayer1", "ObjectLayer2", "YSortLayer2", "OverheadLayer2"]:
				var lyr := cur_map.get_node_or_null(lname) as CanvasItem
				if lyr != null:
					applied_to_node = true
					_apply_canvas_modulate(lyr, mod_col, dur)
		if (target_mask & 0x02) != 0:
			var ev_root := cur_map.get_node_or_null("Events") as CanvasItem
			if ev_root != null:
				applied_to_node = true
				_apply_canvas_modulate(ev_root, mod_col, dur)
	if (target_mask & 0x04) != 0:
		if PartyCaterpillar.leader_node != null:
			applied_to_node = true
			_apply_canvas_modulate(PartyCaterpillar.leader_node, mod_col, dur)
		if PartyCaterpillar.followers_container != null:
			applied_to_node = true
			_apply_canvas_modulate(PartyCaterpillar.followers_container, mod_col, dur)
	if (target_mask & 0x01) != 0 and not applied_to_node:
		_current_tint = _resolve_psx_tint_color(r_byte, g_byte, b_byte)
		if dur > 0.0:
			await _tween_overlay_color(_tint_rect, _current_tint, dur)
		else:
			_tint_rect.color = _current_tint
	elif dur > 0.0 and is_inside_tree():
		await get_tree().create_timer(dur).timeout
	fade_completed.emit()


func default_color(fade: bool) -> void:
	await change_color(0x07, 128, 128, 128, fade)
	_current_tint = Color(0.0, 0.0, 0.0, 0.0)
	_tint_rect.color = _current_tint


func _apply_canvas_modulate(node: CanvasItem, target_col: Color, dur: float) -> void:
	if dur <= 0.01 or not is_inside_tree():
		node.modulate = target_col
		return
	var tw := create_tween()
	tw.tween_property(node, "modulate", target_col, dur)


func set_screen_tint(_mode: int, r_byte: int, g_byte: int, b_byte: int) -> void:
	await change_color(_mode if _mode > 0 else 0x07, r_byte, g_byte, b_byte, false)


func fade_screen_tint(_speed: int, r_byte: int, g_byte: int, b_byte: int) -> void:
	await change_color(0x07, r_byte, g_byte, b_byte, true)


func shift_camera(dir_val: int, spaces: int) -> void:
	var vp := get_viewport()
	var cam := vp.get_camera_2d() if vp != null else null
	if cam == null:
		return
	var dir_vec := PS1_CAM_DIRS[dir_val & 3]
	var target_offset := dir_vec * float(spaces * PartyCaterpillar.tile_size)
	if is_inside_tree():
		var tw := create_tween()
		tw.tween_property(cam, "offset", target_offset, camera_shift_sec)
		await tw.finished
	else:
		cam.offset = target_offset


func reset_camera_shift() -> void:
	var vp := get_viewport()
	var cam := vp.get_camera_2d() if vp != null else null
	if cam == null:
		return
	if is_inside_tree():
		var tw := create_tween()
		tw.tween_property(cam, "offset", Vector2.ZERO, camera_shift_sec)
		await tw.finished
	else:
		cam.offset = Vector2.ZERO


func flash_screen(flash_color: Color = Color.WHITE, duration_sec: float = 0.2) -> void:
	_flash_rect.color = Color(flash_color.r, flash_color.g, flash_color.b, 0.85)
	var tw := create_tween()
	tw.tween_property(_flash_rect, "color:a", 0.0, maxf(0.02, duration_sec))
	await tw.finished
	flash_completed.emit()


func swing_screen() -> void:
	var vp := get_viewport()
	var cam := vp.get_camera_2d() if vp != null else null
	if cam == null:
		await get_tree().create_timer(float(swing_screen_frames) / 60.0).timeout
		shake_completed.emit()
		return
	if _active_shake_tween != null and _active_shake_tween.is_valid():
		_active_shake_tween.kill()
	var origin := cam.offset
	var frame_dt := 1.0 / 60.0
	for _i in range(maxi(1, swing_screen_frames)):
		cam.offset = origin + Vector2(
			float(randi_range(swing_screen_min_px, swing_screen_max_px)),
			float(randi_range(swing_screen_min_px, swing_screen_max_px))
		)
		await get_tree().create_timer(frame_dt).timeout
	cam.offset = origin
	shake_completed.emit()


func shake_screen(intensity_px: float = 6.0, duration_sec: float = 0.55) -> void:
	var vp := get_viewport()
	var cam := vp.get_camera_2d() if vp != null else null
	if cam == null:
		await get_tree().create_timer(duration_sec).timeout
		shake_completed.emit()
		return
	if _active_shake_tween != null and _active_shake_tween.is_valid():
		_active_shake_tween.kill()
	var origin := cam.offset
	_active_shake_tween = create_tween()
	var steps := maxi(2, int(duration_sec / 0.04))
	for i in range(steps):
		var dx := intensity_px if (i % 2 == 0) else -intensity_px
		var dy := (intensity_px * 0.5) if (i % 3 == 0) else -(intensity_px * 0.5)
		_active_shake_tween.tween_property(cam, "offset", origin + Vector2(dx, dy), 0.04)
	_active_shake_tween.tween_property(cam, "offset", origin, 0.02)
	await _active_shake_tween.finished
	shake_completed.emit()


func shake_target(target_node: Node2D, intensity_px: float = 6.0, duration_sec: float = 0.35) -> void:
	if target_node == null:
		await get_tree().create_timer(duration_sec).timeout
		shake_completed.emit()
		return
	if _active_shake_tween != null and _active_shake_tween.is_valid():
		_active_shake_tween.kill()
	var origin := target_node.position
	_active_shake_tween = create_tween()
	var steps := maxi(2, int(duration_sec / 0.04))
	for i in range(steps):
		var offset := Vector2(intensity_px if (i % 2 == 0) else -intensity_px, 0.0)
		_active_shake_tween.tween_property(target_node, "position", origin + offset, 0.04)
	_active_shake_tween.tween_property(target_node, "position", origin, 0.02)
	await _active_shake_tween.finished
	shake_completed.emit()


func _clear_fx_container() -> void:
	if _fx_container == null:
		return
	for ch in _fx_container.get_children():
		ch.queue_free()


func _make_fx_sprite(fx_idx: int, frame_idx: int = 0, frames_h: int = 1) -> TextureRect:
	var tex := GameRegistry.load_texture("res://assets/effects/event_fx_%02d.png" % clampi(fx_idx, 0, 17))
	if tex == null:
		return null
	var rect := TextureRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if frames_h > 1:
		var fw := float(tex.get_width()) / float(frames_h)
		var fh := float(tex.get_height())
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(fw * float(frame_idx % frames_h), 0.0, fw, fh)
		rect.texture = at
		rect.size = Vector2(fw, fh)
	else:
		rect.texture = tex
		rect.size = Vector2(float(tex.get_width()), float(tex.get_height()))
	rect.pivot_offset = rect.size * 0.5
	return rect


func _resolve_fx_origin(target: int, vp: Vector2) -> Vector2:
	if target == 1:
		var ppos := PartyCaterpillar.get_leader_screen_pos()
		if ppos.x >= 0.0 and ppos.y >= 0.0:
			return ppos + Vector2(0.0, 12.0)
	elif target == 2:
		var epos := EventDirector.get_active_event_screen_pos()
		if epos.x >= 0.0 and epos.y >= 0.0:
			return epos + Vector2(0.0, 12.0)
	return vp * 0.5


func play_screen_effect(sub: int, sfx_id: int = 0, target: int = 0, _target2: int = 0) -> void:
	if sfx_id > 0:
		AudioDirector.play_sfx(sfx_id, 10)
	_clear_fx_container()
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	var vp := get_viewport().get_visible_rect().size
	var origin := _resolve_fx_origin(target, vp)

	match sub:
		0:  # Explosion (event_fx_01..03 24x24 frames)
			var frames: Array[int] = [1, 2, 3]
			for fi in frames:
				var sp := _make_fx_sprite(fi)
				if sp != null:
					sp.position = origin - sp.size * 0.5
					_fx_container.add_child(sp)
					await get_tree().create_timer(0.11).timeout
					_clear_fx_container()
		1:  # Multi Explosions
			for k in range(5):
				var off := Vector2(float((k * 37) % 64 - 32), float((k * 23) % 48 - 24))
				var sp := _make_fx_sprite(1 + (k % 3))
				if sp != null:
					sp.position = origin + off - sp.size * 0.5
					_fx_container.add_child(sp)
					var tw := create_tween()
					tw.tween_property(sp, "modulate:a", 0.0, 0.24)
				await get_tree().create_timer(0.10).timeout
			await get_tree().create_timer(0.16).timeout
		2:  # Big Explosion (event_fx_00 48x48 + flash)
			var sp2 := _make_fx_sprite(0)
			if sp2 != null:
				sp2.position = origin - sp2.size * 0.5
				sp2.scale = Vector2(0.6, 0.6)
				_fx_container.add_child(sp2)
				var tw2 := create_tween().set_parallel(true)
				tw2.tween_property(sp2, "scale", Vector2(1.3, 1.3), 0.35)
				tw2.tween_property(sp2, "modulate:a", 0.0, 0.45)
			await flash_screen(Color(1.0, 0.92, 0.72, 1.0), 0.22)
			await get_tree().create_timer(0.25).timeout
		3:  # Light (event_fx_07 glow)
			var sp3 := _make_fx_sprite(7)
			if sp3 != null:
				sp3.position = origin - sp3.size * 0.5
				sp3.modulate.a = 0.0
				_fx_container.add_child(sp3)
				var tw3 := create_tween()
				tw3.tween_property(sp3, "modulate:a", 1.0, 0.16)
				tw3.tween_property(sp3, "scale", Vector2(1.6, 1.6), 0.24)
				tw3.tween_property(sp3, "modulate:a", 0.0, 0.22)
				await tw3.finished
		4:  # Light Ball (6 orbiting orbs)
			var orbs: Array[TextureRect] = []
			for i in range(6):
				var orb := _make_fx_sprite(7)
				if orb != null:
					_fx_container.add_child(orb)
					orbs.append(orb)
			for step in range(18):
				var ang_base := float(step) * 0.36
				var rad := 26.0 * (1.0 - float(step) / 22.0)
				for i in range(orbs.size()):
					var a := ang_base + float(i) * (TAU / float(orbs.size()))
					orbs[i].position = origin + Vector2(cos(a), sin(a)) * rad - orbs[i].size * 0.5
					orbs[i].modulate.a = 1.0 - float(step) / 22.0
				await get_tree().create_timer(0.03).timeout
		5:  # Spotlight (event_fx_08 descending vertical highlight)
			var sp5 := _make_fx_sprite(8)
			if sp5 != null:
				sp5.position = Vector2(origin.x - sp5.size.x * 0.5, origin.y - 40.0)
				sp5.modulate.a = 0.0
				_fx_container.add_child(sp5)
				var tw5 := create_tween()
				tw5.tween_property(sp5, "modulate:a", 0.9, 0.15)
				tw5.tween_property(sp5, "position:y", origin.y - sp5.size.y * 0.5, 0.35)
				tw5.tween_property(sp5, "modulate:a", 0.0, 0.25)
				await tw5.finished
		6:  # Skeleton (event_fx_16 144x48 -> 3 frames of 48x48)
			for frame_i in range(3):
				_clear_fx_container()
				var sp6 := _make_fx_sprite(16, frame_i, 3)
				if sp6 != null:
					sp6.position = origin - sp6.size * 0.5
					_fx_container.add_child(sp6)
				await get_tree().create_timer(0.16).timeout
		7:  # Bird (event_fx_04..06 48x32 flapping across)
			var bx := vp.x + 24.0
			for step in range(16):
				_clear_fx_container()
				var sp7 := _make_fx_sprite(4 + (step % 3))
				if sp7 != null:
					var px := lerpf(bx, -48.0, float(step) / 15.0)
					var py := origin.y - 24.0 + sin(float(step) * 0.6) * 8.0
					sp7.position = Vector2(px, py)
					_fx_container.add_child(sp7)
				await get_tree().create_timer(0.045).timeout
		8:  # Warp (event_fx_08 rising spiral rings)
			for ring in range(4):
				var sp8 := _make_fx_sprite(8)
				if sp8 != null:
					sp8.position = Vector2(origin.x - sp8.size.x * 0.5, origin.y + 8.0)
					sp8.modulate.a = 0.9
					_fx_container.add_child(sp8)
					var tw8 := create_tween().set_parallel(true)
					tw8.tween_property(sp8, "position:y", origin.y - 44.0, 0.36)
					tw8.tween_property(sp8, "modulate:a", 0.0, 0.36)
				await get_tree().create_timer(0.11).timeout
			await flash_screen(Color(0.85, 0.95, 1.0, 1.0), 0.16)
		9:  # Lightning (event_fx_09..14 stacked vertical frames + flash)
			for pass_i in range(2):
				_clear_fx_container()
				for row_i in range(3):
					var f_idx := 9 + ((pass_i * 3 + row_i) % 6)
					var sp9 := _make_fx_sprite(f_idx)
					if sp9 != null:
						sp9.position = Vector2(origin.x - 12.0, origin.y - 60.0 + float(row_i) * 24.0)
						_fx_container.add_child(sp9)
				await flash_screen(Color(0.95, 0.98, 1.0, 1.0), 0.10)
				await get_tree().create_timer(0.09).timeout
		10:  # Gas (event_fx_15 72x24 -> 3 frames of 24x24, drifted puffs)
			var offsets: Array[Vector2] = [
				Vector2(-24.0, -12.0), Vector2(0.0, -20.0), Vector2(22.0, -8.0),
				Vector2(-16.0, 10.0), Vector2(14.0, 12.0),
			]
			for idx in range(offsets.size()):
				var puff := _make_fx_sprite(15, idx % 3, 3)
				if puff != null:
					puff.position = origin + offsets[idx] - puff.size * 0.5
					puff.modulate = Color(1.0, 1.0, 1.0, 0.85)
					_fx_container.add_child(puff)
					var tw10 := create_tween().set_parallel(true)
					tw10.tween_property(puff, "position:y", puff.position.y - 14.0, 0.55)
					tw10.tween_property(puff, "modulate:a", 0.0, 0.55)
				await get_tree().create_timer(0.06).timeout
			await get_tree().create_timer(0.45).timeout
		11:  # Dragon (event_fx_17 72x72 swooping across)
			var sp11 := _make_fx_sprite(17)
			if sp11 != null:
				sp11.position = Vector2(vp.x + 12.0, maxf(8.0, origin.y - 48.0))
				_fx_container.add_child(sp11)
				var tw11 := create_tween()
				tw11.tween_property(sp11, "position:x", -84.0, 0.75)
				await tw11.finished
		_:
			await get_tree().create_timer(0.25).timeout

	_clear_fx_container()


func get_psx_title_color(color_idx: int) -> Color:
	match color_idx & 3:
		0:
			return Color(0.32, 0.94, 0.42, 1.0)
		1:
			return Color(0.97, 0.82, 0.28, 1.0)
		2:
			return Color(0.90, 0.93, 0.98, 1.0)
		_:
			return Color(0.38, 0.68, 1.00, 1.0)


func get_psx_title_y(place_idx: int, vp_height: float = 240.0) -> float:
	match place_idx & 3:
		1:
			return vp_height * (52.0 / 240.0)
		2:
			return vp_height * (164.0 / 240.0)
		_:
			return vp_height * (108.0 / 240.0)


func load_psx_title_bg(bg_id: int) -> Texture2D:
	if bg_id <= 0:
		return null
	if bg_id >= 10:
		var custom := GameRegistry.load_texture("res://assets/backgrounds/background_00_custom_title.png")
		if custom != null:
			return custom
	return GameRegistry.load_texture("res://assets/backgrounds/background_%02d.png" % clampi(bg_id, 1, 10))


func animate_psx_title_label(lbl: Label, effect_id: int, target_y: float, vp_size: Vector2) -> Tween:
	if lbl == null:
		return null
	var target_x := lbl.position.x
	lbl.scale = Vector2.ONE
	lbl.modulate = Color(1.0, 1.0, 1.0, 1.0)
	lbl.pivot_offset = lbl.size * 0.5
	lbl.position = Vector2(target_x, target_y)
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return null
	var eff := effect_id & 0x07
	if eff == 0:
		return null
	var tw := create_tween()
	match eff:
		1:  # Fade In
			lbl.modulate.a = 0.0
			tw.tween_property(lbl, "modulate:a", 1.0, default_fade_sec)
		2:  # Fade From Top
			lbl.modulate.a = 0.0
			lbl.position.y = -32.0
			tw.set_parallel(true)
			tw.tween_property(lbl, "modulate:a", 1.0, default_fade_sec)
			tw.tween_property(lbl, "position:y", target_y, default_fade_sec)
		3:  # Top
			lbl.position.y = -32.0
			tw.tween_property(lbl, "position:y", target_y, default_fade_sec)
		4:  # Right
			lbl.position.x = target_x + vp_size.x
			tw.tween_property(lbl, "position:x", target_x, default_fade_sec)
		5:  # Left & Right
			lbl.position.x = target_x - vp_size.x * 0.55
			tw.tween_property(lbl, "position:x", target_x + 12.0, default_fade_sec * 0.65)
			tw.tween_property(lbl, "position:x", target_x, default_fade_sec * 0.35)
		6:  # Background (zoom in)
			lbl.scale = Vector2(0.15, 0.15)
			lbl.modulate.a = 0.0
			tw.set_parallel(true)
			tw.tween_property(lbl, "scale", Vector2.ONE, default_fade_sec)
			tw.tween_property(lbl, "modulate:a", 1.0, default_fade_sec)
		7:  # Foreground (zoom out / slam)
			lbl.scale = Vector2(2.4, 2.4)
			lbl.modulate.a = 0.2
			tw.set_parallel(true)
			tw.tween_property(lbl, "scale", Vector2.ONE, default_fade_sec)
			tw.tween_property(lbl, "modulate:a", 1.0, default_fade_sec)
	return tw


func play_title_sequence() -> void:
	var te := GameRegistry.title_edit
	var bg_id := int(te.get("bg_id", 1))
	var bgm_id := int(te.get("bgm_id", 0))
	var text_enabled := bool(te.get("text_enabled", true))
	var title_txt := String(te.get("title_text", GameRegistry.game_title))
	var color_idx := int(te.get("color", 0))
	var place_idx := int(te.get("place", 0))
	var effect_idx := int(te.get("effect", 0))

	AudioDirector.save_bgm()
	if bgm_id > 0:
		AudioDirector.play_bgm(bgm_id)

	var vp := get_viewport().get_visible_rect().size
	_title_ov_bg_rect.texture = load_psx_title_bg(bg_id)
	_title_ov_label.visible = text_enabled and not title_txt.is_empty()
	_title_ov_label.text = title_txt
	_title_ov_label.size = Vector2(vp.x, 28.0)
	_title_ov_label.position = Vector2(0.0, get_psx_title_y(place_idx, vp.y) - 12.0)
	_title_ov_label.add_theme_color_override("font_color", get_psx_title_color(color_idx))

	_title_ov_root.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_title_ov_layer.visible = true

	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		_title_ov_layer.visible = false
		AudioDirector.recall_bgm()
		title_sequence_completed.emit()
		return

	var in_tw := create_tween()
	in_tw.tween_property(_title_ov_root, "modulate:a", 1.0, default_fade_sec)
	await in_tw.finished

	if _title_ov_label.visible:
		var anim_tw := animate_psx_title_label(_title_ov_label, effect_idx, _title_ov_label.position.y, vp)
		if anim_tw != null and anim_tw.is_valid():
			await anim_tw.finished

	_title_ov_active = true
	await _title_ov_dismissed
	_title_ov_active = false

	var out_tw := create_tween()
	out_tw.tween_property(_title_ov_root, "modulate:a", 0.0, default_fade_sec)
	await out_tw.finished
	_title_ov_layer.visible = false
	AudioDirector.recall_bgm()
	title_sequence_completed.emit()


func show_message_banner(text: String) -> void:
	var vp_size := get_viewport().get_visible_rect().size
	var h := vp_size.y * banner_height_ratio
	_banner_panel.position = Vector2(0.0, (vp_size.y - h) * 0.5)
	_banner_panel.size = Vector2(vp_size.x, h)
	_banner_label.text = text
	_banner_panel.modulate.a = 1.0
	_banner_panel.visible = true


func hide_message_banner() -> void:
	if not _banner_panel.visible:
		return
	var tw := create_tween()
	tw.tween_property(_banner_panel, "modulate:a", 0.0, banner_close_sec)
	await tw.finished
	_banner_panel.visible = false
	banner_closed.emit()


func _tween_overlay_color(rect: ColorRect, target: Color, dur: float) -> void:
	if use_ps1_stepped_fade and ps1_fade_steps > 1:
		var start := rect.color
		var step_dt := dur / float(ps1_fade_steps)
		for idx in range(1, ps1_fade_steps + 1):
			rect.color = start.lerp(target, float(idx) / float(ps1_fade_steps))
			await get_tree().create_timer(step_dt).timeout
		return
	var tw := create_tween()
	tw.tween_property(rect, "color", target, dur)
	await tw.finished
