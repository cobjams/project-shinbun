extends Node2D
## Generated PS1 RPG Maker map script for Map 21: Nether NSK 5

@export var map_id: int = 21
@export var map_name: String = "Nether NSK 5"
@export var map_width: int = 27
@export var map_height: int = 27
@export var bgm_id: int = 24
@export var tileset_atlas: String = "tileset_rec_154.png"
@export var encounter_zone: Dictionary = {"sys_index": 20, "map_name": "Nether NSK 5", "rate": 13, "battle_bg_id": 3, "monster_ids": [32, 25, 5, 4, 31, 3, 8, 29], "monster_names": ["Ferret", "The 'NOISE\"", "I'm VINEMAN!", "P-3 Box", "MILICRON C.", "Cut-Box", "Beard-Wraith", "Brute NSKer"], "raw": [13, 3, 9, 31, 32, 25, 0, 0, 0, 0, 0, 5, 4, 31, 3, 8, 29, 25, 0, 0, 0, 0, 0, 0, 3, 4, 52, 3, 6, 21, 19, 9, 0, 0, 0, 0, 0, 3, 12, 39, 3, 9, 25, 21, 19, 7, 0, 0, 0, 0, 3, 12, 3, 11, 3, 6, 9, 11]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [], "func_name": "run_intro_p0"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 9, "y": 14, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 284}], "func_name": "run_event_000_id_000_p0"}, {"page_index": 1, "sprite_type": "builtin_char", "sprite_id": 27, "sprite_file": "char_builtin_1B_p2.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 122, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p1"}]}, {"event_index": 1, "event_id": 1, "x": 17, "y": 14, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 284}], "func_name": "run_event_001_id_001_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 284}], "func_name": "run_event_001_id_001_p1"}, {"page_index": 2, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 126}], "func_name": "run_event_001_id_001_p2"}, {"page_index": 3, "sprite_type": "map_object", "sprite_id": 112, "sprite_file": "obj_70_p3.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 34, "trigger_dir_mask": 32, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_001_id_001_p3"}]}, {"event_index": 2, "event_id": 2, "x": 13, "y": 12, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 20, "sprite_file": "obj_14.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_002_id_002_p0"}]}, {"event_index": 3, "event_id": 3, "x": 14, "y": 15, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 1, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_not_in_party", "hero_id": 1}], "func_name": "run_event_003_id_003_p0"}, {"page_index": 1, "sprite_type": "map_object", "sprite_id": 35, "sprite_file": "obj_23_p1.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "hero_not_in_party", "hero_id": 1}], "func_name": "run_event_003_id_003_p1"}, {"page_index": 2, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 121, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_003_id_003_p2"}]}]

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
	ScreenFX.set_screen_tint(1, 72, 136, 64)
	await EventDirector.call_map_event(1, 2)

