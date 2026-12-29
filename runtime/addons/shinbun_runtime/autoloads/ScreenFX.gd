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
const BANNER_PAD_X := 12.0
const BANNER_PAD_Y := 6.0

@export_group("PS1 Timing & Curves")
@export var frame_duration_sec: float = 0.1
@export var default_fade_sec: float = 1.0
@export var teleport_fade_sec: float = 40.0 / 60.0
@export var color_fade_sec: float = 80.0 / 60.0
@export var swing_screen_frames: int = 16
@export var swing_screen_min_px: int = -3
@export var swing_screen_max_px: int = 4
@export var camera_shift_sec_per_tile: float = 0.200
@export var camera_shift_sec: float = 0.200
@export var banner_height_ratio: float = 0.33
@export var banner_close_sec: float = 0.24
@export var banner_edge_fade_px: float = 14.0
@export var banner_bg_alpha: float = 0.88
@export var banner_font_size: int = 11
@export var banner_text_align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
@export var banner_center_headings: bool = true
@export var banner_max_lines_per_page: int = 3
@export var banner_open_sec: float = 0.20
@export var banner_text_fade_in_sec: float = 0.25
@export var banner_text_fade_out_sec: float = 0.18
@export var use_ps1_stepped_fade: bool = true
@export var ps1_fade_steps: int = 8
@export var use_psx_title_bitmap_font: bool = true

var _transition_rect: TextureRect
var _tint_rect: ColorRect
var _flash_rect: ColorRect
var _fx_container: Control
var _banner_panel: Control
var _banner_bg: TextureRect
var _banner_label: Label
var _banner_vbox: VBoxContainer
var _banner_hint: Label
var _banner_cached_pages: Array[Dictionary] = []
var _banner_gradient_tex: GradientTexture2D = null
var _banner_grad_key: String = ""
var _banner_tween: Tween = null
var _banner_fading_in: bool = false
var _banner_closing: bool = false
var _banner_show_hint: bool = false
var _title_ov_layer: CanvasLayer
var _title_ov_root: Control
var _title_ov_bg_rect: TextureRect
var _title_ov_label: Label
var _title_ov_active: bool = false
var _pre_fade_intro_active: bool = false
var _pre_fade_reveal_sec: float = 0.0
var _pre_fade_color: Color = Color(0.0, 0.0, 0.0, 1.0)
var _title_converge_twin: Label = null
var _title_scanline_shader: Shader = null
var _melt_shader: Shader = null
var _shimmer_shader: Shader = null
var _title_font_var: FontVariation = null
var _psx_title_bitmap_fonts: Dictionary = {}
var _current_tint: Color = Color(0.0, 0.0, 0.0, 0.0)
var _map_rgb: Vector3i = Vector3i(128, 128, 128)
var _char_rgb: Vector3i = Vector3i(128, 128, 128)
var _party_rgb: Vector3i = Vector3i(128, 128, 128)
var _color_tweens: Dictionary = {}
var _active_shake_tween: Tween
var _camera_shift_offset: Vector2 = Vector2.ZERO
var _active_camera_shift_tween: Tween = null


class _ScreenEffectPlayer extends Control:
	signal finished()

	const CYCLE_FRAME_COUNTS: Dictionary = {4: 9, 5: 9, 6: 15, 7: 12, 8: 14}
	const GAS_CENTERS: Array[Vector2] = [
		Vector2(200.0, 28.0),
		Vector2(170.0, 110.0),
		Vector2(150.0, 168.0),
		Vector2(50.0, 140.0),
		Vector2(0.0, 68.0),
		Vector2(-80.0, 190.0),
		Vector2(-120.0, 128.0),
		Vector2(-100.0, 40.0),
	]

	var sub: int = 0
	var sfx_id: int = 0
	var origin: Vector2 = Vector2.ZERO
	var dst: Vector2 = Vector2.ZERO
	var vp_size: Vector2 = Vector2(312.0, 224.0)
	var tex_info: Dictionary = {}
	var frame: int = 0
	var accum: float = 0.0
	var done: bool = false
	var _instances: Array[Dictionary] = []
	var _impact_frame: int = -1
	var _total_frames: int = 1
	var _glow_child: Control = null

	func setup(p_sub: int, p_sfx_id: int, p_origin: Vector2, p_dst: Vector2, p_vp: Vector2, p_tex_info: Dictionary) -> void:
		sub = p_sub
		sfx_id = p_sfx_id
		origin = p_origin
		dst = p_dst
		vp_size = p_vp
		tex_info = p_tex_info
		frame = 0
		accum = 0.0
		done = false
		_instances.clear()
		_impact_frame = -1
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		if sub == 9:
			var add_mat := CanvasItemMaterial.new()
			add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			material = add_mat
		elif sub == 5:
			_glow_child = Control.new()
			_glow_child.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var glow_mat := CanvasItemMaterial.new()
			glow_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			_glow_child.material = glow_mat
			_glow_child.draw.connect(_draw_spotlight_glow)
			add_child(_glow_child)
			_glow_child.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

		match sub:
			0:
				_instances.append({"pos": origin, "delay": 0})
			1:
				_instances.append({"pos": origin, "delay": 0})
				for k in range(1, 8):
					var dx := randf_range(0.0, 78.0)
					var dy := randf_range(0.0, 56.0)
					var off := Vector2.ZERO
					match k % 4:
						0: off = Vector2(-dx, dy)
						1: off = Vector2(dx, -dy)
						2: off = Vector2(-dx, -dy)
						_: off = Vector2(dx, dy)
					var p := Vector2(
						clampf(origin.x + off.x, 8.0, maxf(8.0, vp_size.x - 8.0)),
						clampf(origin.y + off.y, 8.0, maxf(8.0, vp_size.y - 8.0))
					)
					_instances.append({"pos": p, "delay": k * 9})
			4:
				var dist := maxf(absf(dst.x - origin.x), absf(dst.y - origin.y))
				_total_frames = maxi(1, int((dist + 3.0) / 4.0))
			7:
				var sx := vp_size.x / 320.0
				var sy := vp_size.y / 240.0
				for i in range(8):
					var start_pos: Vector2
					if (i % 2) == 0:
						start_pos = Vector2(vp_size.x + 16.0, vp_size.y - 8.0 - randf_range(0.0, 112.0) * sy)
					else:
						start_pos = Vector2(vp_size.x - randf_range(0.0, 156.0) * sx, vp_size.y + 16.0)
					var spd := 2.0 if i < 4 else 4.0
					_instances.append({
						"pos": start_pos,
						"vel": Vector2(-spd * sx, -spd * sy),
						"delay": i * 12,
						"active": true,
					})

		_step_frame()
		queue_redraw()
		if _glow_child != null:
			_glow_child.queue_redraw()

	func _process(delta: float) -> void:
		if done:
			return
		accum += minf(delta, 0.1) * 60.0
		var stepped := false
		while accum >= 1.0 and not done:
			accum -= 1.0
			frame += 1
			_step_frame()
			stepped = true
		if stepped:
			queue_redraw()
			if _glow_child != null:
				_glow_child.queue_redraw()

	func _step_frame() -> void:
		match sub:
			0, 1:
				var all_done := true
				for inst in _instances:
					var age := frame - int(inst["delay"])
					if age == 0 and sfx_id > 0:
						AudioDirector.play_sfx(sfx_id, 10)
					if age < 36:
						all_done = false
				if all_done:
					_finish()
			2:
				if frame == 0 and sfx_id > 0:
					AudioDirector.play_sfx(sfx_id, 10)
				if frame >= 54:
					_finish()
			3:
				if frame == 0 and sfx_id > 0:
					AudioDirector.play_sfx(sfx_id, 10)
				if frame >= 60:
					_finish()
			4:
				if frame == 0 and sfx_id > 0:
					AudioDirector.play_sfx(sfx_id, 10)
				if frame >= _total_frames:
					_finish()
			5:
				if frame == 0 and sfx_id > 0:
					AudioDirector.play_sfx(sfx_id, 10)
				if frame >= 120:
					_finish()
			6:
				if frame == 0 and sfx_id > 0:
					AudioDirector.play_sfx(sfx_id, 10)
				if frame >= 60:
					_finish()
			7:
				var any_alive := false
				for b in _instances:
					var age := frame - int(b["delay"])
					if age == 0 and sfx_id > 0:
						AudioDirector.play_sfx(sfx_id, 10)
					if age < 0:
						any_alive = true
						continue
					if not bool(b["active"]):
						continue
					if age > 0:
						b["pos"] = (b["pos"] as Vector2) + (b["vel"] as Vector2)
					var bp := b["pos"] as Vector2
					if bp.x < -24.0 or bp.y < -24.0:
						b["active"] = false
					else:
						any_alive = true
				if not any_alive:
					_finish()
			8:
				if frame == 0 and sfx_id > 0:
					AudioDirector.play_sfx(sfx_id, 10)
				if frame >= 240:
					_finish()
			9:
				var ty := origin.y
				var y_start := fposmod(ty, 24.0)
				if _impact_frame < 0:
					var cur_y := y_start + float(int(frame / 4) * 24)
					if cur_y >= ty:
						_impact_frame = frame
						if sfx_id > 0:
							AudioDirector.play_sfx(sfx_id, 10)
				elif (frame - _impact_frame) >= 12:
					_finish()
			10:
				if frame == 0 and sfx_id > 0:
					AudioDirector.play_sfx(sfx_id, 10)
				if frame >= 180:
					_finish()
			11:
				if frame == 0 and sfx_id > 0:
					AudioDirector.play_sfx(sfx_id, 10)
				if frame >= 48:
					_finish()
			_:
				if frame >= 15:
					_finish()

	func _finish() -> void:
		if done:
			return
		done = true
		set_process(false)
		finished.emit()

	func _draw_fx_frame(fx_idx: int, dest_rect: Rect2, cycle_frame: int, alpha: float, src_sub_rect: Rect2 = Rect2()) -> void:
		if alpha <= 0.001 or dest_rect.size.x <= 0.01 or dest_rect.size.y <= 0.01:
			return
		var info: Dictionary = tex_info.get(fx_idx, {})
		var tex: Texture2D = info.get("tex", null)
		if tex == null:
			return
		var frames := maxi(1, int(info.get("frames", 1)))
		var fw := float(info.get("fw", tex.get_width()))
		var fh := float(info.get("fh", tex.get_height()))
		var f_idx := (cycle_frame % frames) if frames > 1 else 0
		var src_rect: Rect2
		if src_sub_rect.size.x > 0.0 and src_sub_rect.size.y > 0.0:
			src_rect = Rect2(float(f_idx) * fw + src_sub_rect.position.x, src_sub_rect.position.y, src_sub_rect.size.x, src_sub_rect.size.y)
		else:
			src_rect = Rect2(float(f_idx) * fw, 0.0, fw, fh)
		draw_texture_rect_region(tex, dest_rect, src_rect, Color(1.0, 1.0, 1.0, clampf(alpha, 0.0, 1.0)))

	func _draw_clipped_polygons(base_poly: PackedVector2Array, cut_poly: PackedVector2Array, col: Color) -> void:
		var clipped := Geometry2D.clip_polygons(base_poly, cut_poly)
		for poly in clipped:
			if poly.size() < 3:
				continue
			if Geometry2D.is_polygon_clockwise(poly):
				continue
			draw_colored_polygon(poly, col)

	func _draw_spotlight_glow() -> void:
		if sub != 5 or _glow_child == null or done:
			return
		var cx := origin.x
		var cy := origin.y
		var apex_y := ScreenFX.compute_spotlight_apex_y(cy)
		var glow_col := Color(1.0, 1.0, 1.0, 0.14)
		if cy > 0.0:
			var t_top := clampf(-apex_y / maxf(0.001, cy - apex_y), 0.0, 1.0)
			var top_half_w := 60.0 * t_top
			var cone_pts := PackedVector2Array([
				Vector2(cx - top_half_w, 0.0),
				Vector2(cx + top_half_w, 0.0),
				Vector2(cx + 60.0, cy),
				Vector2(cx - 60.0, cy),
			])
			_glow_child.draw_colored_polygon(cone_pts, glow_col)
		var ell_pts := PackedVector2Array()
		for i in range(24):
			var a := float(i) * (TAU / 24.0)
			ell_pts.append(Vector2(cx + cos(a) * 60.0, cy + sin(a) * 15.0))
		_glow_child.draw_colored_polygon(ell_pts, glow_col)

	func _draw() -> void:
		if done:
			return
		match sub:
			0, 1:
				var cyc := int(frame / 2)
				for inst in _instances:
					var age := frame - int(inst["delay"])
					if age < 0 or age >= 36:
						continue
					var ipos := inst["pos"] as Vector2
					if age < 18:
						var a4 := float(age) / 6.0 if age < 6 else (1.0 if age < 12 else float(18 - age) / 6.0)
						_draw_fx_frame(4, Rect2(ipos.x - 24.0, ipos.y - 16.0, 48.0, 32.0), cyc, a4)
					if age >= 12 and age < 36:
						var a5 := float(age - 12) / 6.0 if age < 18 else (1.0 if age < 24 else float(36 - age) / 12.0)
						_draw_fx_frame(5, Rect2(ipos.x - 24.0, ipos.y - 16.0, 48.0, 32.0), cyc, a5)
			2:
				if frame >= 54:
					return
				var sc := (float(frame) * 14.0 / 42.0) if frame < 42 else 14.0
				var alpha := 0.75 if frame < 42 else (float(54 - frame) / 12.0) * 0.75
				if sc > 0.001:
					var w := 48.0 * sc
					var h := 32.0 * sc
					_draw_fx_frame(6, Rect2(origin.x - w * 0.5, origin.y - h * 0.5, w, h), int(frame / 2), alpha)
			3:
				if frame >= 60:
					return
				var frac := float(frame) / 6.0 if frame < 6 else (float(60 - frame) / 6.0 if frame >= 54 else 1.0)
				var w := 48.0 * clampf(frac, 0.0, 1.0)
				if w <= 0.05:
					return
				var cy := origin.y
				var x0 := origin.x - w * 0.5
				var cyc := int(frame / 2)
				_draw_fx_frame(8, Rect2(x0, cy - 12.0, w, 12.0), cyc, 0.75, Rect2(0.0, 12.0, 48.0, 12.0))
				var top_y := cy - 24.0
				while top_y > -12.0:
					_draw_fx_frame(8, Rect2(x0, top_y, w, 12.0), cyc, 0.75, Rect2(0.0, 0.0, 48.0, 12.0))
					top_y -= 12.0
			4:
				var t := clampf(float(frame) / float(maxi(1, _total_frames)), 0.0, 1.0)
				var p := origin.lerp(dst, t)
				_draw_fx_frame(7, Rect2(p.x - 12.0, p.y - 12.0, 24.0, 24.0), int(frame / 2), 1.0)
			5:
				var cx := origin.x
				var cy := origin.y
				var apex_y := ScreenFX.compute_spotlight_apex_y(cy)
				var shade := Color(0.0, 0.0, 0.0, 0.50)
				if cy > 0.0:
					var top_band := PackedVector2Array([
						Vector2(0.0, 0.0),
						Vector2(vp_size.x, 0.0),
						Vector2(vp_size.x, cy),
						Vector2(0.0, cy),
					])
					var cone := PackedVector2Array([
						Vector2(cx, apex_y),
						Vector2(cx + 60.0, cy),
						Vector2(cx - 60.0, cy),
					])
					_draw_clipped_polygons(top_band, cone, shade)
				var bot_top := maxf(0.0, cy)
				if vp_size.y > bot_top:
					var bot_band := PackedVector2Array([
						Vector2(0.0, bot_top),
						Vector2(vp_size.x, bot_top),
						Vector2(vp_size.x, vp_size.y),
						Vector2(0.0, vp_size.y),
					])
					var lower_ell := PackedVector2Array()
					for i in range(13):
						var a := float(i) * (TAU / 24.0)
						lower_ell.append(Vector2(cx + cos(a) * 60.0, cy + sin(a) * 15.0))
					_draw_clipped_polygons(bot_band, lower_ell, shade)
			6:
				if frame >= 60:
					return
				var alpha := (float(frame) / 18.0) * 0.75 if frame < 18 else (0.75 if frame < 42 else (float(60 - frame) / 18.0) * 0.75)
				_draw_fx_frame(0, Rect2(origin.x - 24.0, origin.y - 24.0, 48.0, 48.0), 0, alpha)
			7:
				for b in _instances:
					var age := frame - int(b["delay"])
					if age < 0 or not bool(b["active"]):
						continue
					var bp := b["pos"] as Vector2
					var fidx := 1 + ((age / 8) % 3)
					_draw_fx_frame(fidx, Rect2(bp.x - 12.0, bp.y - 12.0, 24.0, 24.0), 0, 1.0)
			8:
				for i in range(120):
					var r_end := 16 + int(((frame - i) * 312) / 120)
					if r_end < 16:
						continue
					r_end = mini(r_end, 468)
					var ang := deg_to_rad(float(((3 * i) % 120) * 3 + int(i / 10)))
					var dir := Vector2(cos(ang), sin(ang))
					var s0 := int((i * 128) / 120)
					var col := Color(float(s0 + 31) / 255.0, float(s0 + 127) / 255.0, float(s0 + 31) / 255.0, 1.0)
					draw_line(origin + dir * 16.0, origin + dir * float(r_end), col, 1.0)
			9:
				var ty := origin.y
				if _impact_frame < 0:
					var y_start := fposmod(ty, 24.0)
					var cur_y := minf(ty, y_start + float(int(frame / 4) * 24))
					var tip_idx := 9 if ((int(frame / 4) % 2) == 0) else 10
					_draw_fx_frame(tip_idx, Rect2(origin.x - 12.0, cur_y - 24.0, 24.0, 24.0), 0, 1.0)
					var sy := cur_y - 48.0
					var shaft_idx := 11 if ((frame % 2) == 0) else 12
					while sy >= -24.0:
						_draw_fx_frame(shaft_idx, Rect2(origin.x - 12.0, sy, 24.0, 24.0), 0, 1.0)
						sy -= 24.0
				else:
					var dt := frame - _impact_frame
					if dt < 12:
						var hit_idx := 13 if dt < 6 else 14
						_draw_fx_frame(hit_idx, Rect2(origin.x - 12.0, ty - 24.0, 24.0, 24.0), 0, 1.0)
			10:
				if frame >= 180:
					return
				var sx := vp_size.x / 312.0
				var sy := vp_size.y / 224.0
				var alpha := (float(frame) / 24.0) * 0.50 if frame < 24 else (0.50 if frame < 156 else (float(180 - frame) / 24.0) * 0.50)
				for idx in range(GAS_CENTERS.size()):
					var tex_idx := 16 if (idx % 2) == 0 else 15
					var w := 144.0 if tex_idx == 16 else 72.0
					var h := 48.0 if tex_idx == 16 else 24.0
					var cx := GAS_CENTERS[idx].x * sx + float(frame) * sx
					var cy := GAS_CENTERS[idx].y * sy
					_draw_fx_frame(tex_idx, Rect2(cx - w * 0.5, cy - h * 0.5, w, h), 0, alpha)
			11:
				if frame >= 48:
					return
				var sc := (float(frame) * 1.2 / 35.0) if frame < 35 else 1.2
				var alpha := 0.75 if frame < 35 else clampf(float((48 - frame) * 8) / 128.0, 0.0, 1.0)
				if sc > 0.001:
					var sz := 72.0 * sc
					_draw_fx_frame(17, Rect2(origin.x - sz * 0.5, origin.y - sz * 0.5, sz, sz), 0, alpha)


