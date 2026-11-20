extends Node2D
## Generated PS1 RPG Maker map script for Map 25: Dispair

@export var map_id: int = 25
@export var map_name: String = "Dispair"
@export var map_width: int = 24
@export var map_height: int = 20
@export var bgm_id: int = 15
@export var tileset_atlas: String = "tileset_rec_000.png"
@export var encounter_zone: Dictionary = {"sys_index": 22, "map_name": "Dispair", "rate": 12, "battle_bg_id": 0, "monster_ids": [21, 10, 3, 29, 32, 11], "monster_names": ["Orange Bat", "Green Bat", "Cut-Box", "Brute NSKer", "Ferret", "Mutant NSKer"], "raw": [0, 0, 0, 3, 21, 49, 10, 3, 29, 32, 0, 0, 0, 0, 0, 0, 3, 3, 51, 11, 2, 32, 25, 19, 0, 0, 0, 0, 0, 3, 29, 55, 3, 6, 19, 7, 24, 33, 0, 0, 0, 0, 3, 4, 2, 45, 47, 10, 3, 21, 7, 26, 0, 0, 0, 0, 0, 3]}

const INTRO_DEFS: Array = [{"page_index": 0, "conditions": [], "func_name": "run_intro_p0"}]
const EVENT_DEFS: Array = [{"event_index": 0, "event_id": 0, "x": 19, "y": 4, "is_treasure": false, "is_overlay": false, "pages": [{"page_index": 0, "sprite_type": "custom_char", "sprite_id": 73, "sprite_file": "char_custom_49_Jim.png", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [{"type": "switch_on", "switch_id": 291}], "func_name": "run_event_000_id_000_p0"}, {"page_index": 1, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 3, "move_type": 0, "fixed_facing": false, "trigger_kind": "none", "trigger_byte": 120, "trigger_dir_mask": 120, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_event_000_id_000_p1"}]}]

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
	await EventDirector.call_map_event(0, 1)

func run_event_000_id_000_p0() -> void:
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("Colby:\n   This sucks.\n\nJim:\n   Hmmm... It's not as bad\nas I thought it would be.", 0)
	PartyCaterpillar.set_leader_facing(2)
	GameRegistry.revive_and_restore_party()
	await MenuStack.show_message("Tim:\n   Well, at least we're\nstill alive.\nCraig:\n   Can we get out of here\nsomehow?\nTim:\n I think that Marty Crabs\nwas right. I don't think\nthere is any escape from\nthe...\n                 ...ummm...\n...What did she call it?\n\n\nJames:\n   VORTEX of DESPAIR.\n\nCraig:\n   Yeah.", 0)
	await ScreenFX.wait_psx_frames(20)
	await MenuStack.show_message("Colby:\n   Now what do we do?", 0)
	await ScreenFX.wait_psx_frames(20)
	EventDirector.set_active_event_dir(2)
	PartyCaterpillar.set_leader_facing(1)
	await MenuStack.show_message("Jim:\n '20 Questions\"!\n\nTim, James, Colby, Craig:\n  NOOOOOOOOOOOOOOOOOOOOO!!!\n\nJim:\n   OK... I spy with my\nlittle eye something-\nBlack.", 0)
	AudioDirector.play_sfx(33, 8)
	await ScreenFX.fade_to_black()
	PartyCaterpillar.set_leader_facing(2)
	await MenuStack.show_message("Tim:\n   Did you guys hear that?", 0)
	await ScreenFX.wait_psx_frames(10)
	PartyCaterpillar.set_hero_gfx(1, 0, 0)
	await ScreenFX.play_screen_effect(4, 25, 0, 11)
	EventDirector.set_active_event_dir(3)
	GameRegistry.set_leader(2)
	await PartyCaterpillar.move_party_to(Vector2i(18, 4))
	PartyCaterpillar.set_hero_gfx(2, 0, 0)
	await ScreenFX.play_screen_effect(4, 25, 0, 11)
	GameRegistry.set_leader(3)
	await PartyCaterpillar.move_party_to(Vector2i(18, 4))
	PartyCaterpillar.set_hero_gfx(3, 0, 0)
	await ScreenFX.play_screen_effect(4, 25, 0, 11)
	GameRegistry.set_leader(4)
	await PartyCaterpillar.move_party_to(Vector2i(18, 4))
	PartyCaterpillar.set_hero_gfx(4, 0, 0)
	await ScreenFX.play_screen_effect(4, 25, 0, 11)
	await ScreenFX.wait_psx_frames(7)
	EventDirector.set_active_event_dir(2)
	await ScreenFX.wait_psx_frames(7)
	EventDirector.set_active_event_gfx("none", 0, "", 0)
	await ScreenFX.play_screen_effect(4, 25, 1, 11)
	AudioDirector.play_bgm(5)
	AudioDirector.play_sfx(76, 10)
	await GameMain.change_map(18, Vector2i(35, 51), 1)

func run_event_000_id_000_p1() -> void:
	AudioDirector.set_bgm_tempo_index(1)
	AudioDirector.set_bgm_reverb(4, 1)
	await ScreenFX.wait_psx_frames(20)
	await PartyCaterpillar.step_sequence(3, 1)
	await PartyCaterpillar.step_sequence(2, 1)
	await PartyCaterpillar.step_sequence(1, 1)
	PartyCaterpillar.set_hero_visible(true)
	AudioDirector.play_sfx(45, 10)
	AudioDirector.play_sfx(6, 10)
	GameRegistry.set_switch(291, true)
	await EventDirector.call_map_event(0, 2)
