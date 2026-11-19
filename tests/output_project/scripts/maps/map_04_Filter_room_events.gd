extends Node2D
## Generated PS1 RPG Maker map script for Map 04: Filter room

@export var map_id: int = 4
@export var map_name: String = "Filter room"
@export var bgm_id: int = 6
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	pass

func run_event_000_id_000_p0() -> void:
	pass

func run_event_000_id_000_p1() -> void:
	await MenuStack.show_message("Warp to STORAGE ROOM?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(0, 1)
	# RESET_CAMERA (opcode 0x4C)
	# HIDE_HERO (opcode 0x40)
	AudioDirector.play_sfx(56, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(10)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_000_id_000_p2() -> void:
	await MenuStack.show_message("This door won't open.\n\n\nIt has an emblem of a\nwet-mop.", 0)

func run_event_000_id_000_p3() -> void:
	await MenuStack.show_message("\n        FILTER ROOM", 4)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(2, 2)
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, true)

func run_event_001_id_001_p0() -> void:
	pass

func run_event_001_id_001_p1() -> void:
	await MenuStack.show_message("Warp to SCREW MACHINE?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(0, 1)
	# RESET_CAMERA (opcode 0x4C)
	# HIDE_HERO (opcode 0x40)
	AudioDirector.play_sfx(56, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(10)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_001_id_001_p2() -> void:
	await MenuStack.show_message("This door won't open.\n\n\nIt has an emblem of a\nbroom.", 0)

func run_event_001_id_001_p3() -> void:
	await MenuStack.show_message("\n        FILTER ROOM", 4)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(2, 2)
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, true)

func run_event_002_id_002_p0() -> void:
	pass

func run_event_002_id_002_p1() -> void:
	await MenuStack.show_message("Warp to HEAT-TREAT?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(0, 1)
	# RESET_CAMERA (opcode 0x4C)
	# HIDE_HERO (opcode 0x40)
	AudioDirector.play_sfx(56, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_002_id_002_p2() -> void:
	await MenuStack.show_message("This door won't open.\n\n\nIt has an emblem of a\ndust pan.", 0)

func run_event_002_id_002_p3() -> void:
	await MenuStack.show_message("\n        FILTER ROOM", 4)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(2, 4)
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, true)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	await MenuStack.show_message("Warp to GRIND?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(0, 1)
	# RESET_CAMERA (opcode 0x4C)
	# HIDE_HERO (opcode 0x40)
	AudioDirector.play_sfx(56, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	# RESET_CAMERA (opcode 0x4C)
	# SET_HERO_FACING (opcode 0x49)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_003_id_003_p2() -> void:
	await MenuStack.show_message("This door won't open.\n\n\nIt has an emblem of a\ndust-mop.", 0)

func run_event_003_id_003_p3() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(2, 3)
	AudioDirector.play_sfx(56, 8)
	# SET_EVENT_GFX (opcode 0x54)

func run_event_003_id_003_p4() -> void:
	await MenuStack.show_message("\n        FILTER ROOM", 4)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(2, 3)
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, true)

func run_event_004_id_004_p0() -> void:
	pass

func run_event_004_id_004_p1() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message("Cart:\n  Hey guys! Need a lift?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Cart:\n  I'll join you anyway.", 0)
	# ADD_PARTY (opcode 0x45)

func run_event_004_id_004_p2() -> void:
	await MenuStack.show_message("Cart:\n  Hey guys! Need a lift?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_004_id_004_p3() -> void:
	# REMOVE_PARTY (opcode 0x46)
	AudioDirector.play_sfx(17, 10)
	# ADD_PARTY (opcode 0x45)
	# SET_LEADER (opcode 0x48)
	# REMOVE_PARTY (opcode 0x46)
	AudioDirector.play_sfx(17, 10)
	# REMOVE_PARTY (opcode 0x46)
	AudioDirector.play_sfx(17, 10)
	# REMOVE_PARTY (opcode 0x46)
	AudioDirector.play_sfx(17, 10)
	# SLOW_DOWN (opcode 0x19)
	GameRegistry.add_item(33, 1)
	GameRegistry.add_item(24, 1)

func run_event_004_id_004_p4() -> void:
	# ADD_PARTY (opcode 0x45)
	# ADD_PARTY (opcode 0x45)
	# ADD_PARTY (opcode 0x45)
	# SPEED_UP (opcode 0x18)
	pass

func run_event_004_id_004_p5() -> void:
	pass

func run_event_005_id_005_p0() -> void:
	pass

func run_event_005_id_005_p1() -> void:
	pass

func run_event_006_id_006_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(44, false)
	GameRegistry.set_switch(45, false)
	GameRegistry.set_switch(46, false)
	GameRegistry.set_switch(126, false)
	# TELEPORT (opcode 0x01)

func run_event_007_id_007_p0() -> void:
	pass

func run_event_007_id_007_p1() -> void:
	AudioDirector.play_sfx(43, 14)
	# SHOW_PORTRAIT (opcode 0x42)
	# REVIVE_ALL (opcode 0x27)

func run_event_008_id_008_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_008_id_008_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	# REVIVE_ALL (opcode 0x27)
	# TELEPORT (opcode 0x01)

func run_event_009_id_009_p0() -> void:
	pass

func run_event_009_id_009_p1() -> void:
	AudioDirector.play_sfx(54, 10)
	GameRegistry.set_switch(43, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_009_id_009_p2() -> void:
	AudioDirector.play_sfx(34, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(34, 12)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(43, true)
	GameRegistry.set_switch(28, true)

func run_event_010_id_010_p0() -> void:
	AudioDirector.play_sfx(60, 10)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(65, 8)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(43, 10)
	AudioDirector.play_sfx(46, 10)
	# CURE_STATUS (opcode 0x2A)

func run_event_011_id_011_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	# TELEPORT (opcode 0x01)

func run_event_012_id_012_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_013_id_014_p0() -> void:
	pass

func run_event_014_id_015_p0() -> void:
	pass

func run_event_014_id_015_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_015_id_016_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_015_id_016_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	# REVIVE_ALL (opcode 0x27)
	# TELEPORT (opcode 0x01)

func run_event_016_id_017_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_017_id_018_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_018_id_019_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_019_id_020_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_019_id_020_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	# REVIVE_ALL (opcode 0x27)
	# TELEPORT (opcode 0x01)

func run_event_020_id_021_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_021_id_022_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	# TELEPORT (opcode 0x01)

func run_event_022_id_023_p0() -> void:
	pass

func run_event_022_id_023_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_023_id_024_p0() -> void:
	pass

func run_event_023_id_024_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_024_id_035_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_024_id_035_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	# REVIVE_ALL (opcode 0x27)
	# TELEPORT (opcode 0x01)

func run_event_025_id_042_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	# TELEPORT (opcode 0x01)

func run_event_026_id_043_p0() -> void:
	pass

func run_event_026_id_043_p1() -> void:
	pass

func run_event_027_id_044_p0() -> void:
	pass

func run_event_027_id_044_p1() -> void:
	pass

func run_event_028_id_045_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# OPEN_SAVE_MENU (opcode 0x3F)
	# END_BRANCH (opcode 0x39)

func run_event_029_id_046_p0() -> void:
	pass

func run_event_029_id_046_p1() -> void:
	pass

func run_event_030_id_047_p0() -> void:
	AudioDirector.play_sfx(3, 9)

func run_event_030_id_047_p1() -> void:
	await MenuStack.show_message("Cart:\n  Sorry guys, that passage\nis too small for me.", 0)
	await MenuStack.show_choices(["Exit Jim's Cart", "Don't exit"])
	# ADD_PARTY (opcode 0x45)
	# SET_LEADER (opcode 0x48)
	# REMOVE_PARTY (opcode 0x46)
	GameRegistry.add_item(33, -1)
	GameRegistry.add_item(24, -1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_030_id_047_p2() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_030_id_047_p3() -> void:
	await MenuStack.show_message("Cart:\n I can smash open this gate\nbut that opening is much\ntoo small for me to fit\nthrough.", 0)
	AudioDirector.play_sfx(42, 10)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	AudioDirector.play_sfx(42, 11)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(5)
	await ScreenFX.fade_to_black()
	AudioDirector.play_sfx(11, 8)
	GameRegistry.set_switch(264, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_030_id_047_p4() -> void:
	await MenuStack.show_message("This gate is locked.", 0)

func run_event_031_id_050_p0() -> void:
	pass

func run_event_031_id_050_p1() -> void:
	pass

func run_event_032_id_051_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_033_id_053_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_034_id_058_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	# TELEPORT (opcode 0x01)

func run_event_035_id_059_p0() -> void:
	pass

func run_event_035_id_059_p1() -> void:
	await MenuStack.show_message("Step through door?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(0, 1)
	# RESET_CAMERA (opcode 0x4C)
	# HIDE_HERO (opcode 0x40)
	AudioDirector.play_sfx(56, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_035_id_059_p2() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(2, 3)
	AudioDirector.play_sfx(56, 8)
	# SET_EVENT_GFX (opcode 0x54)

func run_event_036_id_060_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_037_id_061_p0() -> void:
	AudioDirector.play_sfx(5, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_037_id_061_p1() -> void:
	AudioDirector.play_sfx(15, 8)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(74, 2)
	# BATTLE (opcode 0x30)
	GameRegistry.set_switch(350, true)

func run_event_038_id_062_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(170, false)
	# TELEPORT (opcode 0x01)

func run_event_039_id_063_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	GameRegistry.set_switch(170, true)
	# TELEPORT (opcode 0x01)

func run_event_040_id_064_p0() -> void:
	AudioDirector.play_sfx(5, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_040_id_064_p1() -> void:
	AudioDirector.play_sfx(15, 8)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(74, 2)
	# BATTLE (opcode 0x30)
	GameRegistry.set_switch(351, true)

func run_event_041_id_065_p0() -> void:
	AudioDirector.play_sfx(5, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_041_id_065_p1() -> void:
	AudioDirector.play_sfx(15, 8)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(74, 2)
	# BATTLE (opcode 0x30)
	GameRegistry.set_switch(352, true)

func run_event_042_id_067_p0() -> void:
	pass

func run_event_042_id_067_p1() -> void:
	await MenuStack.show_choices(["Lead the way, Jim", "Follow us, Jim"])
	# END_BRANCH (opcode 0x39)
	GameRegistry.set_switch(215, false)

func run_event_042_id_067_p2() -> void:
	await MenuStack.show_choices(["Lead the way, Jim", "Follow us, Jim"])
	GameRegistry.set_switch(215, true)
	# END_BRANCH (opcode 0x39)

func run_event_042_id_067_p3() -> void:
	await MenuStack.show_message("Tim:\n  Wow, Jim. Thanks!\n\nJim:\n  I think I put my knee out\n...", 0)
	GameRegistry.set_switch(36, true)

func run_event_042_id_067_p4() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	await ScreenFX.wait_psx_frames(3)
	# MOVE_EVENT_TO (opcode 0x50)
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(50, 9)
	await ScreenFX.wait_psx_frames(2)
	# INN_RESTORE (opcode 0x5B)
	AudioDirector.play_sfx(16, 12)
	GameRegistry.set_switch(298, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_042_id_067_p5() -> void:
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_042_id_067_p6() -> void:
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(26, 7)
	GameRegistry.set_switch(39, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_043_id_072_p0() -> void:
	pass

func run_event_043_id_072_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(361, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_043_id_072_p2() -> void:
	AudioDirector.play_sfx(18, 7)
	# BOSS_BATTLE (opcode 0x31)
	AudioDirector.play_sfx(8, 7)
	# TELEPORT (opcode 0x01)

func run_event_043_id_072_p3() -> void:
	pass

func run_event_044_id_073_p0() -> void:
	pass

func run_event_044_id_073_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(362, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_044_id_073_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_044_id_073_p3() -> void:
	pass

func run_event_045_id_074_p0() -> void:
	pass

func run_event_045_id_074_p1() -> void:
	AudioDirector.play_sfx(54, 10)
	GameRegistry.set_switch(90, true)

func run_event_045_id_074_p2() -> void:
	pass

func run_event_046_id_075_p0() -> void:
	await ScreenFX.wait_psx_frames(7)
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(170, false)

func run_event_046_id_075_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	AudioDirector.play_sfx(74, 2)
	# SET_EVENT_DIR (opcode 0x4E)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Jim:\n  Woah!\n\nTim, hand me my mop, por\nfavor.", 0)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_FACING (opcode 0x49)
	# CALL_EVENT (opcode 0x0F)

func run_event_047_id_076_p0() -> void:
	pass

func run_event_047_id_076_p1() -> void:
	AudioDirector.play_sfx(74, 2)
	# SET_EVENT_GFX (opcode 0x54)
	# BATTLE (opcode 0x30)
	GameRegistry.set_switch(33, true)

func run_event_048_id_081_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_048_id_081_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	# REVIVE_ALL (opcode 0x27)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_049_id_085_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_049_id_085_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	# REVIVE_ALL (opcode 0x27)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_050_id_056_p0() -> void:
	pass

func run_event_050_id_056_p1() -> void:
	# INN_RESTORE (opcode 0x5B)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_051_id_067_p0() -> void:
	pass

func run_event_051_id_067_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	GameRegistry.add_item(30, 1)
	await MenuStack.show_message("You found:\n     a Lava Soap Ring!", 0)

func run_event_052_id_075_p0() -> void:
	pass

func run_event_052_id_075_p1() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	# BATTLE (opcode 0x30)
	pass

func run_event_053_id_065_p0() -> void:
	pass

func run_event_053_id_065_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n   A new Dust Pan Blade!", 0)
	GameRegistry.add_item(127, 1)

func run_event_054_id_072_p0() -> void:
	pass

func run_event_054_id_072_p1() -> void:
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("You found:\n   A new Broom Handle!", 0)
	GameRegistry.add_item(121, 1)

func run_event_055_id_066_p0() -> void:
	pass

func run_event_055_id_066_p1() -> void:
	AudioDirector.play_sfx(74, 2)
	# SET_EVENT_GFX (opcode 0x54)
	# BATTLE (opcode 0x30)

func run_event_056_id_010_p0() -> void:
	pass

func run_event_056_id_010_p1() -> void:
	GameRegistry.set_switch(304, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_057_id_010_p0() -> void:
	pass

func run_event_057_id_010_p1() -> void:
	GameRegistry.set_switch(303, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_058_id_010_p0() -> void:
	pass

func run_event_058_id_010_p1() -> void:
	GameRegistry.set_switch(301, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_059_id_010_p0() -> void:
	pass

func run_event_059_id_010_p1() -> void:
	GameRegistry.set_switch(302, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_060_id_015_p0() -> void:
	pass

func run_event_060_id_015_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(28, 10)
	await MenuStack.show_message("CA-CHING! You found 200 in\nChange!", 0)
	GameRegistry.change_currency(200)

func run_event_061_id_011_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_062_id_055_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_062_id_055_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	# REVIVE_ALL (opcode 0x27)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_063_id_038_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_063_id_038_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	# REVIVE_ALL (opcode 0x27)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_064_id_038_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_064_id_038_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(382, true)
	# REVIVE_ALL (opcode 0x27)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_065_id_041_p0() -> void:
	pass

func run_event_065_id_041_p1() -> void:
	pass

func run_event_066_id_053_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_067_id_017_p0() -> void:
	pass

func run_event_067_id_017_p1() -> void:
	pass

func run_event_068_id_051_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_069_id_069_p0() -> void:
	pass

func run_event_070_id_069_p0() -> void:
	pass

func run_event_071_id_069_p0() -> void:
	pass

func run_event_072_id_069_p0() -> void:
	pass

func run_event_073_id_069_p0() -> void:
	pass

func run_event_074_id_069_p0() -> void:
	pass

func run_event_075_id_069_p0() -> void:
	pass

func run_event_076_id_069_p0() -> void:
	pass

func run_event_077_id_069_p0() -> void:
	pass

func run_event_078_id_069_p0() -> void:
	pass

func run_event_079_id_069_p0() -> void:
	pass

func run_event_080_id_069_p0() -> void:
	pass

func run_event_081_id_014_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_082_id_014_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_083_id_035_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_083_id_035_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	# REVIVE_ALL (opcode 0x27)
	# TELEPORT (opcode 0x01)

func run_event_084_id_021_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_085_id_021_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_086_id_021_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_086_id_021_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	# REVIVE_ALL (opcode 0x27)
	# TELEPORT (opcode 0x01)

func run_event_087_id_021_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_087_id_021_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	# REVIVE_ALL (opcode 0x27)
	# TELEPORT (opcode 0x01)

func run_event_088_id_057_p0() -> void:
	pass

func run_event_089_id_057_p0() -> void:
	pass

func run_event_090_id_124_p0() -> void:
	pass

func run_event_091_id_016_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_091_id_016_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	# REVIVE_ALL (opcode 0x27)
	# TELEPORT (opcode 0x01)

func run_event_092_id_008_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_092_id_008_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	# REVIVE_ALL (opcode 0x27)
	# TELEPORT (opcode 0x01)

func run_event_093_id_008_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_093_id_008_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	# REVIVE_ALL (opcode 0x27)
	# TELEPORT (opcode 0x01)

func run_event_094_id_008_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_094_id_008_p1() -> void:
	AudioDirector.play_sfx(36, 7)
	# REVIVE_ALL (opcode 0x27)
	# TELEPORT (opcode 0x01)