func _ready() -> void:
	layer = 50
	_transition_rect = TextureRect.new()
	_transition_rect.name = "ScreenTransitionRect"
	_transition_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_transition_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transition_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_transition_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_transition_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_transition_rect.visible = false
	add_child(_transition_rect)

	_tint_rect = ColorRect.new()
	_tint_rect.name = "ScreenTintRect"
	_tint_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tint_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tint_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_tint_rect.visible = false
	add_child(_tint_rect)

	_flash_rect = ColorRect.new()
	_flash_rect.name = "ScreenFlashRect"
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.color = Color(1.0, 1.0, 1.0, 0.0)
	_flash_rect.visible = false
	add_child(_flash_rect)

	_fx_container = Control.new()
	_fx_container.name = "ScreenEffectContainer"
	_fx_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx_container)

	_banner_panel = Control.new()
	_banner_panel.name = "Message2Banner"
	_banner_panel.visible = false
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_banner_panel)

	_banner_bg = TextureRect.new()
	_banner_bg.name = "Message2Background"
	_banner_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_banner_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_banner_bg.stretch_mode = TextureRect.STRETCH_SCALE
	_banner_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_banner_panel.add_child(_banner_bg)

	_banner_label = Label.new()
	_banner_label.name = "Message2Label"
	_banner_label.visible = false
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_banner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_label.add_theme_font_size_override("font_size", banner_font_size)
	_banner_label.add_theme_constant_override("line_spacing", 2)
	_banner_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_banner_label.add_theme_constant_override("outline_size", 2)
	_banner_panel.add_child(_banner_label)

	_banner_vbox = VBoxContainer.new()
	_banner_vbox.name = "Message2LinesBox"
	_banner_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_banner_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_vbox.add_theme_constant_override("separation", 2)
	_banner_panel.add_child(_banner_vbox)

	_banner_hint = Label.new()
	_banner_hint.name = "Message2ContinueHint"
	_banner_hint.text = "▼"
	_banner_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_banner_hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_banner_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_hint.add_theme_font_size_override("font_size", 8)
	_banner_hint.visible = false
	_banner_panel.add_child(_banner_hint)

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


func is_pre_fade_intro() -> bool:
	return _pre_fade_intro_active


func is_title_overlay_active() -> bool:
	return _title_ov_active


func is_white_transition(transition: int) -> bool:
	return transition == 1 or transition == 3 or transition == 5


func _sync_rect_visibility(rect: ColorRect) -> void:
	if rect != null:
		rect.visible = rect.color.a > 0.001


func set_screen_cover_immediate(cover_color: Color) -> void:
	_current_tint = cover_color
	if _tint_rect != null:
		_tint_rect.color = cover_color
		_sync_rect_visibility(_tint_rect)


func set_blackout_immediate(black: bool) -> void:
	set_screen_cover_immediate(Color(0.0, 0.0, 0.0, 1.0 if black else 0.0))


func begin_pre_fade_intro(reveal_sec: float, cover_color: Color = Color(0.0, 0.0, 0.0, 1.0)) -> void:
	_pre_fade_intro_active = true
	_pre_fade_reveal_sec = maxf(0.0, reveal_sec)
	_pre_fade_color = Color(cover_color.r, cover_color.g, cover_color.b, 1.0)
	set_screen_cover_immediate(_pre_fade_color)


func reset_pre_fade_intro() -> void:
	_pre_fade_intro_active = false
	_pre_fade_reveal_sec = 0.0
	_pre_fade_color = Color(0.0, 0.0, 0.0, 1.0)
	AudioDirector.clear_pending_map_bgm()


func finish_pre_fade_intro() -> void:
	if not _pre_fade_intro_active:
		return
	_pre_fade_intro_active = false
	var dur := _pre_fade_reveal_sec
	var cover_col := _pre_fade_color
	_pre_fade_reveal_sec = 0.0
	_pre_fade_color = Color(0.0, 0.0, 0.0, 1.0)
	AudioDirector.commit_pending_map_bgm()
	if dur > 0.0 and DisplayServer.get_name() != "headless" and is_inside_tree():
		await restore_from_color(cover_col, dur)
	else:
		set_blackout_immediate(false)


func wait_psx_frames(frames: int) -> void:
	if frames <= 0:
		return
	await get_tree().create_timer(float(frames) * frame_duration_sec).timeout