func run_event_000_id_000_p0() -> void:
	EventDirector.set_active_event_gfx("builtin_char", 27, "char_builtin_1B.png", 2)
	await MenuStack.show_message("Marty Crabs:\n   Well, well, well...\nI can't seem to get rid of\nyou pesky little janitors.\n  Aren't there some toilets\nto clean or floors to mop?\nTim:\n   We've come to take some-\nthing back that you stole.\nMarty:\n   Oh, you have, have you?\n\nTim:\n   Don't you think you've\ntaken this a bit too far,\nCrabs.\n\n\nColby:\n   What are you trying to\nprove?\nMarty:\n   Isn't it obvious? I'M in\ncharge of NSK now. With the\npower that I wield, all NSK\nemployees will answer to\nME!!", 0)
	AudioDirector.play_sfx(32, 6)
	AudioDirector.play_sfx(32, 5)
	AudioDirector.play_sfx(32, 4)
	await MenuStack.show_message("\nHA HA HA HA HA HA HA HA HA!\n\nJames:\n   Marty, part of working\nat NSK is learning to\naccept the role that we\nplay, no matter how small.\n\nTim:\n   It's no use trying to\nreason with her, James, the\nRing has consumed her now.\n\n\nMarty:\n  I have become more power-\nful than you can imagine!\nPrepare to experience pain\nunlike any horrific mala-\ndiction that you could pos-\nsibly ever fathom.\n   I'm going to tear your\nface off and set it aside\nwhile I simultaneously pre-\nheat the oven to 375 deg-\nrees. I will then grind up\nyour bones into a fine\nflour which I'll mix with\nan oil composed principally\nof your stomach contents.\nI will then bake this in\nthe oven for 24 to 26 min-\nutes after which I will use\nyour face as a tortilla and\nenjoy a 'Janitor Taco\".", 0)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("Then I will floss my teeth\nwith your entrails.\n\nTim:\n   No... I'll...   eat...\nyou...      ...for...er-", 0)
	AudioDirector.play_sfx(32, 6)
	AudioDirector.play_sfx(32, 5)
	AudioDirector.play_sfx(32, 4)
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(284, true)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await MenuStack.show_message("Colby:\n   Where did she go?\n\nTim:\n   I have no idea-\n\nJames:\n   Look! Up there!", 0)
	PartyCaterpillar.set_leader_facing(3)
	await ScreenFX.wait_psx_frames(5)
	PartyCaterpillar.set_leader_facing(1)
	await ScreenFX.wait_psx_frames(5)
	PartyCaterpillar.set_leader_facing(0)
	await ScreenFX.wait_psx_frames(8)
	PartyCaterpillar.set_leader_facing(2)
	await MenuStack.show_message("Tim:\n   She's turned into some\nfreakish thing!", 0)
	AudioDirector.play_sfx(32, 6)
	AudioDirector.play_sfx(32, 5)
	AudioDirector.play_sfx(32, 4)
	await MenuStack.run_battle([15], 1, false)
	AudioDirector.play_bgm(9)
	await ScreenFX.play_screen_effect(1, 12, 1, 0)
	await MenuStack.show_message("You defeated Marty Crabs\nand took the\n KEEN-FINE BALL-BEARING OF\nULTIMATE PRECISION!!!", 0)
	GameRegistry.add_item(54, 1)
	PartyCaterpillar.set_leader_facing(2)
	await ScreenFX.play_screen_effect(5, 76, 0, 0)
	GameRegistry.cure_party_status()
	GameRegistry.change_party_hp(1000)
	GameRegistry.change_party_mp(1000)
	await PartyCaterpillar.move_party_to(Vector2i(14, 15))
	PartyCaterpillar.set_leader_facing(2)
	await MenuStack.show_message("Tim:\n   Yeah!", 0)
	await ScreenFX.wait_psx_frames(20)
	await MenuStack.show_message("Craig:\n   Now what?\n\nTim:\n  We're supposed to destroy\nit somehow.\nJames:\n   We've got to get back to\n'normal\" NSK.", 0)
	await MenuStack.show_message("Colby:\n   Hey, check out the ring.\nIt's still spinning.\nTim:\n I wonder what would happen\nif I stopped it?", 0)
	await ScreenFX.wait_psx_frames(5)
	await MenuStack.show_message("James:\n  No, Tim WAIT-", 0)
	AudioDirector.play_sfx(66, 10)
	PartyCaterpillar.set_hero_gfx(1, 0, 0)
	AudioDirector.play_bgm(24)
	AudioDirector.set_bgm_tempo_index(7)
	await EventDirector.call_map_event(3, 2)

func run_event_000_id_000_p1() -> void:
	GameRegistry.revive_and_restore_party()
	await EventDirector.call_map_event(1, 3)

func run_event_001_id_001_p0() -> void:
	await ScreenFX.flash_screen()
	await EventDirector.call_map_event(0, 2)

func run_event_001_id_001_p1() -> void:
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(5)
	await ScreenFX.play_screen_effect(9, 33, 1, 0)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await EventDirector.call_map_event(1, 4)

func run_event_001_id_001_p2() -> void:
	AudioDirector.play_sfx(54, 10)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
	PartyCaterpillar.set_hero_visible(true)
	await PartyCaterpillar.step_sequence(2, 1)
	AudioDirector.play_sfx(55, 10)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
	GameRegistry.set_switch(126, false)

func run_event_001_id_001_p3() -> void:
	AudioDirector.play_sfx(54, 10)
	EventDirector.set_active_event_gfx("map_object", 113, "obj_71_p3.png", 3)
	await PartyCaterpillar.step_sequence(0, 1)
	EventDirector.reset_camera()
	PartyCaterpillar.set_hero_visible(false)
	AudioDirector.play_sfx(55, 10)
	EventDirector.set_active_event_gfx("map_object", 112, "obj_70_p3.png", 3)
	GameRegistry.set_switch(126, true)
	GameRegistry.set_switch(335, true)
	await GameMain.change_map(23, Vector2i(14, 11), 0)

func run_event_002_id_002_p0() -> void:
	pass

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	EventDirector.reset_camera()
	await GameMain.change_map(2, Vector2i(61, 5), 1)

func run_event_003_id_003_p1() -> void:
	await MenuStack.show_message("Colby:\n  Crap! Where'd he go?\n\nJames:\n  He must have gone back to\nnormal space...\nC'mon! Follow me!", 0)
	GameRegistry.remove_party_member(1)
	await PartyCaterpillar.move_party_to(Vector2i(13, 15))
	await PartyCaterpillar.move_party_to(Vector2i(13, 16))
	GameRegistry.set_leader(2)
	PartyCaterpillar.set_leader_facing(2)

func run_event_003_id_003_p2() -> void:
	pass
