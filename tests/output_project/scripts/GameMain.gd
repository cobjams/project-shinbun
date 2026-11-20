class_name GameMain
extends Node2D
## Thin scene-tree coordinator for transcoded Project Shinbun Godot 4 projects.
## Instantiates Map_*.tscn scenes into MapContainer and delegates gameplay, UI,
## audio, screen effects, and party movement to /runtime/autoloads/.

static var instance: GameMain = null

var map_container: Node2D
var actor_container: Node2D
var player_leader: Node2D
var camera: Camera2D
var current_map_node: Node2D = null
var title_layer: CanvasLayer
var _title_menu_lbl: Label
var _title_cursor: int = 0
var on_title: bool = true
var _last_step_ms: int = 0

func _ready() -> void:
	GameMain.instance = self
	GameRegistry.load_system_database("res://resources/system_database.tres")
	AudioDirector.load_audio_manifest("res://audio/manifest.json")
	_build_scene_tree()
	PartyCaterpillar.bind_actors(player_leader, actor_container)
	_build_title_ui()
	return_to_title()

func _build_scene_tree() -> void:
	map_container = Node2D.new()
	map_container.name = "MapContainer"
	add_child(map_container)
	actor_container = Node2D.new()
	actor_container.name = "ActorContainer"
	add_child(actor_container)
	player_leader = Node2D.new()
	player_leader.name = "PlayerLeader"
	player_leader.z_index = 2
	add_child(player_leader)

	var lspr := Sprite2D.new()
	lspr.name = "LeaderSprite"
	lspr.centered = false
	lspr.offset = Vector2(0.0, -8.0)
	player_leader.add_child(lspr)

	var area := Area2D.new()
	area.name = "PlayerArea"
	area.collision_layer = 1
	area.collision_mask = 2
	area.add_to_group("player_hitbox")
	player_leader.add_child(area)
	var shape_node := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(24.0, 24.0)
	shape_node.shape = rect
	shape_node.position = Vector2(12.0, 12.0)
	area.add_child(shape_node)

	camera = Camera2D.new()
	camera.name = "GameCamera"
	camera.zoom = Vector2(2.0, 2.0)
	camera.position = Vector2(12.0, 12.0)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	camera.enabled = true
	player_leader.add_child(camera)

func _build_title_ui() -> void:
	title_layer = CanvasLayer.new()
	title_layer.name = "TitleScreen"
	title_layer.layer = 30
	add_child(title_layer)

	var bg_black := ColorRect.new()
	bg_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_black.color = Color.BLACK
	title_layer.add_child(bg_black)

	var te := GameRegistry.title_edit
	var bg_path := "res://assets/backgrounds/background_00_custom_title.png"
	if not ResourceLoader.exists(bg_path):
		bg_path = "res://assets/backgrounds/background_%02d.png" % clampi(int(te.get("bg_id", 1)), 1, 10)
	if ResourceLoader.exists(bg_path):
		var tex := ResourceLoader.load(bg_path)
		if tex is Texture2D:
			var bg_tex := TextureRect.new()
			bg_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
			bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			bg_tex.texture = tex as Texture2D
			title_layer.add_child(bg_tex)

	var title_text := String(te.get("title_text", GameRegistry.game_title))
	if bool(te.get("text_enabled", true)) and not title_text.is_empty():
		var t_lbl := Label.new()
		t_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
		t_lbl.offset_top = 260.0
		t_lbl.offset_left = -400.0
		t_lbl.offset_right = 400.0
		t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t_lbl.text = title_text
		t_lbl.add_theme_font_size_override("font_size", 42)
		t_lbl.add_theme_color_override("font_color", Color(0.97, 0.82, 0.28))
		t_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		t_lbl.add_theme_constant_override("outline_size", 6)
		title_layer.add_child(t_lbl)

	_title_menu_lbl = Label.new()
	_title_menu_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_title_menu_lbl.offset_top = -150.0
	_title_menu_lbl.offset_bottom = -32.0
	_title_menu_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_menu_lbl.add_theme_font_size_override("font_size", 24)
	_title_menu_lbl.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	_title_menu_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	_title_menu_lbl.add_theme_constant_override("outline_size", 4)
	title_layer.add_child(_title_menu_lbl)

func _refresh_title_menu() -> void:
	if _title_menu_lbl == null:
		return
	var new_pre := "▶ " if _title_cursor == 0 else "   "
	var load_pre := "▶ " if _title_cursor == 1 else "   "
	var load_txt := "%sLoad Game" % load_pre if GameRegistry.has_save_game(0) else "%sLoad Game (Empty)" % load_pre
	_title_menu_lbl.text = "%sNew Game     |     %s" % [new_pre, load_txt]

func return_to_title() -> void:
	on_title = true
	if current_map_node != null:
		map_container.remove_child(current_map_node)
		current_map_node.queue_free()
		current_map_node = null
	EventDirector.bind_map(null)
	player_leader.visible = false
	actor_container.visible = false
	title_layer.visible = true
	_title_cursor = 0
	_refresh_title_menu()
	AudioDirector.play_bgm(int(GameRegistry.title_edit.get("bgm_id", 0)))