func fade_to_black(duration_sec: float = -1.0) -> void:
	var dur := default_fade_sec if duration_sec < 0.0 else maxf(0.01, duration_sec)
	if _tint_rect != null and _tint_rect.color.a <= 0.01:
		_tint_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_current_tint = Color(0.0, 0.0, 0.0, 1.0)
	await _tween_overlay_color(_tint_rect, _current_tint, dur)
	fade_completed.emit()


func restore_screen(duration_sec: float = -1.0) -> void:
	var dur := default_fade_sec if duration_sec < 0.0 else maxf(0.01, duration_sec)
	var base_r := _tint_rect.color.r if _tint_rect != null else 0.0
	var base_g := _tint_rect.color.g if _tint_rect != null else 0.0
	var base_b := _tint_rect.color.b if _tint_rect != null else 0.0
	var clear_target := Color(base_r, base_g, base_b, 0.0)
	_current_tint = Color(0.0, 0.0, 0.0, 0.0)
	await _tween_overlay_color(_tint_rect, clear_target, dur)
	if _tint_rect != null:
		_tint_rect.color = _current_tint
		_sync_rect_visibility(_tint_rect)
	fade_completed.emit()


func restore_from_color(cover_color: Color, duration_sec: float = -1.0) -> void:
	set_screen_cover_immediate(Color(cover_color.r, cover_color.g, cover_color.b, 1.0))
	await restore_screen(duration_sec)


func _build_psx_melt_wave_texture() -> ImageTexture:
	# Replicate RPG3.EXE 0x8002FBF0: piecewise quarter-sine wave table across 312 columns.
	var vals := PackedFloat32Array()
	vals.resize(312)
	var col := 0
	var phase := 0
	while col < 312:
		var period := randi_range(10, 19)
		var amp := randi_range(5, 44)
		var step := 1024.0 / float(period)
		for _s in range(period):
			if col >= 312:
				break
			var quad := (phase >> 10) & 3
			var ang := (float(phase & 1023) / 1024.0) * (PI * 0.5)
			var w := 0.0
			match quad:
				0:
					w = sin(ang) * float(amp)
				1:
					w = cos(ang) * float(amp)
				2:
					w = -sin(ang) * float(amp)
				_:
					w = -cos(ang) * float(amp)
			vals[col] = w
			phase = (phase + int(round(step))) & 4095
			col += 1
	var min_v := 0.0
	var max_v := 0.0
	for i in range(312):
		if vals[i] < min_v:
			min_v = vals[i]
		if vals[i] > max_v:
			max_v = vals[i]
	var span := maxf(1.0, max_v - min_v)
	var img := Image.create(312, 1, false, Image.FORMAT_R8)
	for x in range(312):
		var norm := clampf(((vals[x] - min_v) / span) * 0.35, 0.0, 0.35)
		img.set_pixel(x, 0, Color(norm, 0.0, 0.0, 1.0))
	return ImageTexture.create_from_image(img)


func _get_melt_shader() -> Shader:
	if _melt_shader == null:
		_melt_shader = Shader.new()
		_melt_shader.code = """shader_type canvas_item;
uniform float progress = 0.0;
uniform vec3 target_color = vec3(0.0);
uniform sampler2D wave_tex : filter_nearest;
void fragment() {
	float col_off = texture(wave_tex, vec2(UV.x, 0.5)).r;
	float cut = clamp(1.0 - progress * 1.35 + col_off, 0.0, 1.0);
	float sample_y = (UV.y <= cut) ? UV.y : (cut + (UV.y - cut) * 0.5);
	vec4 src = texture(TEXTURE, vec2(UV.x, clamp(sample_y, 0.0, 1.0)));
	COLOR = vec4(mix(src.rgb, target_color, progress), 1.0);
}
"""
	return _melt_shader


func _get_shimmer_shader() -> Shader:
	if _shimmer_shader == null:
		_shimmer_shader = Shader.new()
		_shimmer_shader.code = """shader_type canvas_item;
uniform float progress = 0.0;
uniform vec3 target_color = vec3(0.0);
void fragment() {
	float col_id = floor(UV.x * 312.0);
	float t_step = floor(TIME * 60.0);
	float h = fract(sin(col_id * 12.9898 + t_step * 78.233) * 43758.5453);
	float jitter = (h * 2.0 - 1.0) * (2.0 / 204.0) * (0.4 + 0.6 * (1.0 - progress));
	vec4 src = texture(TEXTURE, vec2(UV.x, clamp(UV.y + jitter, 0.0, 1.0)));
	COLOR = vec4(mix(src.rgb, target_color, progress), 1.0);
}
"""
	return _shimmer_shader


func play_teleport_out(transition: int, duration_sec: float = -1.0) -> void:
	var dur := teleport_fade_sec if duration_sec < 0.0 else maxf(0.01, duration_sec)
	var is_white := is_white_transition(transition)
	var target_col := Color(1.0, 1.0, 1.0, 1.0) if is_white else Color(0.0, 0.0, 0.0, 1.0)
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		set_screen_cover_immediate(target_col)
		fade_completed.emit()
		return
	var mode := transition
	if mode >= 2 and mode <= 5 and _transition_rect != null:
		await RenderingServer.frame_post_draw
		var vp_tex := get_viewport().get_texture()
		var img := vp_tex.get_image() if vp_tex != null else null
		if img != null and not img.is_empty():
			var snap := ImageTexture.create_from_image(img)
			var mat := ShaderMaterial.new()
			if mode == 2 or mode == 3:
				mat.shader = _get_melt_shader()
				mat.set_shader_parameter("wave_tex", _build_psx_melt_wave_texture())
			else:
				mat.shader = _get_shimmer_shader()
			mat.set_shader_parameter("target_color", Vector3(target_col.r, target_col.g, target_col.b))
			mat.set_shader_parameter("progress", 0.0)
			_transition_rect.texture = snap
			_transition_rect.material = mat
			_transition_rect.visible = true
			var tw := create_tween().set_trans(Tween.TRANS_LINEAR)
			tw.tween_method(func(val: float) -> void:
				mat.set_shader_parameter("progress", val), 0.0, 1.0, dur)
			await tw.finished
			set_screen_cover_immediate(target_col)
			_transition_rect.visible = false
			_transition_rect.material = null
			_transition_rect.texture = null
			fade_completed.emit()
			return
	if _tint_rect != null and _tint_rect.color.a <= 0.01:
		_tint_rect.color = Color(target_col.r, target_col.g, target_col.b, 0.0)
	_current_tint = target_col
	await _tween_overlay_color(_tint_rect, target_col, dur)
	fade_completed.emit()


func play_teleport_in(transition: int, duration_sec: float = -1.0) -> void:
	var cover_col := Color(1.0, 1.0, 1.0, 1.0) if is_white_transition(transition) else Color(0.0, 0.0, 0.0, 1.0)
	await restore_from_color(cover_col, duration_sec)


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


func psx_rgb_to_modulate(rgb: Vector3i) -> Color:
	return Color(
		clampf(float(rgb.x) / 128.0, 0.0, 2.0),
		clampf(float(rgb.y) / 128.0, 0.0, 2.0),
		clampf(float(rgb.z) / 128.0, 0.0, 2.0),
		1.0
	)


func get_map_color() -> Color:
	return psx_rgb_to_modulate(_map_rgb)


func get_char_color() -> Color:
	return psx_rgb_to_modulate(_char_rgb)


func get_party_color() -> Color:
	return psx_rgb_to_modulate(_party_rgb)


func get_persisted_color_state() -> Dictionary:
	return {
		"map": [_map_rgb.x, _map_rgb.y, _map_rgb.z],
		"char": [_char_rgb.x, _char_rgb.y, _char_rgb.z],
		"party": [_party_rgb.x, _party_rgb.y, _party_rgb.z],
	}


func _vec3i_from_color_entry(raw: Variant) -> Vector3i:
	if typeof(raw) == TYPE_ARRAY and (raw as Array).size() >= 3:
		var arr: Array = raw
		return Vector3i(
			clampi(int(arr[0]), 0, 255),
			clampi(int(arr[1]), 0, 255),
			clampi(int(arr[2]), 0, 255)
		)
	return Vector3i(128, 128, 128)


func restore_persisted_color_state(state: Dictionary) -> void:
	_kill_all_color_tweens()
	if state.is_empty():
		_map_rgb = Vector3i(128, 128, 128)
		_char_rgb = Vector3i(128, 128, 128)
		_party_rgb = Vector3i(128, 128, 128)
	else:
		_map_rgb = _vec3i_from_color_entry(state.get("map", [128, 128, 128]))
		_char_rgb = _vec3i_from_color_entry(state.get("char", [128, 128, 128]))
		_party_rgb = _vec3i_from_color_entry(state.get("party", [128, 128, 128]))
	apply_persisted_colors_to_current_map()


func reset_screen_colors_immediate() -> void:
	_kill_all_color_tweens()
	_map_rgb = Vector3i(128, 128, 128)
	_char_rgb = Vector3i(128, 128, 128)
	_party_rgb = Vector3i(128, 128, 128)
	apply_persisted_colors_to_current_map()


func _kill_color_group_tweens(group: String) -> void:
	if not _color_tweens.has(group):
		return
	var arr: Variant = _color_tweens[group]
	if typeof(arr) == TYPE_ARRAY:
		for raw_tw in (arr as Array):
			var tw := raw_tw as Tween
			if tw != null and tw.is_valid():
				tw.kill()
	_color_tweens.erase(group)


func _kill_all_color_tweens() -> void:
	for grp in _color_tweens.keys().duplicate():
		_kill_color_group_tweens(String(grp))


func apply_persisted_colors_to_current_map() -> void:
	var map_col := get_map_color()
	var char_col := get_char_color()
	var party_col := get_party_color()
	var cur_map := MapDirector.get_current_map_node()
	if cur_map != null:
		for lname in ["SubGroundLayer0", "WallpaperLayer/SubGroundLayer0", "GroundLayer1", "ObjectLayer2", "YSortLayer2", "OverheadLayer2"]:
			var lyr := cur_map.get_node_or_null(lname) as CanvasItem
			if lyr != null:
				lyr.modulate = map_col
	for mev in EventDirector.get_event_nodes_by_color_group("map"):
		mev.modulate = map_col
	for cev in EventDirector.get_event_nodes_by_color_group("char"):
		cev.modulate = char_col
	if PartyCaterpillar.leader_node != null:
		PartyCaterpillar.leader_node.modulate = party_col
	if PartyCaterpillar.followers_container != null:
		PartyCaterpillar.followers_container.modulate = party_col


func change_color(target_mask: int, r_byte: int, g_byte: int, b_byte: int, fade: bool) -> void:
	var rb := clampi(r_byte, 0, 255)
	var gb := clampi(g_byte, 0, 255)
	var bb := clampi(b_byte, 0, 255)
	var rgb := Vector3i(rb, gb, bb)
	var is_headless := (DisplayServer.get_name() == "headless")
	var dur := 0.0 if (_pre_fade_intro_active or not fade or is_headless or not is_inside_tree()) else color_fade_sec
	var mod_col := psx_rgb_to_modulate(rgb)
	var applied_to_node := false
	var cur_map := MapDirector.get_current_map_node()

	if (target_mask & 0x01) != 0:
		_map_rgb = rgb
		_kill_color_group_tweens("map")
		if cur_map != null:
			for lname in ["SubGroundLayer0", "WallpaperLayer/SubGroundLayer0", "GroundLayer1", "ObjectLayer2", "YSortLayer2", "OverheadLayer2"]:
				var lyr := cur_map.get_node_or_null(lname) as CanvasItem
				if lyr != null:
					applied_to_node = true
					_apply_canvas_modulate(lyr, mod_col, dur, "map")
		for mev in EventDirector.get_event_nodes_by_color_group("map"):
			applied_to_node = true
			_apply_canvas_modulate(mev, mod_col, dur, "map")

	if (target_mask & 0x02) != 0:
		_char_rgb = rgb
		_kill_color_group_tweens("char")
		for cev in EventDirector.get_event_nodes_by_color_group("char"):
			applied_to_node = true
			_apply_canvas_modulate(cev, mod_col, dur, "char")

	if (target_mask & 0x04) != 0:
		_party_rgb = rgb
		_kill_color_group_tweens("party")
		if PartyCaterpillar.leader_node != null:
			applied_to_node = true
			_apply_canvas_modulate(PartyCaterpillar.leader_node, mod_col, dur, "party")
		if PartyCaterpillar.followers_container != null:
			applied_to_node = true
			_apply_canvas_modulate(PartyCaterpillar.followers_container, mod_col, dur, "party")

	if (target_mask & 0x01) != 0 and not applied_to_node:
		_current_tint = _resolve_psx_tint_color(rb, gb, bb)
		if dur > 0.0:
			await _tween_overlay_color(_tint_rect, _current_tint, dur)
		else:
			_tint_rect.color = _current_tint
			_sync_rect_visibility(_tint_rect)
	elif dur > 0.0 and is_inside_tree():
		await get_tree().create_timer(dur).timeout
	fade_completed.emit()


