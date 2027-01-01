@tool
class_name ShinbunSpritePreviewHelper
extends RefCounted
## Shared editor-safe sprite preview resolver and canvas drawing helper.
## Contains no Editor* class references so it loads cleanly in headless/runtime builds.

const TILE_SIZE := 24.0
const CHAR_FRAME_W := 24.0
const CHAR_FRAME_H := 32.0
const CHAR_DEFAULT_COL := 1

static var _tex_cache: Dictionary = {}


static func clear_cache() -> void:
	_tex_cache.clear()


static func resolve_sprite_path(sprite_file: String) -> String:
	var trimmed := sprite_file.strip_edges()
	if trimmed.is_empty():
		return ""
	if trimmed.begins_with("res://") or trimmed.begins_with("user://"):
		return trimmed
	return "res://assets/sprites/" + trimmed


static func load_sprite_texture(sprite_file: String) -> Texture2D:
	var full_path := resolve_sprite_path(sprite_file)
	if full_path.is_empty():
		return null
	if _tex_cache.has(full_path):
		var cached := _tex_cache[full_path] as Texture2D
		if cached != null and cached.get_width() > 0 and cached.get_height() > 0:
			return cached
		_tex_cache.erase(full_path)
	if ResourceLoader.exists(full_path):
		var loaded := ResourceLoader.load(full_path) as Texture2D
		if loaded != null and loaded.get_width() > 0 and loaded.get_height() > 0:
			_tex_cache[full_path] = loaded
			return loaded
	if FileAccess.file_exists(full_path):
		var global_path := ProjectSettings.globalize_path(full_path)
		var img := Image.load_from_file(global_path)
		if img != null and not img.is_empty():
			var tex := ImageTexture.create_from_image(img)
			_tex_cache[full_path] = tex
			return tex
	return null


static func compute_char_src_rect_and_flip(initial_facing: int, frame_col: int = CHAR_DEFAULT_COL) -> Dictionary:
	var fc := posmod(frame_col, 3)
	var fdir := initial_facing & 3
	var sy := 0
	var flip := false
	match fdir:
		0:
			sy = 64
		1:
			sy = 32
			flip = true
		2:
			sy = 0
		3:
			sy = 32
	return {
		"src_rect": Rect2(float(fc) * CHAR_FRAME_W, float(sy), CHAR_FRAME_W, CHAR_FRAME_H),
		"flip_h": flip,
	}


static func resolve_preview_data(
	sprite_type: String,
	sprite_file: String,
	initial_facing: int = 2,
	sprite_id: int = 0,
	is_ghost: bool = false,
	texture_override: Texture2D = null
) -> Dictionary:
	var invalid := {
		"valid": false,
		"texture": null,
		"src_rect": Rect2(),
		"dest_rect": Rect2(),
		"flip_h": false,
		"modulate": Color.WHITE,
		"path": "",
		"sprite_type": sprite_type,
		"sprite_id": sprite_id,
	}
	if sprite_type == "none":
		return invalid
	if sprite_file.strip_edges().is_empty() and texture_override == null:
		return invalid
	var full_path := resolve_sprite_path(sprite_file)
	var tex: Texture2D = texture_override if texture_override != null else load_sprite_texture(sprite_file)
	if tex == null:
		invalid["path"] = full_path
		return invalid

	var mod := Color(1.0, 1.0, 1.0, 0.55) if is_ghost else Color.WHITE
	var tw := float(tex.get_width())
	var th := float(tex.get_height())
	var src_rect := Rect2(0.0, 0.0, tw, th)
	var dest_rect := Rect2(Vector2(0.0, -(th - TILE_SIZE)), Vector2(tw, th))
	var flip_h := false

	if sprite_type == "builtin_char" or sprite_type == "custom_char":
		var frame_info := compute_char_src_rect_and_flip(initial_facing, CHAR_DEFAULT_COL)
		var candidate := frame_info["src_rect"] as Rect2
		if tw >= candidate.end.x and th >= candidate.end.y:
			src_rect = candidate
		else:
			src_rect = Rect2(Vector2.ZERO, tex.get_size())
		flip_h = bool(frame_info["flip_h"])
		dest_rect = Rect2(Vector2(0.0, -8.0), Vector2(CHAR_FRAME_W, CHAR_FRAME_H))

	return {
		"valid": true,
		"texture": tex,
		"src_rect": src_rect,
		"dest_rect": dest_rect,
		"flip_h": flip_h,
		"modulate": mod,
		"path": full_path,
		"sprite_type": sprite_type,
		"sprite_id": sprite_id,
	}


static func make_inspector_texture(preview: Dictionary) -> Texture2D:
	if not bool(preview.get("valid", false)):
		return null
	var tex := preview.get("texture", null) as Texture2D
	if tex == null:
		return null
	var stype := String(preview.get("sprite_type", "none"))
	if stype == "builtin_char" or stype == "custom_char":
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = preview.get("src_rect", Rect2(Vector2.ZERO, tex.get_size())) as Rect2
		return at
	return tex


static func draw_preview_on_canvas(canvas: CanvasItem, preview: Dictionary) -> bool:
	if canvas == null or not bool(preview.get("valid", false)):
		return false
	var tex := preview.get("texture", null) as Texture2D
	if tex == null:
		return false
	var src_rect := preview.get("src_rect", Rect2(Vector2.ZERO, tex.get_size())) as Rect2
	var dest_rect := preview.get("dest_rect", Rect2(Vector2.ZERO, src_rect.size)) as Rect2
	var mod := preview.get("modulate", Color.WHITE) as Color
	var flip_h := bool(preview.get("flip_h", false))
	if flip_h:
		canvas.draw_set_transform(Vector2(dest_rect.position.x + dest_rect.size.x, dest_rect.position.y), 0.0, Vector2(-1.0, 1.0))
		canvas.draw_texture_rect_region(tex, Rect2(Vector2.ZERO, dest_rect.size), src_rect, mod)
		canvas.draw_set_transform(Vector2.ZERO)
	else:
		canvas.draw_texture_rect_region(tex, dest_rect, src_rect, mod)
	return true
