extends Node2D
## Generated PS1 RPG Maker map script for Map 16: Over Gates

@export var map_id: int = 16
@export var map_name: String = "Over Gates"
@export var map_width: int = 40
@export var map_height: int = 40
@export var bgm_id: int = 5
@export var tileset_atlas: String = "tileset_rec_241.png"
@export var encounter_zone: Dictionary = {"sys_index": 15, "map_name": "Over Gates", "rate": 11, "battle_bg_id": 5, "monster_ids": [7, 24, 25, 41, 5, 1, 4, 22, 29], "monster_names": ["Blue Polyrex", "The 'SMELL\"", "The 'NOISE\"", "H.T. Gnome", "I'm VINEMAN!", "Mold", "P-3 Box", "Golden Bat", "Brute NSKer"], "raw": [11, 5, 34, 3, 7, 24, 25, 41, 0, 0, 0, 0, 0, 5, 7, 49, 1, 4, 22, 29, 0, 0, 0, 0, 0, 0, 5, 17, 41, 1, 15, 41, 25, 7, 0, 0, 0, 0, 0, 5, 26, 2, 39, 15, 4, 6, 19, 25, 7, 27, 0, 0, 0, 0, 3, 35, 12, 1]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 164}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [], "func_name": "run_intro_p1"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 20, "y": 22, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p0"}]}, {"event_index": 1, "event_id": 1, "x": 19, "y": 15, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p0"}]}, {"event_index": 2, "event_id": 2, "x": 20, "y": 15, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p0"}]}, {"event_index": 3, "event_id": 3, "x": 21, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 99, "sprite_file": "obj_63_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p0"}]}, {"event_index": 4, "event_id": 4, "x": 19, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 99, "sprite_file": "obj_63_p2.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_004_p0"}]}, {"event_index": 5, "event_id": 5, "x": 20, "y": 20, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 0, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 28}], "func_name": "run_event_005_id_005_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_005_p1"}]}, {"event_index": 6, "event_id": 6, "x": 20, "y": 16, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 2, "move_type": 4, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 29}], "func_name": "run_event_006_id_006_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_006_p1"}]}]

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func get_event_defs() -> Array:
	return EVENT_DEFS

func run_intro() -> void:
	for pg in INTRO_DEFS:
		if EventDirector.eval_page_conditions(pg):
			var fname := String(pg.get("func_name", ""))
			if fname != "" and has_method(fname):
				await call(fname)
			return

func run_intro_p0() -> void:
	ScreenFX.set_screen_tint(1, 128, 128, 96)

func run_intro_p1() -> void:
	ScreenFX.set_screen_tint(1, 128, 128, 96)
	await EventDirector.call_map_event(0, 1)

func run_event_000_id_000_p0() -> void:
	await PartyCaterpillar.move_party_to(Vector2i(20, 20))
	await ScreenFX.play_screen_effect(4, 12, 4, 0)
	GameRegistry.set_party_by_ids([1, 2, 3, 4])
	GameRegistry.set_leader(1)
	PartyCaterpillar.set_hero_gfx(1, 69, 0)
	await ScreenFX.wait_psx_frames(2)
	await PartyCaterpillar.move_party_to(Vector2i(20, 19))
	await ScreenFX.play_screen_effect(4, 12, 4, 0)
	PartyCaterpillar.set_hero_gfx(2, 70, 0)
	await ScreenFX.wait_psx_frames(2)
	await PartyCaterpillar.move_party_to(Vector2i(20, 18))
	await ScreenFX.play_screen_effect(4, 12, 4, 0)
	PartyCaterpillar.set_hero_gfx(3, 74, 0)
	await ScreenFX.wait_psx_frames(2)
	await PartyCaterpillar.move_party_to(Vector2i(20, 17))
	await ScreenFX.play_screen_effect(4, 12, 4, 0)
	PartyCaterpillar.set_hero_gfx(4, 75, 0)
	await ScreenFX.wait_psx_frames(2)
	await PartyCaterpillar.move_party_to(Vector2i(20, 16))
	await EventDirector.call_map_event(5, 1)

func run_event_001_id_001_p0() -> void:
	await EventDirector.call_map_event(2, 1)

func run_event_002_id_002_p0() -> void:
	AudioDirector.play_sfx(63, 7)
	GameRegistry.set_switch(164, true)
	GameRegistry.set_switch_range(28, 29, false)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await GameMain.change_map(17, Vector2i(13, 38), 0)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_004_id_004_p0() -> void:
	pass

func run_event_005_id_005_p0() -> void:
	pass

func run_event_005_id_005_p1() -> void:
	await ScreenFX.play_screen_effect(4, 12, 4, 1)
	GameRegistry.set_switch(28, true)
	await EventDirector.call_map_event(5, 2)

func run_event_006_id_006_p0() -> void:
	pass

func run_event_006_id_006_p1() -> void:
	pass