func default_color(fade: bool) -> void:
	await change_color(0x07, 128, 128, 128, fade)
	if not _pre_fade_intro_active:
		_current_tint = Color(0.0, 0.0, 0.0, 0.0)
		_tint_rect.color = _current_tint
		_sync_rect_visibility(_tint_rect)


func _apply_canvas_modulate(node: CanvasItem, target_col: Color, dur: float, group: String = "") -> void:
	if node == null or not is_instance_valid(node):
		return
	if dur <= 0.01 or not is_inside_tree() or DisplayServer.get_name() == "headless":
		node.modulate = target_col
		return
	var tw := create_tween()
	tw.tween_property(node, "modulate", target_col, dur)
	if not group.is_empty():
		if not _color_tweens.has(group):
			_color_tweens[group] = []
		(_color_tweens[group] as Array).append(tw)


func set_screen_tint(_mode: int, r_byte: int, g_byte: int, b_byte: int) -> void:
	await change_color(_mode if _mode > 0 else 0x07, r_byte, g_byte, b_byte, false)


func fade_screen_tint(_speed: int, r_byte: int, g_byte: int, b_byte: int) -> void:
	await change_color(0x07, r_byte, g_byte, b_byte, true)


func clear_camera_shift_state() -> void:
	if _active_camera_shift_tween != null and _active_camera_shift_tween.is_valid():
		_active_camera_shift_tween.kill()
	_active_camera_shift_tween = null
	_camera_shift_offset = Vector2.ZERO


func shift_camera(dir_val: int, spaces: int) -> void:
	var vp := get_viewport()
	var cam := vp.get_camera_2d() if vp != null else null
	if cam == null:
		return
	if _active_camera_shift_tween != null and _active_camera_shift_tween.is_valid():
		_active_camera_shift_tween.kill()
		_active_camera_shift_tween = null
	var delta := PS1_CAM_DIRS[dir_val & 3] * float(spaces * PartyCaterpillar.tile_size)
	var per_tile := camera_shift_sec_per_tile if camera_shift_sec_per_tile > 0.0 else camera_shift_sec
	var dur := float(maxi(0, spaces)) * maxf(0.01, per_tile)
	if not MapDirector.should_allow_camera_shift_beyond_bounds():
		var target_clamped := cam.offset + delta
		target_clamped.x = clampf(target_clamped.x, -1560.0, 1560.0)
		target_clamped.y = clampf(target_clamped.y, -1560.0, 1560.0)
		_camera_shift_offset = target_clamped
		if _pre_fade_intro_active or dur <= 0.001 or DisplayServer.get_name() == "headless" or not is_inside_tree():
			cam.offset = target_clamped
			return
		var tw_clamped := create_tween().set_trans(Tween.TRANS_LINEAR)
		_active_camera_shift_tween = tw_clamped
		tw_clamped.tween_property(cam, "offset", target_clamped, dur)
		await tw_clamped.finished
		if _active_camera_shift_tween == tw_clamped:
			_active_camera_shift_tween = null
		return

	var was_clamped_x := MapDirector.is_camera_axis_clamped(0)
	var was_clamped_y := MapDirector.is_camera_axis_clamped(1)
	var rest_offset := MapDirector.get_clamped_camera_rest_offset(cam.global_position)
	var start_offset := Vector2(
		rest_offset.x if was_clamped_x else cam.offset.x,
		rest_offset.y if was_clamped_y else cam.offset.y
	)
	_camera_shift_offset += delta
	_camera_shift_offset.x = clampf(_camera_shift_offset.x, -1560.0, 1560.0)
	_camera_shift_offset.y = clampf(_camera_shift_offset.y, -1560.0, 1560.0)
	if absf(_camera_shift_offset.x) < 0.01:
		_camera_shift_offset.x = 0.0
	if absf(_camera_shift_offset.y) < 0.01:
		_camera_shift_offset.y = 0.0
	var zero_x := is_zero_approx(_camera_shift_offset.x)
	var zero_y := is_zero_approx(_camera_shift_offset.y)

	var target_offset := start_offset
	if not is_zero_approx(delta.x):
		if zero_x:
			target_offset.x = rest_offset.x
		else:
			target_offset.x = _camera_shift_offset.x
			if delta.x > 0.0 and target_offset.x < start_offset.x:
				target_offset.x = start_offset.x
			elif delta.x < 0.0 and target_offset.x > start_offset.x:
				target_offset.x = start_offset.x
	if not is_zero_approx(delta.y):
		if zero_y:
			target_offset.y = rest_offset.y
		else:
			target_offset.y = _camera_shift_offset.y
			if delta.y > 0.0 and target_offset.y < start_offset.y:
				target_offset.y = start_offset.y
			elif delta.y < 0.0 and target_offset.y > start_offset.y:
				target_offset.y = start_offset.y

	var need_unclamp_x := (not zero_x) or (not was_clamped_x)
	var need_unclamp_y := (not zero_y) or (not was_clamped_y)
	MapDirector.apply_camera_limits(not need_unclamp_x, not need_unclamp_y)
	cam.offset = Vector2(
		start_offset.x if need_unclamp_x else 0.0,
		start_offset.y if need_unclamp_y else 0.0
	)
	var tween_target := Vector2(
		target_offset.x if need_unclamp_x else 0.0,
		target_offset.y if need_unclamp_y else 0.0
	)

	if _pre_fade_intro_active or dur <= 0.001 or DisplayServer.get_name() == "headless" or not is_inside_tree():
		cam.offset = tween_target
	else:
		var tw := create_tween().set_trans(Tween.TRANS_LINEAR)
		_active_camera_shift_tween = tw
		tw.tween_property(cam, "offset", tween_target, dur)
		await tw.finished
		if _active_camera_shift_tween == tw:
			_active_camera_shift_tween = null

	MapDirector.apply_camera_limits(zero_x, zero_y)
	if zero_x:
		cam.offset.x = 0.0
	if zero_y:
		cam.offset.y = 0.0


func reset_camera_shift() -> void:
	var vp := get_viewport()
	var cam := vp.get_camera_2d() if vp != null else null
	if cam == null:
		return
	if _active_camera_shift_tween != null and _active_camera_shift_tween.is_valid():
		_active_camera_shift_tween.kill()
		_active_camera_shift_tween = null
	if not MapDirector.should_allow_camera_shift_beyond_bounds():
		var clamped_dist := absf(cam.offset.x) + absf(cam.offset.y)
		_camera_shift_offset = Vector2.ZERO
		var per_tile_c := camera_shift_sec_per_tile if camera_shift_sec_per_tile > 0.0 else camera_shift_sec
		var dur_c := (clamped_dist / float(maxi(1, PartyCaterpillar.tile_size))) * maxf(0.01, per_tile_c)
		if _pre_fade_intro_active or dur_c <= 0.001 or DisplayServer.get_name() == "headless" or not is_inside_tree():
			cam.offset = Vector2.ZERO
			return
		var tw_c := create_tween().set_trans(Tween.TRANS_LINEAR)
		_active_camera_shift_tween = tw_c
		tw_c.tween_property(cam, "offset", Vector2.ZERO, dur_c)
		await tw_c.finished
		if _active_camera_shift_tween == tw_c:
			_active_camera_shift_tween = null
		return

	var was_clamped_x := MapDirector.is_camera_axis_clamped(0)
	var was_clamped_y := MapDirector.is_camera_axis_clamped(1)
	var rest_offset := MapDirector.get_clamped_camera_rest_offset(cam.global_position)
	var start_offset := Vector2(
		rest_offset.x if was_clamped_x else cam.offset.x,
		rest_offset.y if was_clamped_y else cam.offset.y
	)
	var px_dist := absf(_camera_shift_offset.x) + absf(_camera_shift_offset.y)
	if px_dist <= 0.001:
		px_dist = absf(start_offset.x - rest_offset.x) + absf(start_offset.y - rest_offset.y)
	_camera_shift_offset = Vector2.ZERO
	var per_tile := camera_shift_sec_per_tile if camera_shift_sec_per_tile > 0.0 else camera_shift_sec
	var dur := (px_dist / float(maxi(1, PartyCaterpillar.tile_size))) * maxf(0.01, per_tile)
	if _pre_fade_intro_active or dur <= 0.001 or DisplayServer.get_name() == "headless" or not is_inside_tree():
		MapDirector.apply_camera_limits(true, true)
		cam.offset = Vector2.ZERO
		return
	if not was_clamped_x or not was_clamped_y:
		var target_offset := Vector2(
			rest_offset.x if not was_clamped_x else 0.0,
			rest_offset.y if not was_clamped_y else 0.0
		)
		var tw := create_tween().set_trans(Tween.TRANS_LINEAR)
		_active_camera_shift_tween = tw
		tw.tween_property(cam, "offset", target_offset, dur)
		await tw.finished
		if _active_camera_shift_tween == tw:
			_active_camera_shift_tween = null
	MapDirector.apply_camera_limits(true, true)
	cam.offset = Vector2.ZERO


func flash_screen(flash_color: Color = Color.WHITE, duration_sec: float = 0.2) -> void:
	if _pre_fade_intro_active:
		await finish_pre_fade_intro()
	_flash_rect.color = Color(flash_color.r, flash_color.g, flash_color.b, 0.85)
	_flash_rect.visible = true
	var tw := create_tween()
	tw.tween_property(_flash_rect, "color:a", 0.0, maxf(0.02, duration_sec))
	await tw.finished
	_sync_rect_visibility(_flash_rect)
	flash_completed.emit()


