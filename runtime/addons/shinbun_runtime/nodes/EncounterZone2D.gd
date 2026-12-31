@tool
@icon("res://addons/shinbun_runtime/icons/encounter_zone.svg")
class_name EncounterZone2D
extends Node2D
## Visual map encounter zone node editable directly on Map_*.tscn scenes in the Godot Editor.

const _MonsterData := preload("res://addons/shinbun_runtime/resources/MonsterData.gd")

@export var enabled: bool = true:
	set(val):
		enabled = val
		queue_redraw()
@export var is_auto: bool = false:
	set(val):
		is_auto = val
		queue_redraw()
@export var tile_size: int = 24:
	set(val):
		tile_size = maxi(1, val)
		queue_redraw()
@export var zone_tiles: Vector2i = Vector2i(1, 1):
	set(val):
		zone_tiles = Vector2i(maxi(1, val.x), maxi(1, val.y))
		queue_redraw()
@export_range(0, 9) var prob_level: int = 0:
	set(val):
		prob_level = clampi(val, 0, 9)
		queue_redraw()
@export var battle_bgm_id: int = 0:
	set(val):
		battle_bgm_id = maxi(0, val)
		queue_redraw()
@export var monsters: Array[_MonsterData] = []:
	set(val):
		monsters = val
		queue_redraw()
@export var monster_ids: Array[int] = []:
	set(val):
		monster_ids = val
		queue_redraw()
@export var editor_fill_color: Color = Color(0.95, 0.28, 0.22, 0.20):
	set(val):
		editor_fill_color = val
		queue_redraw()
@export var editor_border_color: Color = Color(1.0, 0.45, 0.30, 0.85):
	set(val):
		editor_border_color = val
		queue_redraw()
@export_group("Editor")
@export var snap_to_grid_in_editor: bool = true

var _snapping_position: bool = false


static func snap_position_to_grid(pos: Vector2, step: Vector2i = Vector2i(24, 24)) -> Vector2:
	var sx := float(maxi(1, step.x))
	var sy := float(maxi(1, step.y))
	return Vector2(round(pos.x / sx) * sx, round(pos.y / sy) * sy)


func _ready() -> void:
	if Engine.is_editor_hint():
		z_index = 20
		set_notify_local_transform(true)
		queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED and Engine.is_editor_hint():
		if snap_to_grid_in_editor and not _snapping_position:
			var ts := maxi(1, tile_size)
			var snapped := snap_position_to_grid(position, Vector2i(ts, ts))
			if snapped != position:
				_snapping_position = true
				position = snapped
				_snapping_position = false


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var px_size := Vector2(float(zone_tiles.x * maxi(1, tile_size)), float(zone_tiles.y * maxi(1, tile_size)))
	var rect := Rect2(Vector2.ZERO, px_size)
	var active := enabled and prob_level > 0
	var fill := editor_fill_color if active else Color(0.50, 0.52, 0.56, 0.14)
	var border := editor_border_color if active else Color(0.65, 0.67, 0.72, 0.55)
	draw_rect(rect, fill, true)
	draw_rect(rect, border, false, 1.5)
	var font := ThemeDB.fallback_font
	if font != null:
		var count := get_resolved_monster_ids().size()
		var label := ("EZ [AUTO] Lv.%d (%d)" % [prob_level, count]) if is_auto else ("EZ Lv.%d BGM:%d (%d)" % [prob_level, battle_bgm_id, count])
		draw_string(font, Vector2(3.0, 12.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 9, Color(1.0, 1.0, 1.0, 0.92))


func get_origin_tile() -> Vector2i:
	var ts := float(maxi(1, tile_size))
	return Vector2i(int(floor(position.x / ts)), int(floor(position.y / ts)))


func contains_tile(tile_pos: Vector2i) -> bool:
	if not enabled:
		return false
	if is_auto:
		return true
	var origin := get_origin_tile()
	return (
		tile_pos.x >= origin.x
		and tile_pos.x < origin.x + zone_tiles.x
		and tile_pos.y >= origin.y
		and tile_pos.y < origin.y + zone_tiles.y
	)


func get_resolved_monster_ids() -> Array[int]:
	var from_res: Array[int] = []
	for m in monsters:
		if m != null:
			var mid := int(m.id)
			if mid > 0:
				from_res.append(mid)
	if not from_res.is_empty():
		return from_res
	var fallback: Array[int] = []
	for raw_id in monster_ids:
		var mid2 := int(raw_id)
		if mid2 > 0:
			fallback.append(mid2)
	return fallback
