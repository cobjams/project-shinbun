extends CanvasLayer
## PS1 RPG Maker ScreenFX autoload.
## Replicates PSX fade curves, screen tinting, flashes, camera shake,
## frame-accurate waits, weather/screen effects, and Message 2 banners via Tween/await.

signal fade_completed()
signal flash_completed()
signal shake_completed()
signal banner_closed()

@export_group("PS1 Timing & Curves")
@export var frame_duration_sec: float = 0.1
@export var default_fade_sec: float = 0.25
@export var banner_height_ratio: float = 0.33
@export var banner_close_sec: float = 0.24
@export var use_ps1_stepped_fade: bool = true
@export var ps1_fade_steps: int = 8

var _tint_rect: ColorRect
var _flash_rect: ColorRect
var _fx_sprite: TextureRect
var _banner_panel: ColorRect
var _banner_label: Label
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

	_fx_sprite = TextureRect.new()
	_fx_sprite.name = "ScreenEffectOverlay"
	_fx_sprite.visible = false
	_fx_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(_fx_sprite)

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
	_banner_label.add_theme_font_size_override("font_size", 28)
	_banner_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_banner_label.add_theme_constant_override("outline_size", 4)
	_banner_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_banner_panel.add_child(_banner_label)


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


func set_screen_tint(_mode: int, r_byte: int, g_byte: int, b_byte: int) -> void:
	_current_tint = _resolve_psx_tint_color(r_byte, g_byte, b_byte)
	_tint_rect.color = _current_tint
	fade_completed.emit()


func fade_screen_tint(speed: int, r_byte: int, g_byte: int, b_byte: int) -> void:
	var dur := clampf(float(maxi(1, speed)) * 0.09, 0.25, 1.40)
	_current_tint = _resolve_psx_tint_color(r_byte, g_byte, b_byte)
	await _tween_overlay_color(_tint_rect, _current_tint, dur)
	fade_completed.emit()


func flash_screen(flash_color: Color = Color.WHITE, duration_sec: float = 0.2) -> void:
	_flash_rect.color = Color(flash_color.r, flash_color.g, flash_color.b, 0.85)
	var tw := create_tween()
	tw.tween_property(_flash_rect, "color:a", 0.0, maxf(0.02, duration_sec))
	await tw.finished
	flash_completed.emit()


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


func play_screen_effect(sub: int, sfx_id: int = 0, _target: int = 0, _target2: int = 0) -> void:
	if sfx_id > 0:
		AudioDirector.play_sfx(sfx_id, 10)
	var fx_path := "res://assets/effects/event_fx_%02d.png" % clampi(sub, 0, 17)
	var tex := GameRegistry.load_texture(fx_path)
	if tex != null:
		var vp_size := get_viewport().get_visible_rect().size
		_fx_sprite.texture = tex
		_fx_sprite.size = Vector2(96.0, 96.0)
		_fx_sprite.position = (vp_size - _fx_sprite.size) * 0.5
		_fx_sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
		_fx_sprite.visible = true
		var tw := create_tween()
		tw.tween_property(_fx_sprite, "modulate:a", 0.0, 0.45)
		await tw.finished
		_fx_sprite.visible = false
		return
	await get_tree().create_timer(0.25).timeout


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
