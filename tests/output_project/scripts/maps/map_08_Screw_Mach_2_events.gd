extends Node2D
## Generated PS1 RPG Maker map script for Map 08: Screw Mach.2

@export var map_id: int = 8
@export var map_name: String = "Screw Mach.2"
@export var bgm_id: int = 7
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p0() -> void:
	pass

func run_event_000_id_000_p1() -> void:
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(2, 1)
	AudioDirector.play_sfx(56, 8)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, false)

func run_event_000_id_000_p2() -> void:
	AudioDirector.play_sfx(56, 8)
	await ScreenFX.wait_psx_frames(10)
	GameRegistry.set_switch(215, false)
	# TELEPORT (opcode 0x01)

func run_event_000_id_000_p3() -> void:
	AudioDirector.play_sfx(55, 8)
	await PartyCaterpillar.step_sequence(0, 1)
	# RESET_CAMERA (opcode 0x4C)
	# HIDE_HERO (opcode 0x40)
	GameRegistry.set_switch(215, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_000_id_000_p4() -> void:
	await MenuStack.show_message("Will you step through this\nmysterious door?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(45, true)
	GameRegistry.set_switch(126, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_001_id_001_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# OPEN_SAVE_MENU (opcode 0x3F)
	# END_BRANCH (opcode 0x39)

func run_event_002_id_002_p0() -> void:
	pass

func run_event_002_id_002_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_002_id_002_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(273, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_003_id_003_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(89, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_004_id_004_p0() -> void:
	pass

func run_event_004_id_004_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_004_id_004_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(87, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_005_id_005_p0() -> void:
	pass

func run_event_005_id_005_p1() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(295, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_006_id_006_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_007_id_007_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_008_id_008_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_010_id_010_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_011_id_011_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_012_id_012_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_013_id_013_p0() -> void:
	pass

func run_event_013_id_013_p1() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)
	# INN_RESTORE (opcode 0x5B)
	GameRegistry.set_switch(475, true)
	AudioDirector.play_sfx(11, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_014_id_014_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_015_id_015_p0() -> void:
	pass

func run_event_015_id_015_p1() -> void:
	pass

func run_event_016_id_016_p0() -> void:
	GameRegistry.set_switch(274, true)
	# TELEPORT (opcode 0x01)

func run_event_016_id_016_p1() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_017_id_017_p0() -> void:
	AudioDirector.play_sfx(11, 1)
	await ScreenFX.wait_psx_frames(5)
	# CALL_EVENT (opcode 0x0F)

func run_event_017_id_017_p1() -> void:
	pass

func run_event_018_id_018_p0() -> void:
	AudioDirector.play_sfx(11, 2)
	await ScreenFX.wait_psx_frames(5)
	# CALL_EVENT (opcode 0x0F)

func run_event_018_id_018_p1() -> void:
	pass

func run_event_019_id_019_p0() -> void:
	AudioDirector.play_sfx(11, 3)
	await ScreenFX.wait_psx_frames(5)
	# CALL_EVENT (opcode 0x0F)

func run_event_019_id_019_p1() -> void:
	pass

func run_event_020_id_020_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	GameRegistry.set_switch(86, false)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_021_id_021_p0() -> void:
	AudioDirector.play_sfx(11, 4)
	await ScreenFX.wait_psx_frames(6)
	# CALL_EVENT (opcode 0x0F)

func run_event_021_id_021_p1() -> void:
	pass

func run_event_022_id_022_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_023_id_023_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	GameRegistry.set_switch(86, false)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_024_id_024_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_025_id_025_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_026_id_026_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_027_id_027_p0() -> void:
	pass

func run_event_027_id_027_p1() -> void:
	AudioDirector.play_bgm(3)
	AudioDirector.set_bgm_tempo_index(3)

func run_event_027_id_027_p2() -> void:
	AudioDirector.play_sfx(11, 0)
	await ScreenFX.wait_psx_frames(5)
	# CALL_EVENT (opcode 0x0F)

func run_event_027_id_027_p3() -> void:
	pass

func run_event_028_id_028_p0() -> void:
	AudioDirector.play_sfx(11, 5)
	await ScreenFX.wait_psx_frames(5)
	# CALL_EVENT (opcode 0x0F)

func run_event_028_id_028_p1() -> void:
	pass

func run_event_029_id_029_p0() -> void:
	AudioDirector.play_sfx(11, 6)
	await ScreenFX.wait_psx_frames(4)
	# CALL_EVENT (opcode 0x0F)

func run_event_029_id_029_p1() -> void:
	pass

func run_event_030_id_030_p0() -> void:
	AudioDirector.play_sfx(11, 6)
	await ScreenFX.wait_psx_frames(3)
	# CALL_EVENT (opcode 0x0F)

func run_event_030_id_030_p1() -> void:
	pass

func run_event_031_id_031_p0() -> void:
	await ScreenFX.wait_psx_frames(3)
	# CALL_EVENT (opcode 0x0F)

func run_event_031_id_031_p1() -> void:
	pass

func run_event_032_id_032_p0() -> void:
	AudioDirector.play_sfx(11, 8)
	await ScreenFX.wait_psx_frames(2)
	# CALL_EVENT (opcode 0x0F)

func run_event_032_id_032_p1() -> void:
	pass

func run_event_033_id_033_p0() -> void:
	AudioDirector.play_sfx(11, 9)
	await ScreenFX.wait_psx_frames(1)
	# CALL_EVENT (opcode 0x0F)

func run_event_033_id_033_p1() -> void:
	pass

func run_event_034_id_034_p0() -> void:
	AudioDirector.play_sfx(11, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_034_id_034_p1() -> void:
	pass

func run_event_035_id_035_p0() -> void:
	AudioDirector.play_sfx(11, 11)
	# CALL_EVENT (opcode 0x0F)

func run_event_035_id_035_p1() -> void:
	pass

func run_event_036_id_036_p0() -> void:
	AudioDirector.play_sfx(11, 12)
	# CALL_EVENT (opcode 0x0F)

func run_event_036_id_036_p1() -> void:
	pass

func run_event_037_id_037_p0() -> void:
	AudioDirector.play_sfx(11, 13)
	# CALL_EVENT (opcode 0x0F)

func run_event_037_id_037_p1() -> void:
	pass

func run_event_038_id_038_p0() -> void:
	AudioDirector.play_sfx(11, 14)
	# CALL_EVENT (opcode 0x0F)

func run_event_038_id_038_p1() -> void:
	pass

func run_event_039_id_039_p0() -> void:
	AudioDirector.play_sfx(11, 15)
	# CALL_EVENT (opcode 0x0F)

func run_event_039_id_039_p1() -> void:
	pass

func run_event_040_id_040_p0() -> void:
	AudioDirector.play_sfx(11, 16)
	await ScreenFX.flash_screen()
	AudioDirector.play_bgm(3)
	AudioDirector.set_bgm_tempo_index(3)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.flash_screen()

func run_event_040_id_040_p1() -> void:
	pass

func run_event_041_id_041_p0() -> void:
	pass

func run_event_041_id_041_p1() -> void:
	pass

func run_event_042_id_042_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Mentos!", 0)
	GameRegistry.add_item(88, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Keen Funyuns", 0)
	GameRegistry.add_item(7, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Rubber Bands!", 0)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Trash", 0)
	GameRegistry.add_item(134, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(67, 8)
	await MenuStack.show_message("Nothing", 0)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Nutrients", 0)
	GameRegistry.add_item(8, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("a Keen Hook!", 0)
	GameRegistry.add_item(2, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Grape Soda!", 0)
	GameRegistry.add_item(48, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Tato-skins", 0)
	GameRegistry.add_item(73, 1)

func run_event_043_id_043_p0() -> void:
	pass

func run_event_043_id_043_p1() -> void:
	pass

func run_event_044_id_045_p0() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(3, 10)
	await MenuStack.show_message("Deposit Bag of Trash first.", 0)
	# END_BRANCH (opcode 0x39)

func run_event_044_id_045_p1() -> void:
	AudioDirector.play_sfx(55, 9)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(45, 10)
	GameRegistry.add_item(130, 1)
	# SLOW_DOWN (opcode 0x19)
	await MenuStack.show_message("Party Encumbered.", 0)

func run_event_045_id_050_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_046_id_051_p0() -> void:
	pass

func run_event_046_id_051_p1() -> void:
	AudioDirector.play_sfx(23, 18)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(173, true)

func run_event_047_id_052_p0() -> void:
	pass

func run_event_047_id_052_p1() -> void:
	pass

func run_event_048_id_053_p0() -> void:
	pass

func run_event_048_id_053_p1() -> void:
	pass

func run_event_049_id_055_p0() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 13)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(134, -1)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +25!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_049_id_055_p1() -> void:
	await MenuStack.show_message("Deposit Bag of Trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 11)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(130, -1)
	# GIVE_EXP (opcode 0x26)
	# SPEED_UP (opcode 0x18)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +50!\n\n\nParty Unencumbered.", 0)
	# END_BRANCH (opcode 0x39)

func run_event_049_id_055_p2() -> void:
	await MenuStack.show_message("Set free?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(86, false)
	# END_BRANCH (opcode 0x39)

func run_event_049_id_055_p3() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(49, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("You Hooked it!", 0)
	GameRegistry.set_switch(86, true)

func run_event_049_id_055_p4() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_049_id_055_p5() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_049_id_055_p6() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_049_id_055_p7() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(21, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(67, 8)
	# CHANGE_HP (opcode 0x24)
	await MenuStack.show_message("You were not victorious.\nHP -5", 0)

func run_event_049_id_055_p8() -> void:
	pass

func run_event_050_id_057_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_050_id_057_p1() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(144, true)
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_051_id_077_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_052_id_097_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_053_id_016_p0() -> void:
	pass

func run_event_053_id_016_p1() -> void:
	GameRegistry.set_switch(384, true)
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found:  Mountain Dew!", 0)
	GameRegistry.add_item(62, 1)

func run_event_054_id_016_p0() -> void:
	pass

func run_event_054_id_016_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n   A new Dust Pan Hilt!", 0)
	GameRegistry.add_item(126, 1)

func run_event_055_id_072_p0() -> void:
	pass

func run_event_055_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_056_id_072_p0() -> void:
	pass

func run_event_056_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_057_id_072_p0() -> void:
	pass

func run_event_057_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_058_id_072_p0() -> void:
	pass

func run_event_058_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_059_id_072_p0() -> void:
	pass

func run_event_059_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_060_id_072_p0() -> void:
	pass

func run_event_060_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_061_id_002_p0() -> void:
	pass

func run_event_061_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(88, true)

func run_event_062_id_009_p0() -> void:
	pass

func run_event_062_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found: Pure Energy!", 0)
	GameRegistry.add_item(63, 1)

func run_event_063_id_072_p0() -> void:
	pass

func run_event_063_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_064_id_002_p0() -> void:
	pass

func run_event_064_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(293, true)

func run_event_065_id_035_p0() -> void:
	pass

func run_event_065_id_035_p1() -> void:
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("  A beam of sunlight has\npenetrated the gloom, re-\nstoring your vitality.", 0)
	# CURE_STATUS (opcode 0x2A)
	# CHANGE_HP (opcode 0x24)
	# CHANGE_MP (opcode 0x25)

func run_event_066_id_094_p0() -> void:
	pass

func run_event_066_id_094_p1() -> void:
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found a Metal Rod!", 0)
	GameRegistry.add_item(40, 1)

func run_event_067_id_003_p0() -> void:
	pass

func run_event_067_id_003_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_068_id_075_p0() -> void:
	pass

func run_event_068_id_075_p1() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	# BATTLE (opcode 0x30)
	pass

func run_event_069_id_075_p0() -> void:
	pass

func run_event_069_id_075_p1() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	# BATTLE (opcode 0x30)
	pass

func run_event_070_id_003_p0() -> void:
	pass

func run_event_070_id_003_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_071_id_003_p0() -> void:
	pass

func run_event_071_id_003_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_072_id_032_p0() -> void:
	pass

func run_event_072_id_032_p1() -> void:
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Sp-", 1)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("Sp-", 1)
	await ScreenFX.wait_psx_frames(7)
	await MenuStack.show_message("Spid-", 1)
	await ScreenFX.wait_psx_frames(10)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("AHHHHH!", 1)
	await ScreenFX.flash_screen()
	AudioDirector.play_bgm(0)
	# FLASH_BRIEF (opcode 0x09)
	# BATTLE (opcode 0x30)
	AudioDirector.play_bgm(20)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_HERO_FACING (opcode 0x49)
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("Next to the dead spider you\nfound:\n\n\n      Jim's Broom!!!\n\n  You can sense the power\nof this weapon.  You are\nsuddenly filled with the\ndesire to make the world a\ncleaner place...", 0)
	GameRegistry.add_item(28, 1)
	GameRegistry.set_switch(172, true)
	await MenuStack.show_message("\n    New SKILL unlocked!", 0)

func run_event_073_id_032_p0() -> void:
	pass

func run_event_073_id_032_p1() -> void:
	await MenuStack.show_message("You found:\n   a new Dust Pan Scoop!", 0)
	AudioDirector.play_sfx(76, 7)
	GameRegistry.add_item(128, 1)

func run_event_074_id_050_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_075_id_050_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_076_id_050_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_077_id_050_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass
