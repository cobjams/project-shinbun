extends Node2D
## Generated PS1 RPG Maker map script for Map 01: NSK Entrance

@export var map_id: int = 1
@export var map_name: String = "NSK Entrance"
@export var map_width: int = 65
@export var map_height: int = 35
@export var bgm_id: int = 0
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 1, "map_name": "NSK Entrance", "rate": 12, "battle_bg_id": 0, "monster_ids": [2, 1], "monster_names": ["Zombie Plant", "Mold"], "raw": [0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 2, 2, 1, 2, 0, 0, 0, 0, 0, 0, 11, 3, 0, 2, 2, 5, 0, 0, 0, 0, 0, 0, 0, 11, 7, 2, 3, 3, 5, 2, 17, 39, 0, 0, 0, 0, 0, 0, 7, 10, 3, 9, 5, 39, 0, 0, 0, 0]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 285}], "func_name": "run_intro_p0"}, {"page_index": 1, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_intro_p1"}, {"page_index": 2, "conditions": [{"type": "switch_on", "switch_id": 178}], "func_name": "run_intro_p2"}, {"page_index": 3, "conditions": [{"type": "switch_on", "switch_id": 63}], "func_name": "run_intro_p3"}, {"page_index": 4, "conditions": [{"type": "switch_on", "switch_id": 67}], "func_name": "run_intro_p4"}, {"page_index": 5, "conditions": [], "func_name": "run_intro_p5"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 18, "y": 10, "is_treasure": false, "is_overlay": true, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 285}], "func_name": "run_event_000_id_000_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 203}], "func_name": "run_event_000_id_000_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 124, "sprite_file": "obj_7C.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p2"}]}, {"event_index": 1, "event_id": 2, "x": 12, "y": 2, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_002_p0"}]}, {"event_index": 2, "event_id": 3, "x": 55, "y": 61, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_003_p0"}]}, {"event_index": 3, "event_id": 4, "x": 14, "y": 17, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 50, "sprite_file": "obj_32_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 178}], "func_name": "run_event_003_id_004_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_004_p1"}]}, {"event_index": 4, "event_id": 5, "x": 21, "y": 9, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_004_id_005_p0"}]}, {"event_index": 5, "event_id": 6, "x": 0, "y": 10, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_005_id_006_p0"}]}, {"event_index": 6, "event_id": 24, "x": 18, "y": 26, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 67}], "func_name": "run_event_006_id_024_p0"}, {"page_index": 1, "sprite_type": "custom_char", "sprite_id": 69, "sprite_file": "char_custom_45_Tim.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_006_id_024_p1"}]}, {"event_index": 7, "event_id": 6, "x": 8, "y": 29, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 92}], "func_name": "run_event_007_id_006_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_007_id_006_p1"}]}, {"event_index": 8, "event_id": 72, "x": 0, "y": 11, "is_treasure": true, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 53}], "func_name": "run_event_008_id_072_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 11, "sprite_file": "obj_0B_p3.png", "initial_facing": 0, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_008_id_072_p1"}]}]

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
	ScreenFX.set_screen_tint(7, 72, 64, 136)
	ScreenFX.set_screen_tint(6, 128, 128, 128)
	AudioDirector.play_bgm(4)
	await EventDirector.call_map_event(24, 1)

func run_intro_p1() -> void:
	AudioDirector.play_bgm(0)
	await ScreenFX.flash_screen()
	PartyCaterpillar.set_leader_facing(2)
	await PartyCaterpillar.step_sequence(2, 3)
	PartyCaterpillar.set_hero_visible(true)
	await EventDirector.call_map_event(3, 1)

func run_intro_p2() -> void:
	ScreenFX.set_screen_tint(1, 72, 64, 136)
	AudioDirector.play_bgm(4)

func run_intro_p3() -> void:
	ScreenFX.set_screen_tint(1, 168, 152, 160)
	await EventDirector.call_map_event(5, 1)

func run_intro_p4() -> void:
	ScreenFX.set_screen_tint(1, 72, 64, 136)
	AudioDirector.play_bgm(4)

func run_intro_p5() -> void:
	ScreenFX.set_screen_tint(1, 0, 0, 0)
	PartyCaterpillar.set_hero_visible(false)
	await EventDirector.call_map_event(2, 1)

