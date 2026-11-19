extends Node2D
## Generated PS1 RPG Maker map script for Map 23: Nether NSK 4

@export var map_id: int = 23
@export var map_name: String = "Nether NSK 4"
@export var bgm_id: int = 24
@export var tileset_atlas: String = "tileset_rec_005.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p0() -> void:
	await PartyCaterpillar.step_sequence(2, 35)
	await PartyCaterpillar.step_sequence(1, 5)
	# RESET_CAMERA (opcode 0x4C)
	await ScreenFX.wait_psx_frames(20)
	# CALL_EVENT (opcode 0x0F)

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(54, 10)
	# SET_EVENT_GFX (opcode 0x54)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(2, 1)
	AudioDirector.play_sfx(55, 10)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(335, false)

func run_event_001_id_001_p1() -> void:
	AudioDirector.play_sfx(54, 10)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(0, 1)
	# RESET_CAMERA (opcode 0x4C)
	# HIDE_HERO (opcode 0x40)
	AudioDirector.play_sfx(55, 10)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, true)
	# TELEPORT (opcode 0x01)

func run_event_001_id_001_p2() -> void:
	await MenuStack.show_message("Only a key of special\n'netherness\" can open this\npassage...", 0)

func run_event_002_id_002_p0() -> void:
	GameRegistry.set_switch(336, true)
	# TELEPORT (opcode 0x01)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	pass

func run_event_004_id_008_p0() -> void:
	pass

func run_event_005_id_009_p0() -> void:
	pass

func run_event_006_id_010_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	# CALL_EVENT (opcode 0x0F)

func run_event_006_id_010_p1() -> void:
	pass

func run_event_007_id_011_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	# CALL_EVENT (opcode 0x0F)

func run_event_007_id_011_p1() -> void:
	pass

func run_event_008_id_012_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	# CALL_EVENT (opcode 0x0F)

func run_event_008_id_012_p1() -> void:
	pass

func run_event_009_id_013_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	# CALL_EVENT (opcode 0x0F)

func run_event_009_id_013_p1() -> void:
	pass

func run_event_010_id_014_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	# CALL_EVENT (opcode 0x0F)

func run_event_010_id_014_p1() -> void:
	pass

func run_event_011_id_015_p0() -> void:
	pass

func run_event_011_id_015_p1() -> void:
	pass

func run_event_012_id_016_p0() -> void:
	AudioDirector.play_sfx(26, 8)

func run_event_013_id_021_p0() -> void:
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(7)
	await ScreenFX.flash_screen()

func run_event_014_id_022_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	# HIDE_HERO (opcode 0x40)
	# MOVE_PARTY_TO (opcode 0x4B)
	# RESET_CAMERA (opcode 0x4C)
	AudioDirector.play_sfx(45, 10)
	# SHOW_HERO (opcode 0x41)

func run_event_015_id_023_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	# HIDE_HERO (opcode 0x40)
	# MOVE_PARTY_TO (opcode 0x4B)
	# RESET_CAMERA (opcode 0x4C)
	AudioDirector.play_sfx(45, 10)
	# SHOW_HERO (opcode 0x41)

func run_event_016_id_024_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	# HIDE_HERO (opcode 0x40)
	# MOVE_PARTY_TO (opcode 0x4B)
	# RESET_CAMERA (opcode 0x4C)
	AudioDirector.play_sfx(45, 10)
	# SHOW_HERO (opcode 0x41)

func run_event_017_id_025_p0() -> void:
	AudioDirector.play_sfx(26, 8)

func run_event_018_id_026_p0() -> void:
	pass