func swing_screen() -> void:
	if _pre_fade_intro_active:
		await finish_pre_fade_intro()
	var vp := get_viewport()
	var cam := vp.get_camera_2d() if vp != null else null
	if cam == null:
		await get_tree().create_timer(float(swing_screen_frames) / 60.0).timeout
		shake_completed.emit()
		return
	if _active_shake_tween != null and _active_shake_tween.is_valid():
		_active_shake_tween.kill()
	var allow_unclamp := MapDirector.should_allow_camera_shift_beyond_bounds()
	var was_clamped_x := MapDirector.is_camera_axis_clamped(0)
	var was_clamped_y := MapDirector.is_camera_axis_clamped(1)
	var origin := cam.offset
	if allow_unclamp:
		var rest_offset := MapDirector.get_clamped_camera_rest_offset(cam.global_position)
		origin = Vector2(
			rest_offset.x if was_clamped_x else cam.offset.x,
			rest_offset.y if was_clamped_y else cam.offset.y
		)
		MapDirector.apply_camera_limits(false, false)
		cam.offset = origin
	var frame_dt := 1.0 / 60.0
	for _i in range(maxi(1, swing_screen_frames)):
		cam.offset = origin + Vector2(
			float(randi_range(swing_screen_min_px, swing_screen_max_px)),
			float(randi_range(swing_screen_min_px, swing_screen_max_px))
		)
		await get_tree().create_timer(frame_dt).timeout
	if allow_unclamp:
		MapDirector.apply_camera_limits(was_clamped_x, was_clamped_y)
		cam.offset = Vector2(
			0.0 if was_clamped_x else origin.x,
			0.0 if was_clamped_y else origin.y
		)
	else:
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
	var allow_unclamp := MapDirector.should_allow_camera_shift_beyond_bounds()
	var was_clamped_x := MapDirector.is_camera_axis_clamped(0)
	var was_clamped_y := MapDirector.is_camera_axis_clamped(1)
	var origin := cam.offset
	if allow_unclamp:
		var rest_offset := MapDirector.get_clamped_camera_rest_offset(cam.global_position)
		origin = Vector2(
			rest_offset.x if was_clamped_x else cam.offset.x,
			rest_offset.y if was_clamped_y else cam.offset.y
		)
		MapDirector.apply_camera_limits(false, false)
		cam.offset = origin
	_active_shake_tween = create_tween()
	var steps := maxi(2, int(duration_sec / 0.04))
	for i in range(steps):
		var dx := intensity_px if (i % 2 == 0) else -intensity_px
		var dy := (intensity_px * 0.5) if (i % 3 == 0) else -(intensity_px * 0.5)
		_active_shake_tween.tween_property(cam, "offset", origin + Vector2(dx, dy), 0.04)
	_active_shake_tween.tween_property(cam, "offset", origin, 0.02)
	await _active_shake_tween.finished
	if allow_unclamp:
		MapDirector.apply_camera_limits(was_clamped_x, was_clamped_y)
		cam.offset = Vector2(
			0.0 if was_clamped_x else origin.x,
			0.0 if was_clamped_y else origin.y
		)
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


func _load_fx_tex(fx_idx: int, prefer_cycle: bool = false) -> Dictionary:
	var clamped := clampi(fx_idx, 0, 17)
	if prefer_cycle and _ScreenEffectPlayer.CYCLE_FRAME_COUNTS.has(clamped):
		var cyc_tex := GameRegistry.load_texture("res://assets/effects/event_fx_%02d_cycle.png" % clamped)
		if cyc_tex != null:
			var fc := int(_ScreenEffectPlayer.CYCLE_FRAME_COUNTS[clamped])
			return {
				"tex": cyc_tex,
				"frames": fc,
				"fw": float(cyc_tex.get_width()) / float(maxi(1, fc)),
				"fh": float(cyc_tex.get_height()),
			}
	var tex := GameRegistry.load_texture("res://assets/effects/event_fx_%02d.png" % clamped)
	if tex == null:
		return {}
	return {
		"tex": tex,
		"frames": 1,
		"fw": float(tex.get_width()),
		"fh": float(tex.get_height()),
	}


func _resolve_fx_origin(target: int, vp: Vector2, other_origin: Vector2 = Vector2(-1.0, -1.0), sub: int = -1) -> Vector2:
	var base := target & 0xF7
	var is_rnd := (target & 0x08) != 0
	# RPG3.EXE 0x80041E08..0x80041E40: Light (3), Spotlight (5), and Lightning (9)
	# shift the origin from sprite vertical center down by sprite_height / 2 (to feet / tile bottom).
	var ground_anchored := (sub == 3 or sub == 5 or sub == 9)
	match base:
		0:
			var ppos := PartyCaterpillar.get_leader_screen_pos()
			if ppos.x >= 0.0 and ppos.y >= 0.0:
				return ppos + Vector2(0.0, 32.0 if ground_anchored else 16.0)
		1:
			var epos := EventDirector.get_active_event_screen_pos()
			if epos.x >= 0.0 and epos.y >= 0.0:
				var ev_h := EventDirector.get_active_event_sprite_height()
				return epos + Vector2(0.0, ev_h if ground_anchored else ev_h * 0.5)
		2:
			return Vector2(
				randf_range(24.0, maxf(24.0, vp.x - 24.0)),
				randf_range(24.0, maxf(24.0, vp.y - 24.0))
			)
		3:
			var sx3 := randf_range(0.0, vp.x) if is_rnd else (other_origin.x if other_origin.x >= 0.0 else vp.x * 0.5)
			return Vector2(sx3, -24.0)
		4:
			var sx4 := randf_range(0.0, vp.x) if is_rnd else (other_origin.x if other_origin.x >= 0.0 else vp.x * 0.5)
			return Vector2(sx4, vp.y + 24.0)
		5:
			var sy5 := randf_range(0.0, vp.y) if is_rnd else (other_origin.y if other_origin.y >= 0.0 else vp.y * 0.5)
			return Vector2(-24.0, sy5)
		6:
			var sy6 := randf_range(0.0, vp.y) if is_rnd else (other_origin.y if other_origin.y >= 0.0 else vp.y * 0.5)
			return Vector2(vp.x + 24.0, sy6)
	return vp * 0.5


func play_screen_effect(sub: int, sfx_id: int = 0, target: int = 0, target2: int = 0) -> void:
	if _pre_fade_intro_active:
		await finish_pre_fade_intro()
	_clear_fx_container()
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		if sfx_id > 0:
			AudioDirector.play_sfx(sfx_id, 10)
		return
	var vp := get_viewport().get_visible_rect().size
	var origin: Vector2
	var dst := Vector2.ZERO
	if sub == 4:
		var other_first := ((target & 0xF7) >= 3 and (target & 0xF7) <= 6) and ((target2 & 0xF7) < 3)
		if other_first:
			dst = _resolve_fx_origin(target2, vp, Vector2(-1.0, -1.0), sub)
			origin = _resolve_fx_origin(target, vp, dst, sub)
		else:
			origin = _resolve_fx_origin(target, vp, Vector2(-1.0, -1.0), sub)
			dst = _resolve_fx_origin(target2, vp, origin, sub)
	else:
		origin = _resolve_fx_origin(target, vp, Vector2(-1.0, -1.0), sub)

	var needed_tex: Dictionary = {}
	match sub:
		0, 1:
			needed_tex[4] = _load_fx_tex(4, true)
			needed_tex[5] = _load_fx_tex(5, true)
		2:
			needed_tex[6] = _load_fx_tex(6, true)
		3:
			needed_tex[8] = _load_fx_tex(8, true)
		4:
			needed_tex[7] = _load_fx_tex(7, true)
		6:
			needed_tex[0] = _load_fx_tex(0, false)
		7:
			needed_tex[1] = _load_fx_tex(1, false)
			needed_tex[2] = _load_fx_tex(2, false)
			needed_tex[3] = _load_fx_tex(3, false)
		9:
			for li in range(9, 15):
				needed_tex[li] = _load_fx_tex(li, false)
		10:
			needed_tex[15] = _load_fx_tex(15, false)
			needed_tex[16] = _load_fx_tex(16, false)
		11:
			needed_tex[17] = _load_fx_tex(17, false)

	var player := _ScreenEffectPlayer.new()
	_fx_container.add_child(player)
	player.setup(sub, sfx_id, origin, dst, vp, needed_tex)
	if not player.done:
		await player.finished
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


func get_psx_title_y(place_idx: int, vp_height: float = 204.0) -> float:
	match place_idx & 3:
		1:
			return vp_height * (40.0 / 204.0)
		2:
			return vp_height * (142.0 / 204.0)
		_:
			return vp_height * (90.0 / 204.0)


func format_psx_title_text(raw_text: String) -> String:
	return raw_text.replace(" ", "\u00A0")


func _get_title_font_variation(lbl: Label) -> FontVariation:
	if _title_font_var == null:
		_title_font_var = FontVariation.new()
		var base_font := lbl.get_theme_default_font() if lbl != null else null
		if base_font != null:
			_title_font_var.base_font = base_font
		_title_font_var.spacing_space = 6
		_title_font_var.spacing_glyph = 1
	return _title_font_var


func _get_psx_title_bitmap_font(color_idx: int) -> Font:
	var cidx := color_idx & 3
	if _psx_title_bitmap_fonts.has(cidx):
		return _psx_title_bitmap_fonts[cidx] as Font
	var path := "res://assets/ui/font_large_p%d.png" % cidx
	var tex := GameRegistry.load_texture(path)
	if tex == null:
		tex = GameRegistry.load_texture("res://assets/ui/font_large.png")
	if tex == null:
		_psx_title_bitmap_fonts[cidx] = null
		return null
	var src := tex.get_image()
	if src == null or src.get_width() < 240 or src.get_height() < 240:
		_psx_title_bitmap_fonts[cidx] = null
		return null
	if src.get_format() != Image.FORMAT_RGBA8:
		src.convert(Image.FORMAT_RGBA8)

	var img_w := src.get_width()
	var raw := src.get_data()
	var font := FontFile.new()
	font.fixed_size = 24
	font.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_ENABLED
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.generate_mipmaps = false
	var fsz := Vector2i(24, 0)
	font.set_cache_ascent(0, 24, 20.0)
	font.set_cache_descent(0, 24, 4.0)
	font.set_texture_image(0, fsz, 0, src)
	for ch in range(0x20, 0x7F):
		if ch == 0x20:
			font.set_glyph_advance(0, 24, ch, Vector2(12.0, 0.0))
			font.set_glyph_advance(0, 24, 0xA0, Vector2(12.0, 0.0))
			continue
		var idx := ch - 0x20
		var u := (idx % 10) * 24
		var v := (idx / 10) * 24
		var min_x := 24
		var max_x := -1
		for gy in range(24):
			var row_off := ((v + gy) * img_w + u) * 4
			for gx in range(24):
				if raw[row_off + gx * 4 + 3] > 64:
					if gx < min_x:
						min_x = gx
					if gx > max_x:
						max_x = gx
		var x0 := 0 if max_x < 0 else min_x
		var gw := 12 if max_x < 0 else clampi(max_x - min_x + 1, 2, 24)
		font.set_glyph_texture_idx(0, fsz, ch, 0)
		font.set_glyph_uv_rect(0, fsz, ch, Rect2(float(u + x0), float(v), float(gw), 24.0))
		font.set_glyph_size(0, fsz, ch, Vector2(float(gw), 24.0))
		font.set_glyph_offset(0, fsz, ch, Vector2(0.0, -20.0))
		font.set_glyph_advance(0, 24, ch, Vector2(float(gw + 1), 0.0))
	if ThemeDB.fallback_font != null:
		font.fallbacks = [ThemeDB.fallback_font]
	_psx_title_bitmap_fonts[cidx] = font
	return font


func load_psx_title_bg(bg_id: int) -> Texture2D:
	if bg_id <= 0:
		return null
	if bg_id >= 10:
		var custom := GameRegistry.load_texture("res://assets/backgrounds/background_00_custom_title.png")
		if custom != null:
			return custom
	return GameRegistry.load_texture("res://assets/backgrounds/background_%02d.png" % clampi(bg_id, 1, 10))


func _get_title_scanline_shader() -> Shader:
	if _title_scanline_shader == null:
		_title_scanline_shader = Shader.new()
		_title_scanline_shader.code = """shader_type canvas_item;
uniform float parity = 0.0;
varying float v_local_y;
void vertex() {
	v_local_y = VERTEX.y;
}
void fragment() {
	if (abs(mod(floor(v_local_y), 2.0) - parity) > 0.5) {
		discard;
	}
}
"""
	return _title_scanline_shader


func cleanup_title_animation(lbl: Label = null) -> void:
	if _title_converge_twin != null and is_instance_valid(_title_converge_twin):
		_title_converge_twin.queue_free()
	_title_converge_twin = null
	if lbl != null and is_instance_valid(lbl):
		lbl.material = null


