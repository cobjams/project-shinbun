extends Node2D
## Godot 4 Runtime Loader & Playable Port for Project Shinbun ("- W A R R I O R -")
## Loads extracted JSON databases (`res://data/system.json`, `res://data/maps/map_XX_*.json`)
## and renders Layer 1, Layer 2, Event Sprites, and Party movement at 24x24 pixel tile scale.

var system_data: Dictionary = {}
var current_map: Dictionary = {}
var current_map_id: int = 1
var player_pos: Vector2i = Vector2i(18, 25)
var switches: Dictionary = {}
var inventory: Dictionary = {1: 1}
var atlas_tex: Texture2D = null
var sprite_cache: Dictionary = {}
var dialogue_text: String = ""

func _ready() -> void:
	var f := FileAccess.open("res://data/system.json", FileAccess.READ)
	if f:
		system_data = JSON.parse_string(f.get_as_text())
	load_map(1, Vector2i(18, 25))

func load_map(map_id: int, spawn: Vector2i) -> void:
	for m in system_data.get("map_directory", []):
		if int(m["map_id"]) == map_id:
			var mf := FileAccess.open("res://data/maps/" + m["json_file"], FileAccess.READ)
			if mf:
				current_map = JSON.parse_string(mf.get_as_text())
				current_map_id = map_id
				player_pos = spawn
				atlas_tex = load("res://assets/tilesets/" + current_map["tileset_atlas"])
				queue_redraw()
			return

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		if dialogue_text != "":
			dialogue_text = ""
			queue_redraw()
			return
		_interact()
	var dir := Vector2i.ZERO
	if event.is_action_pressed("ui_up"): dir = Vector2i(0, -1)
	elif event.is_action_pressed("ui_down"): dir = Vector2i(0, 1)
	elif event.is_action_pressed("ui_left"): dir = Vector2i(-1, 0)
	elif event.is_action_pressed("ui_right"): dir = Vector2i(1, 0)
	if dir != Vector2i.ZERO and dialogue_text == "":
		var next_pos := player_pos + dir
		if next_pos.x >= 0 and next_pos.y >= 0 and next_pos.x < int(current_map.get("width", 65)) and next_pos.y < int(current_map.get("height", 65)):
			player_pos = next_pos
			_check_step_event()
			queue_redraw()

func _check_step_event() -> void:
	for ev in current_map.get("events", []):
		if int(ev["x"]) == player_pos.x and int(ev["y"]) == player_pos.y:
			_run_event(ev)
			return

func _interact() -> void:
	for ev in current_map.get("events", []):
		if abs(int(ev["x"]) - player_pos.x) <= 1 and abs(int(ev["y"]) - player_pos.y) <= 1:
			_run_event(ev)
			return

func _run_event(ev: Dictionary) -> void:
	var pages: Array = ev.get("pages", [])
	if pages.is_empty(): return
	var pg: Dictionary = pages[pages.size() - 1]
	var dlgs: Array = pg.get("dialogues", [])
	if not dlgs.is_empty():
		dialogue_text = String(dlgs[0])
	for cmd in pg.get("commands", []):
		if cmd.get("op") == "TELEPORT":
			load_map(int(cmd["map_id"]), Vector2i(int(cmd["x"]), int(cmd["y"])))
			return
	queue_redraw()

func _draw() -> void:
	if current_map.is_empty() or atlas_tex == null:
		return
	var w := int(current_map["width"])
	var h := int(current_map["height"])
	var l1: Array = current_map["layer1"]
	var l2: Array = current_map["layer2"]
	for y in range(h):
		for x in range(w):
			var tid1 := int(l1[y][x])
			_draw_tile(tid1, Vector2(x * 24, y * 24))
			var tid2 := int(l2[y][x])
			if tid2 >= 0:
				_draw_tile(tid2, Vector2(x * 24, y * 24))
	# Draw player marker
	draw_rect(Rect2(player_pos.x * 24 + 2, player_pos.y * 24 + 2, 20, 20), Color.GOLD, false, 2.0)

func _draw_tile(tid: int, pos: Vector2) -> void:
	var sx := (tid % 10) * 24
	var sy := (tid / 10) * 24
	draw_texture_rect_region(atlas_tex, Rect2(pos, Vector2(24, 24)), Rect2(sx, sy, 24, 24))