func run_event_019_id_027_p0() -> void:
	GameRegistry.set_switch(288, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_020_id_028_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	# HIDE_HERO (opcode 0x40)
	# MOVE_PARTY_TO (opcode 0x4B)
	# RESET_CAMERA (opcode 0x4C)
	AudioDirector.play_sfx(45, 10)
	# SHOW_HERO (opcode 0x41)

func run_event_021_id_029_p0() -> void:
	pass

func run_event_022_id_030_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	# CALL_EVENT (opcode 0x0F)

func run_event_022_id_030_p1() -> void:
	pass

func run_event_023_id_031_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	# CALL_EVENT (opcode 0x0F)

func run_event_023_id_031_p1() -> void:
	pass

func run_event_024_id_032_p0() -> void:
	AudioDirector.play_sfx(51, 7)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()

func run_event_024_id_032_p1() -> void:
	pass

func run_event_025_id_033_p0() -> void:
	AudioDirector.play_sfx(26, 8)

func run_event_026_id_034_p0() -> void:
	AudioDirector.play_sfx(26, 8)

func run_event_027_id_035_p0() -> void:
	AudioDirector.play_sfx(26, 8)

func run_event_028_id_039_p0() -> void:
	pass

func run_event_029_id_045_p0() -> void:
	pass

func run_event_029_id_045_p1() -> void:
	pass

func run_event_030_id_048_p0() -> void:
	GameRegistry.set_switch(336, false)

func run_event_031_id_050_p0() -> void:
	pass

func run_event_031_id_050_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_032_id_051_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(282, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_032_id_051_p1() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(38, 13)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SHOW_PORTRAIT (opcode 0x42)
	# CHANGE_HP (opcode 0x24)
	await ScreenFX.wait_psx_frames(5)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)

func run_event_033_id_056_p0() -> void:
	pass

func run_event_034_id_059_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(283, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_034_id_059_p1() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(38, 13)
	await PartyCaterpillar.step_sequence(2, 1)
	# SHOW_PORTRAIT (opcode 0x42)
	# CHANGE_HP (opcode 0x24)
	await ScreenFX.wait_psx_frames(5)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)

func run_event_035_id_060_p0() -> void:
	pass

func run_event_035_id_060_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_036_id_064_p0() -> void:
	pass

func run_event_036_id_064_p1() -> void:
	await MenuStack.show_message("You found an empty pail.\nWill you take it?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.add_item(53, 1)
	GameRegistry.set_switch(289, true)
	# END_BRANCH (opcode 0x39)

func run_event_037_id_065_p0() -> void:
	await MenuStack.show_message("Fill empty pail with water?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.add_item(53, -1)
	GameRegistry.add_item(52, 1)
	# END_BRANCH (opcode 0x39)

func run_event_037_id_065_p1() -> void:
	await MenuStack.show_message("A WELL?\n   That only raises MORE\nquestions.", 0)

func run_event_038_id_069_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	# HIDE_HERO (opcode 0x40)
	# MOVE_PARTY_TO (opcode 0x4B)
	# RESET_CAMERA (opcode 0x4C)
	AudioDirector.play_sfx(45, 10)
	# SHOW_HERO (opcode 0x41)

func run_event_039_id_070_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	# HIDE_HERO (opcode 0x40)
	# MOVE_PARTY_TO (opcode 0x4B)
	# RESET_CAMERA (opcode 0x4C)
	AudioDirector.play_sfx(45, 10)
	# SHOW_HERO (opcode 0x41)

func run_event_040_id_071_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	# HIDE_HERO (opcode 0x40)
	# MOVE_PARTY_TO (opcode 0x4B)
	# RESET_CAMERA (opcode 0x4C)
	AudioDirector.play_sfx(45, 10)
	# SHOW_HERO (opcode 0x41)

func run_event_041_id_072_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	# HIDE_HERO (opcode 0x40)
	# MOVE_PARTY_TO (opcode 0x4B)
	# RESET_CAMERA (opcode 0x4C)
	AudioDirector.play_sfx(45, 10)
	# SHOW_HERO (opcode 0x41)

func run_event_042_id_073_p0() -> void:
	await PartyCaterpillar.step_sequence(2, 35)
	await PartyCaterpillar.step_sequence(1, 5)
	# RESET_CAMERA (opcode 0x4C)
	AudioDirector.play_sfx(54, 10)
	# SET_EVENT_GFX (opcode 0x54)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(2, 1)
	await PartyCaterpillar.step_sequence(3, 3)
	AudioDirector.play_sfx(55, 10)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, false)
	await MenuStack.show_message("\n ANTI-REALM of ANTIFRICTION", 4)

func run_event_042_id_073_p1() -> void:
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(0, 1)
	# RESET_CAMERA (opcode 0x4C)
	# HIDE_HERO (opcode 0x40)
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, true)
	# TELEPORT (opcode 0x01)

func run_event_042_id_073_p2() -> void:
	AudioDirector.play_sfx(6, 10)
	# RESET_CAMERA (opcode 0x4C)
	# TELEPORT (opcode 0x01)

func run_event_042_id_073_p3() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(12, 8)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(3, 4)
	# INN_RESTORE (opcode 0x5B)
	await MenuStack.show_message("Colby:\n   Um...What just happened?\n\nJames:\n   We got sucked through a\nwormhole to -       uhhh...\nTim:\n   I don't think we're in\nNSK anymore.\nCraig:\n   I don't think we're in\nIOWA anymore.", 0)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(32, 7)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Tim:\n   Shhh! I hear something.", 0)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Voice:\n   Is everything going ac-\ncording to plan?\nOther voice:\n   Yes, your army is nearly\ncompleted.\nVoice:\n Good. Soon nothing will be\nable to stop my conquest.\nWait! Who's that?!", 0)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Other voice:\n   They must have slipped\nthrough an unstable worm-\nhole - or something!\n\n\nVoice:\n   How many times do I have\nto tell you:\nGuard those tele-portals!\nUse the weapons I stole\nfrom the janitor!\nOther voice:\n   Um, about that, I was\nmeaning to tell you, we've\nlost some...", 0)
	AudioDirector.play_sfx(31, 7)
	await MenuStack.show_message("Voice:\n   WHAT?!!!!", 0)
	AudioDirector.play_sfx(33, 10)
	await ScreenFX.fade_to_black()
	GameRegistry.set_switch(213, true)