func animate_psx_title_label(lbl: Label, effect_id: int, target_y: float, vp_size: Vector2, duration_sec: float = -1.0) -> Tween:
	if lbl == null:
		return null
	lbl.visible = false
	cleanup_title_animation(lbl)
	var target_x := 0.0 if lbl.size.x >= vp_size.x - 1.0 else lbl.position.x
	if lbl.anchor_left == 0.5 and lbl.size.x > 0.0 and target_x < 0.0:
		target_x = (vp_size.x - lbl.size.x) * 0.5
	lbl.scale = Vector2.ONE
	lbl.modulate = Color(1.0, 1.0, 1.0, 1.0)
	lbl.pivot_offset = lbl.size * 0.5
	lbl.position = Vector2(target_x, target_y)
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		lbl.visible = true
		return null
	var eff := effect_id & 0x07
	if eff == 0:
		lbl.visible = true
		return null
	var dur := default_fade_sec if duration_sec < 0.0 else maxf(0.05, duration_sec)
	var tw := create_tween()
	match eff:
		1:  # Fade In
			lbl.modulate.a = 0.0
			lbl.visible = true
			tw.tween_property(lbl, "modulate:a", 1.0, dur)
		2:  # Fade From Top
			lbl.modulate.a = 0.0
			lbl.position.y = -32.0
			lbl.visible = true
			tw.set_parallel(true)
			tw.tween_property(lbl, "modulate:a", 1.0, dur)
			tw.tween_property(lbl, "position:y", target_y, dur)
		3:  # Top
			lbl.position.y = -32.0
			lbl.visible = true
			tw.tween_property(lbl, "position:y", target_y, dur)
		4:  # Right
			lbl.position.x = target_x + vp_size.x
			lbl.visible = true
			tw.tween_property(lbl, "position:x", target_x, dur)
		5:  # Left & Right (RPG3.EXE 0x8006DB9C: even/odd scanlines converge from +-vp_size.x)
			var slide_dist := vp_size.x
			var sh := _get_title_scanline_shader()
			var mat_even := ShaderMaterial.new()
			mat_even.shader = sh
			mat_even.set_shader_parameter("parity", 0.0)
			lbl.material = mat_even
			lbl.position.x = target_x - slide_dist

			var twin := Label.new()
			twin.name = "TitleConvergeTwin"
			twin.visible = false
			twin.text = lbl.text
			twin.horizontal_alignment = lbl.horizontal_alignment
			twin.vertical_alignment = lbl.vertical_alignment
			twin.anchor_left = lbl.anchor_left
			twin.anchor_right = lbl.anchor_right
			twin.anchor_top = lbl.anchor_top
			twin.anchor_bottom = lbl.anchor_bottom
			twin.grow_horizontal = lbl.grow_horizontal
			twin.grow_vertical = lbl.grow_vertical
			twin.size = lbl.size
			twin.position = Vector2(target_x + slide_dist, target_y)
			var custom_font := lbl.get_theme_font("font")
			if custom_font != null:
				twin.add_theme_font_override("font", custom_font)
			twin.add_theme_font_size_override("font_size", lbl.get_theme_font_size("font_size"))
			twin.add_theme_color_override("font_color", lbl.get_theme_color("font_color"))
			twin.add_theme_color_override("font_outline_color", lbl.get_theme_color("font_outline_color"))
			twin.add_theme_constant_override("outline_size", lbl.get_theme_constant("outline_size"))
			twin.texture_filter = lbl.texture_filter
			var mat_odd := ShaderMaterial.new()
			mat_odd.shader = sh
			mat_odd.set_shader_parameter("parity", 1.0)
			twin.material = mat_odd
			var parent_node := lbl.get_parent()
			if parent_node != null:
				parent_node.add_child(twin)
				parent_node.move_child(twin, lbl.get_index() + 1)
				_title_converge_twin = twin
			lbl.visible = true
			if _title_converge_twin != null:
				_title_converge_twin.visible = true
			tw.set_parallel(true).set_trans(Tween.TRANS_LINEAR)
			tw.tween_property(lbl, "position:x", target_x, dur)
			if _title_converge_twin != null:
				tw.tween_property(_title_converge_twin, "position:x", target_x, dur)
			var lbl_ref: WeakRef = weakref(lbl)
			tw.finished.connect(func() -> void:
				var target := lbl_ref.get_ref() as Label
				if target != null:
					cleanup_title_animation(target), CONNECT_ONE_SHOT)
		6:  # Background (zoom in)
			lbl.scale = Vector2(0.15, 0.15)
			lbl.modulate.a = 0.0
			lbl.visible = true
			tw.set_parallel(true)
			tw.tween_property(lbl, "scale", Vector2.ONE, dur)
			tw.tween_property(lbl, "modulate:a", 1.0, dur)
		7:  # Foreground (zoom out / slam)
			lbl.scale = Vector2(2.8, 2.8)
			lbl.modulate.a = 0.0
			lbl.visible = true
			tw.set_parallel(true)
			tw.tween_property(lbl, "scale", Vector2.ONE, dur)
			tw.tween_property(lbl, "modulate:a", 1.0, dur)
	return tw


func animate_psx_title_label_exit_split(lbl: Label, vp_size: Vector2, duration_sec: float = -1.0) -> void:
	if lbl == null:
		return
	cleanup_title_animation(lbl)
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		lbl.visible = false
		return
	var dur := default_fade_sec if duration_sec < 0.0 else maxf(0.05, duration_sec)
	var target_x := 0.0 if lbl.size.x >= vp_size.x - 1.0 else lbl.position.x
	var target_y := lbl.position.y
	var slide_dist := vp_size.x
	var sh := _get_title_scanline_shader()
	var mat_even := ShaderMaterial.new()
	mat_even.shader = sh
	mat_even.set_shader_parameter("parity", 0.0)
	lbl.material = mat_even
	lbl.position = Vector2(target_x, target_y)

	var twin := Label.new()
	twin.name = "TitleExitSplitTwin"
	twin.text = lbl.text
	twin.horizontal_alignment = lbl.horizontal_alignment
	twin.vertical_alignment = lbl.vertical_alignment
	twin.anchor_left = lbl.anchor_left
	twin.anchor_right = lbl.anchor_right
	twin.anchor_top = lbl.anchor_top
	twin.anchor_bottom = lbl.anchor_bottom
	twin.grow_horizontal = lbl.grow_horizontal
	twin.grow_vertical = lbl.grow_vertical
	twin.size = lbl.size
	twin.position = Vector2(target_x, target_y)
	var custom_font := lbl.get_theme_font("font")
	if custom_font != null:
		twin.add_theme_font_override("font", custom_font)
	twin.add_theme_font_size_override("font_size", lbl.get_theme_font_size("font_size"))
	twin.add_theme_color_override("font_color", lbl.get_theme_color("font_color"))
	twin.add_theme_color_override("font_outline_color", lbl.get_theme_color("font_outline_color"))
	twin.add_theme_constant_override("outline_size", lbl.get_theme_constant("outline_size"))
	twin.texture_filter = lbl.texture_filter
	var mat_odd := ShaderMaterial.new()
	mat_odd.shader = sh
	mat_odd.set_shader_parameter("parity", 1.0)
	twin.material = mat_odd
	var parent_node := lbl.get_parent()
	if parent_node != null:
		parent_node.add_child(twin)
		parent_node.move_child(twin, lbl.get_index() + 1)
		_title_converge_twin = twin

	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_LINEAR)
	tw.tween_property(lbl, "position:x", target_x - slide_dist, dur)
	tw.tween_property(lbl, "modulate:a", 0.0, dur)
	if _title_converge_twin != null:
		tw.tween_property(_title_converge_twin, "position:x", target_x + slide_dist, dur)
		tw.tween_property(_title_converge_twin, "modulate:a", 0.0, dur)
	await tw.finished
	lbl.visible = false
	cleanup_title_animation(lbl)


func apply_psx_title_label_style(lbl: Label, title_txt: String, color_idx: int) -> void:
	if lbl == null:
		return
	lbl.text = format_psx_title_text(title_txt)
	var title_bf := _get_psx_title_bitmap_font(color_idx) if use_psx_title_bitmap_font else null
	if title_bf != null:
		lbl.add_theme_font_override("font", title_bf)
		lbl.add_theme_font_size_override("font_size", 24)
		lbl.add_theme_color_override("font_color", Color.WHITE)
		lbl.add_theme_constant_override("outline_size", 0)
		lbl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	else:
		lbl.add_theme_font_override("font", _get_title_font_variation(lbl))
		lbl.add_theme_font_size_override("font_size", 18)
		lbl.add_theme_color_override("font_color", get_psx_title_color(color_idx))
		lbl.add_theme_constant_override("outline_size", 2)
		lbl.texture_filter = CanvasItem.TEXTURE_FILTER_PARENT_NODE


func fit_psx_title_label_horizontal(lbl: Label, vp_width: float, margin_px: float = 12.0) -> float:
	if lbl == null:
		return 1.0
	var fnt := lbl.get_theme_font("font")
	var fsz := lbl.get_theme_font_size("font_size")
	if fsz <= 0:
		fsz = 24
	var measured_w := 0.0
	if fnt != null:
		measured_w = fnt.get_string_size(lbl.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fsz).x
	else:
		measured_w = float(lbl.text.length() * 12)
	var max_w := maxf(24.0, vp_width - margin_px)
	var sx := 1.0
	if measured_w > max_w and measured_w > 0.0:
		sx = clampf(max_w / measured_w, 0.25, 1.0)
	lbl.size = Vector2(maxf(vp_width, ceilf(measured_w) + 8.0), 28.0)
	lbl.pivot_offset = lbl.size * 0.5
	return sx


func play_title_sequence() -> void:
	var was_pre_fade := _pre_fade_intro_active
	var was_black := (_tint_rect != null and _tint_rect.color.a >= 0.99)
	if was_pre_fade:
		reset_pre_fade_intro()
		set_blackout_immediate(true)
	elif not was_black and DisplayServer.get_name() != "headless" and is_inside_tree():
		await fade_to_black(default_fade_sec)

	var te := GameRegistry.title_edit
	var bg_id := int(te.get("bg_id", 1))
	var bgm_id := int(te.get("bgm_id", 0))
	var text_enabled := bool(te.get("text_enabled", true))
	var title_txt := String(te.get("title_text", GameRegistry.game_title))
	var color_idx := int(te.get("color", 0))
	var place_idx := int(te.get("place", 0))
	var effect_idx := int(te.get("effect", 0))

	var prev_bgm_id := AudioDirector.current_bgm_id
	if prev_bgm_id > 0:
		AudioDirector.save_bgm()
	if bgm_id > 0:
		AudioDirector.play_bgm(bgm_id)

	var vp := get_viewport().get_visible_rect().size
	var label_target_y := get_psx_title_y(place_idx, vp.y) - 12.0
	_title_ov_root.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_title_ov_bg_rect.texture = load_psx_title_bg(bg_id)
	_title_ov_bg_rect.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_title_ov_label.visible = false
	apply_psx_title_label_style(_title_ov_label, title_txt, color_idx)
	_title_ov_label.size = Vector2(vp.x, 28.0)
	_title_ov_label.position = Vector2(0.0, label_target_y)
	_title_ov_layer.visible = true

	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		_title_ov_layer.visible = false
		if prev_bgm_id > 0:
			AudioDirector.play_bgm(prev_bgm_id)
		else:
			AudioDirector.play_bgm(0)
		title_sequence_completed.emit()
		return

	var in_tw := create_tween()
	in_tw.tween_property(_title_ov_bg_rect, "modulate:a", 1.0, default_fade_sec)
	await in_tw.finished

	if text_enabled and not title_txt.is_empty():
		var anim_tw := animate_psx_title_label(_title_ov_label, effect_idx, label_target_y, vp)
		if anim_tw != null and anim_tw.is_valid():
			await anim_tw.finished

	_title_ov_active = true
	await _title_ov_dismissed
	_title_ov_active = false

	var out_tw := create_tween().set_parallel(true)
	out_tw.tween_property(_title_ov_bg_rect, "modulate:a", 0.0, default_fade_sec)
	if _title_ov_label.visible:
		out_tw.tween_property(_title_ov_label, "modulate:a", 0.0, default_fade_sec)
	if _title_converge_twin != null and is_instance_valid(_title_converge_twin) and _title_converge_twin.visible:
		out_tw.tween_property(_title_converge_twin, "modulate:a", 0.0, default_fade_sec)
	if AudioDirector.current_bgm_id > 0:
		await AudioDirector.fade_out_bgm(default_fade_sec)
	if out_tw.is_running():
		await out_tw.finished

	cleanup_title_animation(_title_ov_label)
	_title_ov_label.visible = false
	set_blackout_immediate(true)
	_title_ov_layer.visible = false
	if prev_bgm_id > 0:
		AudioDirector.play_bgm(prev_bgm_id)
	if not was_pre_fade and not was_black:
		await restore_screen(default_fade_sec)
	title_sequence_completed.emit()