func run_event_000_id_000_p0() -> void:
	await MenuStack.show_message("Enter the factory of\nsurvival horror?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			AudioDirector.play_sfx(11, 8)
			EventDirector.set_active_event_gfx("map_object", 126, "obj_7E.png", 0)
			await ScreenFX.wait_psx_frames(5)
			await PartyCaterpillar.step_sequence(0, 1)
			PartyCaterpillar.set_hero_visible(false)
			EventDirector.set_active_event_gfx("map_object", 124, "obj_7C.png", 0)
			AudioDirector.play_sfx(11, 7)
			await ScreenFX.wait_psx_frames(10)
			await ScreenFX.fade_screen_tint(7, 0, 0, 0)
			AudioDirector.set_bgm_volume_level(4)
			await MenuStack.show_message("\n        The end?...", 4)
			AudioDirector.play_bgm(0)
			await MenuStack.show_credits(22)
			return
		_:
			pass

func run_event_000_id_000_p1() -> void:
	GameRegistry.set_switch(110, true)
	AudioDirector.play_sfx(11, 8)
	EventDirector.set_active_event_gfx("map_object", 126, "obj_7E.png", 0)
	await ScreenFX.wait_psx_frames(5)
	await PartyCaterpillar.step_sequence(0, 1)
	PartyCaterpillar.set_hero_visible(false)
	EventDirector.set_active_event_gfx("map_object", 124, "obj_7C.png", 0)
	AudioDirector.play_sfx(11, 7)
	await GameMain.change_map(2, Vector2i(59, 51), 0)
	return

func run_event_000_id_000_p2() -> void:
	await MenuStack.show_message("Enter the factory of\nsurvival horror?", 0)
	var _branch_0: int = await MenuStack.show_choices(["Yes", "No"])
	match _branch_0:
		0:
			GameRegistry.set_switch(110, true)
			GameRegistry.set_switch(203, true)
			AudioDirector.play_sfx(11, 8)
			EventDirector.set_active_event_gfx("map_object", 126, "obj_7E.png", 0)
			await ScreenFX.wait_psx_frames(5)
			await PartyCaterpillar.step_sequence(0, 1)
			PartyCaterpillar.set_hero_visible(false)
			EventDirector.set_active_event_gfx("map_object", 124, "obj_7C.png", 0)
			AudioDirector.play_sfx(11, 7)
			await GameMain.change_map(2, Vector2i(59, 51), 0)
			return
		_:
			pass

func run_event_001_id_002_p0() -> void:
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("\n    RPG MAKER presents", 4)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("\n   a molasses production", 4)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_title_card(String(GameRegistry.title_edit.get("title_text", GameRegistry.game_title)))
	await MenuStack.show_message("\n     KEEN FINE Edition", 4)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("\n Based on actual events...", 4)
	AudioDirector.play_bgm(4)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(16, 4)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(16, 3)
	await ScreenFX.wait_psx_frames(15)
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(16, 4)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(16, 3)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.fade_screen_tint(1, 72, 64, 136)
	await PartyCaterpillar.move_party_to(Vector2i(18, 21))
	await EventDirector.call_map_event(24, 1)

func run_event_002_id_003_p0() -> void:
	AudioDirector.play_sfx(6, 8)
	await ScreenFX.flash_screen()
	PartyCaterpillar.set_hero_visible(false)
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(126, false)
	await GameMain.change_map(23, Vector2i(20, 14), 0)

func run_event_003_id_004_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	await GameMain.change_map(7, Vector2i(31, 5), 2)

func run_event_003_id_004_p1() -> void:
	await GameMain.change_map(11, Vector2i(42, 37), 0)

func run_event_004_id_005_p0() -> void:
	await ScreenFX.play_screen_effect(7, 17, 0, 0)
	AudioDirector.play_bgm(10)
	AudioDirector.set_bgm_tempo_index(13)

func run_event_005_id_006_p0() -> void:
	AudioDirector.set_bgm_tempo_index(14)
	await ScreenFX.wait_psx_frames(40)
	AudioDirector.set_bgm_tempo_index(10)
	await ScreenFX.play_screen_effect(3, 9, 0, 0)
	await MenuStack.show_message("\n Recycler Skill Learned!!!", 0)

func run_event_006_id_024_p0() -> void:
	PartyCaterpillar.set_leader_facing(0)
	PartyCaterpillar.set_hero_visible(true)

func run_event_006_id_024_p1() -> void:
	PartyCaterpillar.set_leader_facing(0)
	GameRegistry.learn_magic(1, 6)
	await ScreenFX.play_screen_effect(10, 0, 0, 0)
	await EventDirector.move_active_event(0, 5, 0)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("  Eager to begin his day,\n Tim arrives early to the\n NSK BALL-BEARING PLANT,\n where he works as a part-\n time janitor ...\n\n\n\n...Little does he know what\nhorrors await him on the\nother side of those hideous\ndoors...", 3)
	await MenuStack.show_message("Tim:\n  I hope grease isn't too\nbad today.", 0)
	GameRegistry.set_switch(67, true)
	await EventDirector.call_map_event(24, 2)

func run_event_007_id_006_p0() -> void:
	pass

func run_event_007_id_006_p1() -> void:
	await MenuStack.show_message("You found  50 loose change.", 0)
	AudioDirector.play_sfx(28, 13)
	GameRegistry.change_currency(50)

func run_event_008_id_072_p0() -> void:
	pass

func run_event_008_id_072_p1() -> void:
	await MenuStack.show_message(" 'Whomever reads this tome\n shall acquire the ability\n to reflect attacks\"", 4)
	AudioDirector.play_sfx(76, 7)
	GameRegistry.add_item(91, 1)
	await MenuStack.show_message("You found the -\n    'Tome of Recycling\"\n\nWho will read it?", 0)
	var _branch_0: int = await MenuStack.show_choices(["I will", "Someone else"])
	match _branch_0:
		0:
			GameRegistry.forget_magic(1, 6)
			AudioDirector.play_sfx(66, 9)
			EventDirector.set_active_event_gfx("map_object", 12, "obj_0C_p3.png", 3)
			await EventDirector.call_map_event(6, 1)
			return
		_:
			var _branch_1: int = await MenuStack.show_choices(["James", "Colby", "Craig"])
			match _branch_1:
				0:
					GameRegistry.forget_magic(2, 6)
					AudioDirector.play_sfx(66, 9)
					EventDirector.set_active_event_gfx("map_object", 12, "obj_0C_p3.png", 3)
					await EventDirector.call_map_event(6, 1)
					return
				1:
					GameRegistry.forget_magic(3, 6)
					AudioDirector.play_sfx(66, 9)
					EventDirector.set_active_event_gfx("map_object", 12, "obj_0C_p3.png", 3)
					await EventDirector.call_map_event(6, 1)
					return
				_:
					GameRegistry.forget_magic(4, 6)
					AudioDirector.play_sfx(66, 9)
					EventDirector.set_active_event_gfx("map_object", 12, "obj_0C_p3.png", 3)
					await EventDirector.call_map_event(6, 1)