func run_event_043_id_074_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_044_id_075_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_045_id_076_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_046_id_077_p0() -> void:
	AudioDirector.play_sfx(18, 7)
	# BOSS_BATTLE (opcode 0x31)
	AudioDirector.play_sfx(8, 7)
	GameRegistry.set_switch(336, true)
	# TELEPORT (opcode 0x01)

func run_event_047_id_078_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_048_id_079_p0() -> void:
	await MenuStack.show_message("Tim:\nIf only there was something\nwe could use to extinguish\nthese flame spurts...", 0)

func run_event_049_id_016_p0() -> void:
	pass

func run_event_049_id_016_p1() -> void:
	AudioDirector.play_sfx(54, 7)
	GameRegistry.set_switch(279, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_050_id_016_p0() -> void:
	pass

func run_event_050_id_016_p1() -> void:
	AudioDirector.play_sfx(54, 7)
	GameRegistry.set_switch(280, true)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_051_id_057_p0() -> void:
	pass

func run_event_051_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found Skittles!\nAnd Doritos!", 0)
	GameRegistry.add_item(36, 1)
	GameRegistry.add_item(38, 1)

func run_event_052_id_009_p0() -> void:
	pass

func run_event_052_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(62, 1)

func run_event_053_id_009_p0() -> void:
	pass

func run_event_053_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(62, 1)

func run_event_054_id_009_p0() -> void:
	pass

func run_event_054_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(63, 1)

func run_event_055_id_009_p0() -> void:
	pass

func run_event_055_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(63, 1)

func run_event_056_id_009_p0() -> void:
	pass

func run_event_056_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(63, 1)

func run_event_057_id_057_p0() -> void:
	pass

func run_event_057_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found Mini-Muffins!\nAnd Nutrients!", 0)
	GameRegistry.add_item(9, 1)
	GameRegistry.add_item(8, 1)

func run_event_058_id_009_p0() -> void:
	pass

func run_event_058_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(48, 1)

func run_event_059_id_050_p0() -> void:
	pass

func run_event_059_id_050_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_060_id_050_p0() -> void:
	pass

func run_event_060_id_050_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_061_id_050_p0() -> void:
	pass

func run_event_061_id_050_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_062_id_050_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(282, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_062_id_050_p1() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(38, 13)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SHOW_PORTRAIT (opcode 0x42)
	# CHANGE_HP (opcode 0x24)
	await ScreenFX.wait_psx_frames(5)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_061_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(283, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_063_id_061_p1() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(38, 13)
	await PartyCaterpillar.step_sequence(2, 1)
	# SHOW_PORTRAIT (opcode 0x42)
	# CHANGE_HP (opcode 0x24)
	await ScreenFX.wait_psx_frames(5)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)

func run_event_064_id_061_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(283, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_064_id_061_p1() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(38, 13)
	await PartyCaterpillar.step_sequence(2, 1)
	# SHOW_PORTRAIT (opcode 0x42)
	# CHANGE_HP (opcode 0x24)
	await ScreenFX.wait_psx_frames(5)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)

func run_event_065_id_061_p0() -> void:
	AudioDirector.play_sfx(41, 11)
	GameRegistry.set_switch(283, true)
	GameRegistry.add_item(52, -1)
	GameRegistry.add_item(53, 1)

func run_event_065_id_061_p1() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(38, 13)
	await PartyCaterpillar.step_sequence(2, 1)
	# SHOW_PORTRAIT (opcode 0x42)
	# CHANGE_HP (opcode 0x24)
	await ScreenFX.wait_psx_frames(5)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)

func run_event_066_id_061_p0() -> void:
	pass

func run_event_066_id_061_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_067_id_061_p0() -> void:
	pass

func run_event_067_id_061_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_068_id_061_p0() -> void:
	pass

func run_event_068_id_061_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_069_id_005_p0() -> void:
	pass

func run_event_070_id_005_p0() -> void:
	pass

func run_event_071_id_005_p0() -> void:
	pass

func run_event_072_id_040_p0() -> void:
	pass

func run_event_073_id_040_p0() -> void:
	pass

func run_event_074_id_040_p0() -> void:
	pass

func run_event_075_id_040_p0() -> void:
	pass

func run_event_076_id_040_p0() -> void:
	pass

func run_event_077_id_040_p0() -> void:
	pass

func run_event_078_id_004_p0() -> void:
	pass

func run_event_078_id_004_p1() -> void:
	pass

func run_event_079_id_055_p0() -> void:
	pass

func run_event_080_id_055_p0() -> void:
	pass

func run_event_081_id_055_p0() -> void:
	pass

func run_event_082_id_055_p0() -> void:
	pass

func run_event_083_id_058_p0() -> void:
	pass

func run_event_084_id_058_p0() -> void:
	pass

func run_event_085_id_046_p0() -> void:
	pass

func run_event_086_id_046_p0() -> void:
	pass

func run_event_087_id_020_p0() -> void:
	pass

func run_event_088_id_020_p0() -> void:
	pass

func run_event_089_id_020_p0() -> void:
	pass

func run_event_090_id_020_p0() -> void:
	pass

func run_event_091_id_000_p0() -> void:
	pass

func run_event_092_id_000_p0() -> void:
	pass