func _format_banner_text(raw_text: String) -> String:
	var raw_lines := raw_text.split("\n")
	var start_idx := 0
	while start_idx < raw_lines.size() and raw_lines[start_idx].strip_edges().is_empty():
		start_idx += 1
	var end_idx := raw_lines.size() - 1
	while end_idx >= start_idx and raw_lines[end_idx].strip_edges().is_empty():
		end_idx -= 1
	var cleaned := PackedStringArray()
	for i in range(start_idx, end_idx + 1):
		var line := String(raw_lines[i])
		var stripped := line.strip_edges()
		if stripped.is_empty():
			cleaned.append("")
		elif line.begins_with("  ") and not line.begins_with("   "):
			cleaned.append("  " + stripped)
		else:
			cleaned.append(stripped)
	return "\n".join(cleaned)


func _is_banner_diagram(lines: PackedStringArray) -> bool:
	for line in lines:
		if String(line).strip_edges().find("   ") >= 0:
			return true
	return false


func is_banner_heading_line(raw_line: String, idx: int, lines: PackedStringArray, is_diagram: bool = false) -> bool:
	if raw_line.strip_edges().is_empty():
		return false
	if is_diagram:
		return true
	return MenuStack.is_scrolling_heading_line(raw_line, idx, lines)


func _build_banner_visual_lines(formatted: String, max_width: float, font: Font) -> Array[Dictionary]:
	var logical_lines := formatted.split("\n")
	var is_diagram := _is_banner_diagram(logical_lines)
	var visual_lines: Array[Dictionary] = []
	for i in range(logical_lines.size()):
		var line := String(logical_lines[i])
		if line.strip_edges().is_empty():
			visual_lines.append({"text": "", "is_heading": false})
			continue
		var is_heading := is_banner_heading_line(line, i, logical_lines, is_diagram)
		var full_w := font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1.0, banner_font_size).x if font != null else float(line.length()) * (float(banner_font_size) * 0.62)
		if full_w <= max_width:
			visual_lines.append({"text": line, "is_heading": is_heading})
			continue
		var lead_indent := "  " if (not is_heading and line.begins_with("  ")) else ""
		var words := line.split(" ", false)
		if words.is_empty():
			visual_lines.append({"text": "", "is_heading": false})
			continue
		var cur := lead_indent + words[0]
		for wi in range(1, words.size()):
			var cand := cur + " " + words[wi]
			var w_px := font.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1.0, banner_font_size).x if font != null else float(cand.length()) * (float(banner_font_size) * 0.62)
			if w_px <= max_width:
				cur = cand
			else:
				visual_lines.append({"text": cur, "is_heading": is_heading})
				cur = words[wi]
		visual_lines.append({"text": cur, "is_heading": is_heading})
	return visual_lines


func _get_banner_metrics() -> Dictionary:
	var font := _banner_label.get_theme_font("font") if _banner_label != null else null
	var line_sp := _banner_label.get_theme_constant("line_spacing") if _banner_label != null else 2
	var line_h := ceilf(font.get_height(banner_font_size)) if font != null else float(banner_font_size + 4)
	return {"font": font, "line_sp": line_sp, "line_h": line_h}


func _populate_banner_lines(line_entries: Array) -> void:
	if _banner_vbox == null:
		return
	var metrics := _get_banner_metrics()
	var line_sp := int(metrics["line_sp"])
	var line_h := float(metrics["line_h"])
	var inner_w := maxf(32.0, _banner_vbox.size.x)
	_banner_vbox.add_theme_constant_override("separation", line_sp)
	for ch in _banner_vbox.get_children():
		_banner_vbox.remove_child(ch)
		ch.queue_free()
	for entry in line_entries:
		var entry_dict := entry as Dictionary
		var entry_text := String(entry_dict.get("text", ""))
		if entry_text.strip_edges().is_empty():
			var spacer := Control.new()
			spacer.custom_minimum_size = Vector2(inner_w, line_h)
			spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_banner_vbox.add_child(spacer)
			continue
		var align := HORIZONTAL_ALIGNMENT_CENTER if (banner_center_headings and bool(entry_dict.get("is_heading", false))) else banner_text_align
		var lbl := Label.new()
		lbl.horizontal_alignment = align
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		MenuStack.apply_ui_font_to_label(lbl, banner_font_size, false, true)
		lbl.add_theme_constant_override("line_spacing", line_sp)
		lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
		lbl.add_theme_constant_override("outline_size", 2)
		lbl.text = entry_text.strip_edges() if align == HORIZONTAL_ALIGNMENT_CENTER else entry_text
		lbl.custom_minimum_size = Vector2(inner_w, line_h)
		_banner_vbox.add_child(lbl)


func _resolve_banner_page_data(text: String, page_idx: int) -> Dictionary:
	if page_idx >= 0 and page_idx < _banner_cached_pages.size():
		var cached := _banner_cached_pages[page_idx]
		if String(cached.get("text", "")) == text:
			return cached
	MenuStack.apply_ui_font_to_label(_banner_label, banner_font_size, false, true)
	var vp_size := get_viewport().get_visible_rect().size
	var max_width := maxf(32.0, vp_size.x - BANNER_PAD_X * 2.0)
	var font := _banner_label.get_theme_font("font") if _banner_label != null else null
	var formatted := _format_banner_text(text)
	var visual_lines := _build_banner_visual_lines(formatted, max_width, font)
	return {"text": formatted, "lines": visual_lines}


func _update_banner_gradient(total_h: float, fade_px: float) -> void:
	var fade_r := clampf(fade_px / maxf(1.0, total_h), 0.0, 0.48)
	var bg_a := clampf(banner_bg_alpha, 0.0, 1.0)
	var key := "%.4f:%.4f" % [fade_r, bg_a]
	if key == _banner_grad_key and _banner_gradient_tex != null:
		return
	_banner_grad_key = key

	var grad := Gradient.new()
	grad.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_LINEAR
	if fade_r <= 0.001:
		grad.offsets = PackedFloat32Array([0.0, 1.0])
		grad.colors = PackedColorArray([
			Color(0.0, 0.0, 0.0, bg_a),
			Color(0.0, 0.0, 0.0, bg_a),
		])
	else:
		grad.offsets = PackedFloat32Array([
			0.0,
			fade_r * 0.25,
			fade_r * 0.50,
			fade_r * 0.75,
			fade_r,
			1.0 - fade_r,
			1.0 - fade_r * 0.75,
			1.0 - fade_r * 0.50,
			1.0 - fade_r * 0.25,
			1.0,
		])
		grad.colors = PackedColorArray([
			Color(0.0, 0.0, 0.0, 0.0),
			Color(0.0, 0.0, 0.0, bg_a * 0.15625),
			Color(0.0, 0.0, 0.0, bg_a * 0.5),
			Color(0.0, 0.0, 0.0, bg_a * 0.84375),
			Color(0.0, 0.0, 0.0, bg_a),
			Color(0.0, 0.0, 0.0, bg_a),
			Color(0.0, 0.0, 0.0, bg_a * 0.84375),
			Color(0.0, 0.0, 0.0, bg_a * 0.5),
			Color(0.0, 0.0, 0.0, bg_a * 0.15625),
			Color(0.0, 0.0, 0.0, 0.0),
		])

	if _banner_gradient_tex == null:
		_banner_gradient_tex = GradientTexture2D.new()
		_banner_gradient_tex.width = 1
		_banner_gradient_tex.height = 128
		_banner_gradient_tex.fill = GradientTexture2D.FILL_LINEAR
		_banner_gradient_tex.fill_from = Vector2(0.0, 0.0)
		_banner_gradient_tex.fill_to = Vector2(0.0, 1.0)
	_banner_gradient_tex.gradient = grad
	if _banner_bg != null:
		_banner_bg.texture = _banner_gradient_tex


func paginate_message_banner(raw_text: String) -> Array[String]:
	MenuStack.apply_ui_font_to_label(_banner_label, banner_font_size, false, true)
	var vp_size := get_viewport().get_visible_rect().size
	var max_width := maxf(32.0, vp_size.x - BANNER_PAD_X * 2.0)
	var font := _banner_label.get_theme_font("font") if _banner_label != null else null
	var formatted := _format_banner_text(raw_text)
	var visual_lines := _build_banner_visual_lines(formatted, max_width, font)

	_banner_cached_pages.clear()
	if visual_lines.is_empty():
		_banner_cached_pages.append({"text": "", "lines": []})
		return [""]
	var max_lines := maxi(1, banner_max_lines_per_page)
	var pages: Array[String] = []
	var page_buf: Array[Dictionary] = []
	for vline in visual_lines:
		var vtext := String(vline.get("text", ""))
		if page_buf.is_empty() and vtext.strip_edges().is_empty():
			continue
		page_buf.append(vline)
		if page_buf.size() >= max_lines:
			while not page_buf.is_empty() and String((page_buf[page_buf.size() - 1] as Dictionary).get("text", "")).strip_edges().is_empty():
				page_buf.remove_at(page_buf.size() - 1)
			if not page_buf.is_empty():
				var p_lines := PackedStringArray()
				for pe in page_buf:
					p_lines.append(String((pe as Dictionary).get("text", "")))
				var p_text := "\n".join(p_lines)
				pages.append(p_text)
				_banner_cached_pages.append({"text": p_text, "lines": page_buf.duplicate()})
			page_buf.clear()
	while not page_buf.is_empty() and String((page_buf[page_buf.size() - 1] as Dictionary).get("text", "")).strip_edges().is_empty():
		page_buf.remove_at(page_buf.size() - 1)
	if not page_buf.is_empty():
		var p_lines := PackedStringArray()
		for pe in page_buf:
			p_lines.append(String((pe as Dictionary).get("text", "")))
		var p_text := "\n".join(p_lines)
		pages.append(p_text)
		_banner_cached_pages.append({"text": p_text, "lines": page_buf.duplicate()})
	if pages.is_empty():
		_banner_cached_pages.append({"text": "", "lines": []})
		return [""]
	return pages


func _layout_message_banner(sizing_pages: Array[String]) -> void:
	MenuStack.apply_ui_font_to_label(_banner_label, banner_font_size, false, true)
	if _banner_hint != null:
		_banner_hint.add_theme_color_override("font_color", MenuStack.dialogue_hint_color)
	var vp_size := get_viewport().get_visible_rect().size
	var inner_w := maxf(32.0, vp_size.x - BANNER_PAD_X * 2.0)
	var metrics := _get_banner_metrics()
	var line_sp := int(metrics["line_sp"])
	var line_h := float(metrics["line_h"])
	var max_needed_h := 0.0
	for pg in sizing_pages:
		var raw_lines := maxi(1, pg.split("\n").size())
		var measured := MenuStack._measure_text_size(_banner_label, pg, banner_text_align, inner_w, banner_font_size)
		var est_lines := maxi(raw_lines, int(ceil(measured.y / maxf(1.0, line_h))))
		var needed_h := maxf(measured.y, float(est_lines) * line_h) + float(maxi(0, est_lines - 1)) * float(line_sp) + 2.0
		max_needed_h = maxf(max_needed_h, needed_h)

	var fade_px := clampf(banner_edge_fade_px, 0.0, floorf(vp_size.y * 0.25))
	var core_h := clampf(maxf(roundf(vp_size.y * banner_height_ratio), ceilf(max_needed_h + BANNER_PAD_Y * 2.0)), 24.0, maxf(24.0, vp_size.y - fade_px * 2.0))
	var total_h := minf(vp_size.y, core_h + fade_px * 2.0)

	_banner_panel.position = Vector2(0.0, roundf((vp_size.y - total_h) * 0.5))
	_banner_panel.size = Vector2(vp_size.x, total_h)
	_update_banner_gradient(total_h, fade_px)
	if _banner_bg != null:
		_banner_bg.position = Vector2.ZERO
		_banner_bg.size = Vector2(vp_size.x, total_h)

	_banner_label.position = Vector2(BANNER_PAD_X, fade_px + BANNER_PAD_Y)
	_banner_label.size = Vector2(inner_w, maxf(16.0, core_h - BANNER_PAD_Y * 2.0))
	if _banner_vbox != null:
		_banner_vbox.position = _banner_label.position
		_banner_vbox.size = _banner_label.size
	if _banner_hint != null:
		_banner_hint.position = Vector2(vp_size.x - BANNER_PAD_X - 10.0, fade_px + core_h - 12.0)
		_banner_hint.size = Vector2(10.0, 10.0)