func start_new_game() -> void:
	GameRegistry.reset_for_new_game()
	PartyCaterpillar.set_hero_visible(true)
	var su := GameRegistry.startup
	await load_map_scene(int(su.get("map_id", 1)), Vector2i(int(su.get("x", 0)), int(su.get("y", 0))), 0, int(su.get("facing", 2)), true)

func load_saved_game(slot: int = 0) -> void:
	var loaded := GameRegistry.load_game(slot)
	if loaded.is_empty():
		return
	PartyCaterpillar.set_hero_visible(bool(loaded.get("hero_visible", true)))
	await load_map_scene(int(loaded.get("map_id", 1)), loaded.get("tile", Vector2i.ZERO), 0, int(loaded.get("facing", 2)), false)

static func change_map(map_id: int, spawn_tile: Vector2i, transition: int = 0, facing: int = -1, run_intro: bool = true) -> void:
	if instance != null:
		await instance.load_map_scene(map_id, spawn_tile, transition, facing, run_intro)

func load_map_scene(map_id: int, spawn_tile: Vector2i, transition: int = 0, facing: int = -1, run_intro: bool = true) -> void:
	var scene_path := GameRegistry.get_map_scene_path(map_id)
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return
	var packed := ResourceLoader.load(scene_path)
	if not (packed is PackedScene):
		return
	var had_map := current_map_node != null
	on_title = false
	title_layer.visible = false
	player_leader.visible = true
	actor_container.visible = true
	if had_map and transition >= 0:
		await ScreenFX.fade_to_black(0.18)
	if current_map_node != null:
		map_container.remove_child(current_map_node)
		current_map_node.queue_free()
		current_map_node = null
	current_map_node = (packed as PackedScene).instantiate() as Node2D
	if current_map_node == null:
		return
	map_container.add_child(current_map_node)
	GameRegistry.current_map_id = map_id

	var mw := maxi(1, int(current_map_node.get("map_width")))
	var mh := maxi(1, int(current_map_node.get("map_height")))
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = mw * PartyCaterpillar.tile_size
	camera.limit_bottom = mh * PartyCaterpillar.tile_size

	var clamped := Vector2i(clampi(spawn_tile.x, 0, mw - 1), clampi(spawn_tile.y, 0, mh - 1))
	PartyCaterpillar.reset_trail(clamped, facing if (facing >= 0 and facing <= 3) else PartyCaterpillar.leader_facing)
	camera.reset_smoothing()
	EventDirector.bind_map(current_map_node)
	var map_bgm := int(current_map_node.get("bgm_id"))
	if map_bgm > 0:
		AudioDirector.play_bgm(map_bgm)
	if had_map and transition >= 0:
		await ScreenFX.restore_screen(0.18)
	if run_intro:
		await EventDirector.run_map_intro(current_map_node)

func _unhandled_input(event: InputEvent) -> void:
	if MenuStack.has_active_menu() or EventDirector.is_busy():
		return
	if on_title:
		if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down"):
			_title_cursor = 1 - _title_cursor
			AudioDirector.play_sfx(2, 10)
			_refresh_title_menu()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
			AudioDirector.play_sfx(1, 10)
			if _title_cursor == 1 and GameRegistry.has_save_game(0):
				load_saved_game(0)
			else:
				start_new_game()
			get_viewport().set_input_as_handled()
		return
	if current_map_node == null or PartyCaterpillar.is_stepping:
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M):
		MenuStack.open_pause_menu()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		EventDirector.trigger_check_at(PartyCaterpillar.leader_tile, PartyCaterpillar.leader_facing)
		get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	if on_title or current_map_node == null or EventDirector.is_busy() or MenuStack.has_active_menu() or PartyCaterpillar.is_stepping:
		return
	var now_ms := Time.get_ticks_msec()
	if now_ms - _last_step_ms < PartyCaterpillar.hero_repeat_interval_ms:
		return
	var hdir := -1
	if Input.is_action_pressed("ui_up"): hdir = 0
	elif Input.is_action_pressed("ui_right"): hdir = 1
	elif Input.is_action_pressed("ui_down"): hdir = 2
	elif Input.is_action_pressed("ui_left"): hdir = 3
	if hdir >= 0:
		_last_step_ms = now_ms
		_try_step(hdir)

func _try_step(move_dir: int) -> void:
	PartyCaterpillar.set_leader_facing(move_dir)
	var next_tile := PartyCaterpillar.leader_tile + PartyCaterpillar.PS1_DIRS[move_dir & 3]
	if EventDirector.check_blocking_touch_at(next_tile, move_dir):
		return
	if not EventDirector.is_tile_passable(next_tile):
		return
	await PartyCaterpillar.step_direction(move_dir)
	GameRegistry.step_count += 1
	if GameRegistry.encounters_enabled and GameRegistry.current_map_id >= 3 and GameRegistry.step_count % 18 == 0 and current_map_node != null:
		var ez: Variant = current_map_node.get("encounter_zone")
		if typeof(ez) == TYPE_DICTIONARY and not ez.get("monster_ids", []).is_empty():
			var mids: Array = ez["monster_ids"]
			var mid := int(mids[randi() % mids.size()])
			await MenuStack.run_battle([mid], int(ez.get("battle_bg_id", 2)), false)
