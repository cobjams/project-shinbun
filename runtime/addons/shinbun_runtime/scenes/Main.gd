extends Node2D
## Scene-tree host for Project Shinbun Godot 4 projects.
## Instantiates Map_*.tscn scenes into MapContainer and delegates gameplay, UI,
## audio, battles, screen effects, and party movement to shinbun_runtime autoloads.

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
var on_title: bool = true
var _last_step_ms: int = 0
var _last_bump_sfx_ms: int = 0


func _ready() -> void:
	MapDirector.register_host(self)
	GameRegistry.load_system_database("res://resources/system_database.tres")
	if not AudioDirector.apply_audio_config(GameRegistry.audio_config):
		AudioDirector.load_audio_manifest("res://audio/manifest.json")
	PartyCaterpillar.bind_actors(player_leader, actor_container)
	_setup_title_ui()
	return_to_title()


func _setup_title_ui() -> void:
	var te := GameRegistry.title_edit
	var tex := GameRegistry.load_texture("res://assets/backgrounds/background_00_custom_title.png")
	if tex == null:
		var fallback_path := "res://assets/backgrounds/background_%02d.png" % clampi(int(te.get("bg_id", 1)), 1, 10)
		tex = GameRegistry.load_texture(fallback_path)
	if tex != null and _title_bg_tex != null:
		_title_bg_tex.texture = tex

	var title_text := String(te.get("title_text", GameRegistry.game_title))
	if _title_lbl != null:
		if bool(te.get("text_enabled", true)) and not title_text.is_empty():
			_title_lbl.visible = true
			_title_lbl.text = title_text
			var top_y := 260.0
			match int(te.get("place", 1)):
				0:
					top_y = 84.0
				1:
					top_y = 260.0
				2:
					top_y = 460.0
			_title_lbl.offset_top = top_y
			_title_lbl.offset_bottom = top_y + 64.0
			var title_col := Color(0.97, 0.82, 0.28, 1.0)
			match int(te.get("color", 0)):
				1:
					title_col = Color(0.86, 0.90, 0.96, 1.0)
				2:
					title_col = Color(0.38, 0.68, 1.0, 1.0)
			_title_lbl.add_theme_color_override("font_color", title_col)
		else:
			_title_lbl.visible = false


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
	EventDirector.reset_runtime_state()
	PartyCaterpillar.is_stepping = false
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
	PartyCaterpillar.set_hero_visible(bool(loaded.get("hero_visible", true)))
	await load_map_scene(
		int(loaded.get("map_id", 1)),
		loaded.get("tile", Vector2i.ZERO),
		0,
		int(loaded.get("facing", 2)),
		false
	)


func load_map_scene(
	map_id: int,
	spawn_tile: Vector2i,
	transition: int = 0,
	facing: int = -1,
	run_intro: bool = true
) -> void:
	var scene_path := GameRegistry.get_map_scene_path(map_id)
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return
	var packed := ResourceLoader.load(scene_path)
	if not (packed is PackedScene):
		return
	var old_map := current_map_node
	var had_map := old_map != null
	on_title = false
	title_layer.visible = false
	player_leader.visible = true
	actor_container.visible = true
	if had_map and transition >= 0:
		await ScreenFX.fade_to_black(0.18)
	if old_map != null and is_instance_valid(old_map):
		if old_map.get_parent() == map_container:
			map_container.remove_child(old_map)
		old_map.visible = false
		current_map_node = null
	current_map_node = (packed as PackedScene).instantiate() as Node2D
	if current_map_node == null:
		if old_map != null and is_instance_valid(old_map):
			old_map.call_deferred("queue_free")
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
	MapDirector.notify_map_changed(map_id, current_map_node)
	var map_bgm := int(current_map_node.get("bgm_id"))
	if map_bgm > 0:
		AudioDirector.play_bgm(map_bgm)
	if had_map and transition >= 0:
		await ScreenFX.restore_screen(0.18)
	if run_intro:
		await EventDirector.run_map_intro(current_map_node)
	# Defer freeing old_map until after map switch finishes so suspended event coroutines unwind safely.
	if old_map != null and is_instance_valid(old_map):
		old_map.call_deferred("queue_free")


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
		var col_sfx := int(GameRegistry.config.get("collision_sfx", 0))
		var now_ms := Time.get_ticks_msec()
		if col_sfx > 0 and now_ms - _last_bump_sfx_ms >= 320:
			_last_bump_sfx_ms = now_ms
			AudioDirector.play_sfx(col_sfx, 10)
		return
	await PartyCaterpillar.step_direction(move_dir)
	GameRegistry.step_count += 1
	# APPROXIMATION: RPG3/FIELD.EXE encounter step/RNG formula is not yet disassembled from MIPS.
	if GameRegistry.encounters_enabled and current_map_node != null:
		var ez: Variant = current_map_node.get("encounter_zone")
		if typeof(ez) == TYPE_DICTIONARY:
			var rate := int(ez.get("rate", 0))
			var mids: Array = ez.get("monster_ids", [])
			if rate > 0 and not mids.is_empty():
				var interval := maxi(8, 36 - mini(rate, 28))
				if GameRegistry.step_count % interval == 0:
					var mid := int(mids[randi() % mids.size()])
					await BattleSystem.run_battle([mid], int(ez.get("battle_bg_id", 1)), false)