func compute_spotlight_apex_y(cy: float) -> float:
	# RPG3.EXE 0x80069984..0x800699a8: apex_psx = min(0, cy_psx - 180) with visible top at y=8.
	# In Godot viewport coordinates (y_vp = y_psx - 8), apex_y = min(-8.0, cy - 180.0).
	return minf(-8.0, cy - 180.0)


func is_message_banner_open() -> bool:
	return _banner_panel != null and _banner_panel.visible and not _banner_closing


func show_message_banner(text: String, show_continue_hint: bool = false, sizing_pages: Array[String] = [], page_idx: int = -1) -> void:
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_closing = false
	var page_data := _resolve_banner_page_data(text, page_idx)
	var page_text := String(page_data.get("text", ""))
	var page_lines: Array = page_data.get("lines", [])
	var pages_for_layout: Array[String] = []
	if not sizing_pages.is_empty():
		pages_for_layout = sizing_pages
	else:
		pages_for_layout.append(page_text)
	_layout_message_banner(pages_for_layout)
	_banner_label.text = page_text
	_populate_banner_lines(page_lines)
	_banner_show_hint = show_continue_hint and MenuStack.show_dialogue_continue_arrow
	_banner_panel.visible = true
	_banner_panel.modulate.a = 1.0

	if DisplayServer.get_name() == "headless" or not is_inside_tree() or (banner_open_sec <= 0.001 and banner_text_fade_in_sec <= 0.001):
		_banner_fading_in = false
		if _banner_bg != null:
			_banner_bg.modulate.a = 1.0
		_banner_label.modulate.a = 1.0
		if _banner_vbox != null:
			_banner_vbox.modulate.a = 1.0
		if _banner_hint != null:
			_banner_hint.visible = _banner_show_hint
			_banner_hint.modulate.a = 1.0
		return

	if _banner_bg != null:
		_banner_bg.modulate.a = 0.0
	_banner_label.modulate.a = 0.0
	if _banner_vbox != null:
		_banner_vbox.modulate.a = 0.0
	if _banner_hint != null:
		_banner_hint.visible = false
		_banner_hint.modulate.a = 0.0
	_banner_fading_in = true
	_banner_tween = create_tween().set_parallel(true)
	if _banner_bg != null:
		_banner_tween.tween_property(_banner_bg, "modulate:a", 1.0, maxf(0.01, banner_open_sec))
	_banner_tween.tween_property(_banner_label, "modulate:a", 1.0, maxf(0.01, banner_text_fade_in_sec))
	if _banner_vbox != null:
		_banner_tween.tween_property(_banner_vbox, "modulate:a", 1.0, maxf(0.01, banner_text_fade_in_sec))
	_banner_tween.finished.connect(_on_banner_fade_in_finished, CONNECT_ONE_SHOT)


func transition_message_banner(text: String, show_continue_hint: bool = false, sizing_pages: Array[String] = [], page_idx: int = -1) -> void:
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_closing = false
	var page_data := _resolve_banner_page_data(text, page_idx)
	var page_text := String(page_data.get("text", ""))
	var page_lines: Array = page_data.get("lines", [])
	var pages_for_layout: Array[String] = []
	if not sizing_pages.is_empty():
		pages_for_layout = sizing_pages
	else:
		pages_for_layout.append(page_text)
	_layout_message_banner(pages_for_layout)
	_banner_label.text = page_text
	_populate_banner_lines(page_lines)
	_banner_show_hint = show_continue_hint and MenuStack.show_dialogue_continue_arrow
	_banner_panel.visible = true
	_banner_panel.modulate.a = 1.0
	if _banner_bg != null:
		_banner_bg.modulate.a = 1.0

	if DisplayServer.get_name() == "headless" or not is_inside_tree() or banner_text_fade_in_sec <= 0.001:
		_banner_fading_in = false
		_banner_label.modulate.a = 1.0
		if _banner_vbox != null:
			_banner_vbox.modulate.a = 1.0
		if _banner_hint != null:
			_banner_hint.visible = _banner_show_hint
			_banner_hint.modulate.a = 1.0
		return

	_banner_label.modulate.a = 0.0
	if _banner_vbox != null:
		_banner_vbox.modulate.a = 0.0
	if _banner_hint != null:
		_banner_hint.visible = false
		_banner_hint.modulate.a = 0.0
	_banner_fading_in = true
	_banner_tween = create_tween().set_parallel(true)
	_banner_tween.tween_property(_banner_label, "modulate:a", 1.0, maxf(0.01, banner_text_fade_in_sec))
	if _banner_vbox != null:
		_banner_tween.tween_property(_banner_vbox, "modulate:a", 1.0, maxf(0.01, banner_text_fade_in_sec))
	_banner_tween.finished.connect(_on_banner_fade_in_finished, CONNECT_ONE_SHOT)


func set_message_banner_page(text: String, show_continue_hint: bool = false, page_idx: int = -1) -> void:
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_closing = false
	if _banner_bg != null:
		_banner_bg.modulate.a = 1.0
	var page_data := _resolve_banner_page_data(text, page_idx)
	var page_text := String(page_data.get("text", ""))
	var page_lines: Array = page_data.get("lines", [])
	_banner_label.text = page_text
	_populate_banner_lines(page_lines)
	_banner_show_hint = show_continue_hint and MenuStack.show_dialogue_continue_arrow
	_banner_panel.visible = true
	_banner_panel.modulate.a = 1.0

	if DisplayServer.get_name() == "headless" or not is_inside_tree() or banner_text_fade_in_sec <= 0.001:
		_banner_fading_in = false
		_banner_label.modulate.a = 1.0
		if _banner_vbox != null:
			_banner_vbox.modulate.a = 1.0
		if _banner_hint != null:
			_banner_hint.visible = _banner_show_hint
			_banner_hint.modulate.a = 1.0
		return

	_banner_label.modulate.a = 0.0
	if _banner_vbox != null:
		_banner_vbox.modulate.a = 0.0
	if _banner_hint != null:
		_banner_hint.visible = false
		_banner_hint.modulate.a = 0.0
	_banner_fading_in = true
	_banner_tween = create_tween().set_parallel(true)
	_banner_tween.tween_property(_banner_label, "modulate:a", 1.0, maxf(0.01, banner_text_fade_in_sec))
	if _banner_vbox != null:
		_banner_tween.tween_property(_banner_vbox, "modulate:a", 1.0, maxf(0.01, banner_text_fade_in_sec))
	_banner_tween.finished.connect(_on_banner_fade_in_finished, CONNECT_ONE_SHOT)


func fade_out_message_banner_text() -> void:
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_fading_in = false
	if DisplayServer.get_name() == "headless" or not is_inside_tree() or banner_text_fade_out_sec <= 0.001:
		_banner_label.modulate.a = 0.0
		if _banner_vbox != null:
			_banner_vbox.modulate.a = 0.0
		if _banner_hint != null:
			_banner_hint.modulate.a = 0.0
			_banner_hint.visible = false
		return
	_banner_tween = create_tween().set_parallel(true)
	_banner_tween.tween_property(_banner_label, "modulate:a", 0.0, maxf(0.01, banner_text_fade_out_sec))
	if _banner_vbox != null:
		_banner_tween.tween_property(_banner_vbox, "modulate:a", 0.0, maxf(0.01, banner_text_fade_out_sec))
	if _banner_hint != null and _banner_hint.visible:
		_banner_tween.tween_property(_banner_hint, "modulate:a", 0.0, maxf(0.01, banner_text_fade_out_sec))
	await _banner_tween.finished
	if _banner_hint != null:
		_banner_hint.visible = false


func _on_banner_fade_in_finished() -> void:
	_banner_fading_in = false
	if _banner_hint != null and _banner_show_hint:
		_banner_hint.visible = true
		_banner_hint.modulate.a = 1.0


func is_banner_fading_in() -> bool:
	return _banner_fading_in


func finish_banner_fade_in() -> bool:
	if not _banner_fading_in:
		return false
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_fading_in = false
	_banner_panel.modulate.a = 1.0
	if _banner_bg != null:
		_banner_bg.modulate.a = 1.0
	_banner_label.modulate.a = 1.0
	if _banner_vbox != null:
		_banner_vbox.modulate.a = 1.0
	if _banner_hint != null:
		_banner_hint.visible = _banner_show_hint
		_banner_hint.modulate.a = 1.0
	return true


func hide_message_banner_immediate() -> void:
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = null
	_banner_fading_in = false
	_banner_closing = false
	var was_visible := _banner_panel != null and _banner_panel.visible
	if _banner_panel != null:
		_banner_panel.visible = false
	if _banner_bg != null:
		_banner_bg.modulate.a = 0.0
	if _banner_label != null:
		_banner_label.modulate.a = 0.0
	if _banner_vbox != null:
		_banner_vbox.modulate.a = 0.0
	if _banner_hint != null:
		_banner_hint.visible = false
		_banner_hint.modulate.a = 0.0
	if was_visible:
		banner_closed.emit()


func hide_message_banner() -> void:
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_fading_in = false
	if _banner_panel == null or not _banner_panel.visible:
		_banner_closing = false
		return
	if DisplayServer.get_name() == "headless" or not is_inside_tree() or (banner_close_sec <= 0.001 and banner_text_fade_out_sec <= 0.001):
		hide_message_banner_immediate()
		return
	_banner_closing = true
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_banner_label, "modulate:a", 0.0, maxf(0.01, banner_text_fade_out_sec))
	if _banner_vbox != null:
		tw.tween_property(_banner_vbox, "modulate:a", 0.0, maxf(0.01, banner_text_fade_out_sec))
	if _banner_hint != null and _banner_hint.visible:
		tw.tween_property(_banner_hint, "modulate:a", 0.0, maxf(0.01, banner_text_fade_out_sec))
	if _banner_bg != null:
		tw.tween_property(_banner_bg, "modulate:a", 0.0, maxf(0.01, banner_close_sec))
	_banner_tween = tw
	await tw.finished
	if _banner_tween != tw:
		return
	_banner_tween = null
	_banner_closing = false
	_banner_panel.visible = false
	if _banner_hint != null:
		_banner_hint.visible = false
	banner_closed.emit()


func _tween_overlay_color(rect: ColorRect, target: Color, dur: float) -> void:
	if rect != null:
		rect.visible = (rect.color.a > 0.001 or target.a > 0.001)
	if use_ps1_stepped_fade and ps1_fade_steps > 1:
		var start := rect.color
		var step_dt := dur / float(ps1_fade_steps)
		for idx in range(1, ps1_fade_steps + 1):
			rect.color = start.lerp(target, float(idx) / float(ps1_fade_steps))
			await get_tree().create_timer(step_dt).timeout
		_sync_rect_visibility(rect)
		return
	var tw := create_tween()
	tw.tween_property(rect, "color", target, dur)
	await tw.finished
	_sync_rect_visibility(rect)
