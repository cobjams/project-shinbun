extends Node2D
## Generated PS1 RPG Maker map script for Map 01: NSK Entrance

@export var map_id: int = 1
@export var map_name: String = "NSK Entrance"
@export var bgm_id: int = 0
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	# SET_SCREEN_TINT (opcode 0x0C)
	AudioDirector.play_bgm(4)
	# CALL_EVENT (opcode 0x0F)

func run_event_000_id_000_p0() -> void:
	await MenuStack.show_message("Enter the factory of\nsurvival horror?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(11, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(5)
	await PartyCaterpillar.step_sequence(0, 1)
	# HIDE_HERO (opcode 0x40)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(11, 7)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	AudioDirector.set_bgm_volume_level(4)
	await MenuStack.show_message("\n        The end?...", 4)
	AudioDirector.play_bgm(0)
	# PLAY_CREDITS (opcode 0x5A)
	# END_BRANCH (opcode 0x39)

func run_event_000_id_000_p1() -> void:
	GameRegistry.set_switch(110, true)
	AudioDirector.play_sfx(11, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(5)
	await PartyCaterpillar.step_sequence(0, 1)
	# HIDE_HERO (opcode 0x40)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(11, 7)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_000_id_000_p2() -> void:
	await MenuStack.show_message("Enter the factory of\nsurvival horror?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(110, true)
	GameRegistry.set_switch(203, true)
	AudioDirector.play_sfx(11, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(5)
	await PartyCaterpillar.step_sequence(0, 1)
	# HIDE_HERO (opcode 0x40)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(11, 7)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_001_id_002_p0() -> void:
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("\n    RPG MAKER presents", 4)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("\n   a molasses production", 4)
	await ScreenFX.wait_psx_frames(10)
	# DISPLAY_TITLE (opcode 0x57)
	await MenuStack.show_message("\n     KEEN FINE Edition", 4)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("\n Based on actual events...", 4)
	AudioDirector.play_bgm(4)
	await ScreenFX.wait_psx_frames(10)
	# FLASH_BRIEF (opcode 0x09)
	AudioDirector.play_sfx(16, 4)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(16, 3)
	await ScreenFX.wait_psx_frames(15)
	# FLASH_BRIEF (opcode 0x09)
	AudioDirector.play_sfx(16, 4)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(16, 3)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.fade_screen_tint(1, 72, 64, 136)
	# MOVE_PARTY_TO (opcode 0x4B)
	# CALL_EVENT (opcode 0x0F)

func run_event_002_id_003_p0() -> void:
	AudioDirector.play_sfx(6, 8)
	await ScreenFX.flash_screen()
	# HIDE_HERO (opcode 0x40)
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(126, false)
	# TELEPORT (opcode 0x01)

func run_event_003_id_004_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	# TELEPORT (opcode 0x01)

func run_event_003_id_004_p1() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_004_id_005_p0() -> void:
	# SCREEN_EFFECT (opcode 0x32)
	AudioDirector.play_bgm(10)
	AudioDirector.set_bgm_tempo_index(13)

func run_event_005_id_006_p0() -> void:
	AudioDirector.set_bgm_tempo_index(14)
	await ScreenFX.wait_psx_frames(40)
	AudioDirector.set_bgm_tempo_index(10)
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("\n Recycler Skill Learned!!!", 0)

func run_event_006_id_024_p0() -> void:
	# SET_HERO_FACING (opcode 0x49)
	# SHOW_HERO (opcode 0x41)
	pass

func run_event_006_id_024_p1() -> void:
	# SET_HERO_FACING (opcode 0x49)
	# LEARN_MAGIC (opcode 0x2B)
	# SCREEN_EFFECT (opcode 0x32)
	# MOVE_SELF (opcode 0x4F)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("  Eager to begin his day,\n Tim arrives early to the\n NSK BALL-BEARING PLANT,\n where he works as a part-\n time janitor ...\n\n\n\n...Little does he know what\nhorrors await him on the\nother side of those hideous\ndoors...", 3)
	await MenuStack.show_message("Tim:\n  I hope grease isn't too\nbad today.", 0)
	GameRegistry.set_switch(67, true)
	# CALL_EVENT (opcode 0x0F)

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
	await MenuStack.show_choices(["I will", "Someone else"])
	# FORGET_MAGIC (opcode 0x2C)
	AudioDirector.play_sfx(66, 9)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_choices(["James", "Colby", "Craig"])
	# FORGET_MAGIC (opcode 0x2C)
	AudioDirector.play_sfx(66, 9)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# FORGET_MAGIC (opcode 0x2C)
	AudioDirector.play_sfx(66, 9)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)
	# ELSE_BRANCH (opcode 0x3A)
	# FORGET_MAGIC (opcode 0x2C)
	AudioDirector.play_sfx(66, 9)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)
