extends Node2D
## Generated PS1 RPG Maker map script for Map 10: Grind

@export var map_id: int = 10
@export var map_name: String = "Grind"
@export var bgm_id: int = 6
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SLOW_DOWN (opcode 0x19)
	# SET_SCREEN_TINT (opcode 0x0C)
	pass

func run_event_000_id_000_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	# RAND_BRANCH_3 (opcode 0x38)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Trash", 0)
	GameRegistry.add_item(134, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("XLRubberBands!", 0)
	GameRegistry.add_item(87, 1)
	GameRegistry.add_item(87, 1)
	GameRegistry.add_item(87, 1)
	GameRegistry.add_item(87, 1)
	GameRegistry.add_item(87, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("Mountain Dew!", 0)
	GameRegistry.add_item(62, 1)

func run_event_001_id_001_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_002_id_002_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_002_id_002_p1() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	AudioDirector.play_sfx(71, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(71, 7)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(62, 11)
	await MenuStack.show_message("It's still locked.", 0)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(71, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(71, 7)
	await ScreenFX.wait_psx_frames(5)
	# CALL_EVENT (opcode 0x0F)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_003_id_003_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_003_id_003_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_003_id_003_p4() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(131, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_003_id_003_p5() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(131, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_003_id_003_p6() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(131, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_003_id_003_p7() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_004_id_004_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_004_id_004_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(118, true)
	# TELEPORT (opcode 0x01)

func run_event_005_id_005_p0() -> void:
	await MenuStack.show_message("The way is blocked by this\npile of DUST.", 0)

func run_event_006_id_012_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_007_id_013_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_008_id_014_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_009_id_017_p0() -> void:
	pass

func run_event_009_id_017_p1() -> void:
	pass

func run_event_009_id_017_p2() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_LEFT (opcode 0x53)
	# MOVE_EVENT_TO (opcode 0x50)
	await ScreenFX.flash_screen()
	# TURN_RIGHT (opcode 0x52)
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Scientist:\n  Oh, thank-you, THANK-YOU!\nThe spread of D4M has been\nhalted. However, I would\nlike to make sure that the\ncontamination has not\nreached the FILTER ROOMS.\n  Here, take this -", 0)
	AudioDirector.play_sfx(57, 10)
	await MenuStack.show_message("You recieved the -\n\nSFO & SFW FILTER ROOM key!", 0)
	GameRegistry.add_item(55, 1)
	await MenuStack.show_message("Scientist:\n This key will let you into\nthe SFO & SFW FILTER ROOM.\nIf you discover any signs\nof D4M contamination,\nplease come tell me. I'll\nbe in my lab.\n\n            Cone-itchy-one.", 0)
	# MOVE_EVENT_TO (opcode 0x50)
	AudioDirector.play_bgm(8)
	# CALL_EVENT (opcode 0x0F)

func run_event_009_id_017_p3() -> void:
	pass

func run_event_010_id_018_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(126, true)
	# TELEPORT (opcode 0x01)

func run_event_010_id_018_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("Door is locked.\n         It says:\n  'SFO & SFW FILTER ROOM\"", 0)

func run_event_011_id_019_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_011_id_019_p1() -> void:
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
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(324, true)

func run_event_011_id_019_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_012_id_020_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_013_id_021_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_013_id_021_p1() -> void:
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
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(325, true)

func run_event_013_id_021_p2() -> void:
	await MenuStack.show_message("This door will not open.\nIt says:\n       'FILTER ROOM\"", 0)

func run_event_014_id_022_p0() -> void:
	AudioDirector.play_sfx(55, 10)

func run_event_014_id_022_p1() -> void:
	GameRegistry.set_switch(296, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_014_id_022_p2() -> void:
	AudioDirector.play_sfx(23, 18)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_015_id_024_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_015_id_024_p1() -> void:
	AudioDirector.play_sfx(34, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(34, 12)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_016_id_025_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_017_id_028_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_018_id_031_p0() -> void:
	GameRegistry.set_switch(138, true)
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_018_id_031_p1() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_019_id_032_p0() -> void:
	pass

func run_event_019_id_032_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_019_id_032_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_019_id_032_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_019_id_032_p4() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(133, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_019_id_032_p5() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(133, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_019_id_032_p6() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(133, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_019_id_032_p7() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_020_id_033_p0() -> void:
	AudioDirector.play_sfx(54, 8)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_021_id_034_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_022_id_035_p0() -> void:
	pass

func run_event_022_id_035_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_022_id_035_p2() -> void:
	GameRegistry.set_switch(268, false)
	# CALL_EVENT (opcode 0x0F)

func run_event_022_id_035_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_022_id_035_p4() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(132, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_022_id_035_p5() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(132, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_022_id_035_p6() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(132, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_022_id_035_p7() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_023_id_036_p0() -> void:
	await MenuStack.show_message("Towing a trash can already!", 0)

func run_event_023_id_036_p1() -> void:
	await MenuStack.show_message("Set free?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(268, false)
	GameRegistry.add_item(133, -1)
	GameRegistry.add_item(132, -1)
	GameRegistry.add_item(131, -1)
	# END_BRANCH (opcode 0x39)

func run_event_023_id_036_p2() -> void:
	GameRegistry.set_switch(331, true)
	await MenuStack.show_message("A wild TRASH CAN!\nWrangle and haul it in with\na HOOK.", 0)

func run_event_023_id_036_p3() -> void:
	await MenuStack.show_message("\n           GRIND", 4)
	GameRegistry.set_switch(119, false)

func run_event_023_id_036_p4() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(49, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("You Hooked it!", 0)
	GameRegistry.set_switch(268, true)

func run_event_023_id_036_p5() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(21, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(67, 8)
	# CHANGE_HP (opcode 0x24)
	await MenuStack.show_message("You were not victorious.\nHP -5", 0)

func run_event_023_id_036_p6() -> void:
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("  A beam of sunlight has\npenetrated the gloom, re-\nstoring your vitality.", 0)
	# CURE_STATUS (opcode 0x2A)
	# CHANGE_HP (opcode 0x24)
	# CHANGE_MP (opcode 0x25)

func run_event_024_id_037_p0() -> void:
	pass

func run_event_025_id_038_p0() -> void:
	AudioDirector.play_sfx(15, 8)
	AudioDirector.play_sfx(15, 7)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(15, 6)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(15, 5)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(15, 4)
	await ScreenFX.wait_psx_frames(16)
	AudioDirector.play_sfx(15, 3)

func run_event_025_id_038_p1() -> void:
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(24, 8)
	await MenuStack.show_message("The 6 PUMPS must be deacti-\nvated in the CORRECT ORDER!", 0)
	GameRegistry.set_switch_range(132, 137, false)

func run_event_026_id_045_p0() -> void:
	pass

func run_event_026_id_045_p1() -> void:
	pass

func run_event_027_id_046_p0() -> void:
	pass

func run_event_027_id_046_p1() -> void:
	pass

func run_event_028_id_047_p0() -> void:
	pass

func run_event_028_id_047_p1() -> void:
	pass

func run_event_029_id_048_p0() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(277, true)
	GameRegistry.add_item(133, -1)
	# END_BRANCH (opcode 0x39)

func run_event_029_id_048_p1() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(276, true)
	GameRegistry.add_item(132, -1)
	# END_BRANCH (opcode 0x39)

func run_event_029_id_048_p2() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(275, true)
	GameRegistry.add_item(131, -1)
	# END_BRANCH (opcode 0x39)

func run_event_029_id_048_p3() -> void:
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

func run_event_029_id_048_p4() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 13)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(134, -1)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +25!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_029_id_048_p5() -> void:
	await MenuStack.show_message("\n      Grind Dumpster", 0)

func run_event_030_id_052_p0() -> void:
	pass

func run_event_030_id_052_p1() -> void:
	await MenuStack.show_message("\n         PUMP  # 1\n\nDeactivate?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(132, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_030_id_052_p2() -> void:
	pass

func run_event_031_id_053_p0() -> void:
	pass

func run_event_031_id_053_p1() -> void:
	await MenuStack.show_message("\n         PUMP  # 2\n\nDeactivate?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(133, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_031_id_053_p2() -> void:
	await MenuStack.show_message("\n         PUMP  # 2\n\nDeactivate?", 0)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_031_id_053_p3() -> void:
	pass

func run_event_032_id_055_p0() -> void:
	pass

func run_event_032_id_055_p1() -> void:
	await MenuStack.show_message("\n         PUMP  # 4\n\nDeactivate?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(135, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_032_id_055_p2() -> void:
	await MenuStack.show_message("\n         PUMP  # 4\n\nDeactivate?", 0)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_032_id_055_p3() -> void:
	pass

func run_event_033_id_056_p0() -> void:
	pass

func run_event_033_id_056_p1() -> void:
	await MenuStack.show_message("\n         PUMP  # 3\n\nDeactivate?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(134, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_033_id_056_p2() -> void:
	await MenuStack.show_message("\n         PUMP  # 3\n\nDeactivate?", 0)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_033_id_056_p3() -> void:
	pass

func run_event_034_id_057_p0() -> void:
	pass

func run_event_034_id_057_p1() -> void:
	await MenuStack.show_message("\n         PUMP  # 5\n\nDeactivate?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(136, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_034_id_057_p2() -> void:
	await MenuStack.show_message("\n         PUMP  # 5\n\nDeactivate?", 0)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_034_id_057_p3() -> void:
	pass

func run_event_035_id_058_p0() -> void:
	pass

func run_event_035_id_058_p1() -> void:
	await MenuStack.show_message("\n         PUMP  # 6\n\nDeactivate?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(15, 8)
	AudioDirector.play_sfx(15, 7)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(15, 6)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(15, 5)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(15, 4)
	await ScreenFX.wait_psx_frames(16)
	AudioDirector.play_sfx(15, 3)
	GameRegistry.set_switch(137, true)
	# SET_EVENT_GFX (opcode 0x54)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Tim:\n   Well, looks like that\ndid it.\nColby:\n   Can I go home now?", 0)
	AudioDirector.play_bgm(32)
	AudioDirector.set_bgm_tempo_index(13)
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_035_id_058_p2() -> void:
	await MenuStack.show_message("\n         PUMP  # 5\n\nDeactivate?", 0)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_035_id_058_p3() -> void:
	pass

func run_event_036_id_065_p0() -> void:
	GameRegistry.set_switch(163, true)
	# TELEPORT (opcode 0x01)

func run_event_037_id_068_p0() -> void:
	GameRegistry.set_switch(163, true)
	# TELEPORT (opcode 0x01)

func run_event_038_id_069_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	GameRegistry.set_switch(453, true)
	# TELEPORT (opcode 0x01)

func run_event_038_id_069_p1() -> void:
	AudioDirector.play_sfx(73, 9)
	# CHANGE_HP (opcode 0x24)
	await MenuStack.show_message("You have been bitten by the\n'RED STINGING PLANT OF\nFRUSTRATION\".", 0)
	# TELEPORT (opcode 0x01)

func run_event_039_id_070_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_040_id_071_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_041_id_072_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_042_id_073_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_043_id_074_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_044_id_075_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_045_id_076_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_046_id_077_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_047_id_078_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_048_id_079_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_049_id_080_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_SELF (opcode 0x4F)

func run_event_050_id_081_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	# CHANGE_HP (opcode 0x24)
	await MenuStack.show_message("You have been bitten by the\n'RED STINGING PLANT OF\nFRUSTRATION\".", 0)
	# TELEPORT (opcode 0x01)

func run_event_051_id_082_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_052_id_083_p0() -> void:
	pass

func run_event_052_id_083_p1() -> void:
	await MenuStack.show_message("In the barrel you found:\n\n\n\n        A SMURF!!!", 0)
	AudioDirector.play_sfx(77, 10)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(78, 16)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(73, 8)
	AudioDirector.play_sfx(73, 6)
	AudioDirector.play_sfx(73, 4)
	# BATTLE (opcode 0x30)
	await MenuStack.show_message("You aquired Smurf Urine!", 0)
	# SCREEN_EFFECT (opcode 0x32)
	# LEARN_MAGIC (opcode 0x2B)
	# LEARN_MAGIC (opcode 0x2B)
	# LEARN_MAGIC (opcode 0x2B)
	GameRegistry.set_switch(198, true)

func run_event_053_id_086_p0() -> void:
	pass

func run_event_053_id_086_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_054_id_087_p0() -> void:
	pass

func run_event_054_id_087_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(2, 1)

func run_event_055_id_090_p0() -> void:
	pass

func run_event_055_id_090_p1() -> void:
	pass

func run_event_056_id_092_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# OPEN_SAVE_MENU (opcode 0x3F)
	# END_BRANCH (opcode 0x39)

func run_event_057_id_097_p0() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	await MenuStack.show_message("  There's a folder here.\n\n\n It's a schematic drawing\n showing the locations of\n the 6 PUMPS.\nStudy it carefully.", 0)
	await MenuStack.show_message("The PUMPS must be deactiva-\nted in this sequence for\ntotal shutdown.", 4)
	await MenuStack.show_message("        3           2\n6       5\n               4         1", 4)
	await MenuStack.show_message("If this sequence is not\nfollowed, the system will\nreset.", 4)

func run_event_058_id_016_p0() -> void:
	pass

func run_event_058_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found: Cherry Soda!", 0)
	GameRegistry.add_item(49, 1)

func run_event_059_id_016_p0() -> void:
	pass

func run_event_059_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(63, 1)

func run_event_060_id_016_p0() -> void:
	pass

func run_event_060_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(62, 1)

func run_event_061_id_016_p0() -> void:
	pass

func run_event_061_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(48, 1)

func run_event_062_id_006_p0() -> void:
	pass

func run_event_062_id_006_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_063_id_035_p0() -> void:
	pass

func run_event_063_id_035_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_064_id_035_p0() -> void:
	pass

func run_event_064_id_035_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_065_id_033_p0() -> void:
	pass

func run_event_065_id_033_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found 'Crib Key #2\"!", 0)
	GameRegistry.add_item(66, 1)

func run_event_066_id_032_p0() -> void:
	pass

func run_event_066_id_032_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n   A new Dust Mop Hilt!", 0)
	GameRegistry.add_item(124, 1)

func run_event_067_id_006_p0() -> void:
	pass

func run_event_067_id_006_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_068_id_006_p0() -> void:
	pass

func run_event_068_id_006_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_069_id_080_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_SELF (opcode 0x4F)

func run_event_070_id_080_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_SELF (opcode 0x4F)

func run_event_071_id_080_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_SELF (opcode 0x4F)

func run_event_072_id_080_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_SELF (opcode 0x4F)

func run_event_073_id_048_p0() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(277, true)
	GameRegistry.add_item(133, -1)
	# END_BRANCH (opcode 0x39)

func run_event_073_id_048_p1() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(276, true)
	GameRegistry.add_item(132, -1)
	# END_BRANCH (opcode 0x39)

func run_event_073_id_048_p2() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(275, true)
	GameRegistry.add_item(131, -1)
	# END_BRANCH (opcode 0x39)

func run_event_073_id_048_p3() -> void:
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

func run_event_073_id_048_p4() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 13)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(134, -1)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +25!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_073_id_048_p5() -> void:
	await MenuStack.show_message("\n      Grind Dumpster", 0)

func run_event_074_id_048_p0() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(277, true)
	GameRegistry.add_item(133, -1)
	# END_BRANCH (opcode 0x39)

func run_event_074_id_048_p1() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(276, true)
	GameRegistry.add_item(132, -1)
	# END_BRANCH (opcode 0x39)

func run_event_074_id_048_p2() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(275, true)
	GameRegistry.add_item(131, -1)
	# END_BRANCH (opcode 0x39)

func run_event_074_id_048_p3() -> void:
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

func run_event_074_id_048_p4() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 13)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(134, -1)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +25!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_074_id_048_p5() -> void:
	await MenuStack.show_message("\n      Grind Dumpster", 0)

func run_event_075_id_048_p0() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(277, true)
	GameRegistry.add_item(133, -1)
	# END_BRANCH (opcode 0x39)

func run_event_075_id_048_p1() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(276, true)
	GameRegistry.add_item(132, -1)
	# END_BRANCH (opcode 0x39)

func run_event_075_id_048_p2() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(268, false)
	GameRegistry.set_switch(275, true)
	GameRegistry.add_item(131, -1)
	# END_BRANCH (opcode 0x39)

func run_event_075_id_048_p3() -> void:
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

func run_event_075_id_048_p4() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 13)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(134, -1)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +25!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_075_id_048_p5() -> void:
	await MenuStack.show_message("\n      Grind Dumpster", 0)

func run_event_076_id_085_p0() -> void:
	pass

func run_event_076_id_085_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_077_id_085_p0() -> void:
	pass

func run_event_077_id_085_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_078_id_005_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_078_id_005_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(118, true)
	# TELEPORT (opcode 0x01)

func run_event_079_id_005_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_079_id_005_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(118, true)
	# TELEPORT (opcode 0x01)

func run_event_080_id_005_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_080_id_005_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(118, true)
	# TELEPORT (opcode 0x01)

func run_event_081_id_005_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_081_id_005_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(118, true)
	# TELEPORT (opcode 0x01)

func run_event_082_id_040_p0() -> void:
	pass

func run_event_083_id_040_p0() -> void:
	pass

func run_event_084_id_040_p0() -> void:
	pass

func run_event_085_id_040_p0() -> void:
	pass

func run_event_086_id_040_p0() -> void:
	pass

func run_event_087_id_040_p0() -> void:
	pass

func run_event_088_id_025_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_089_id_025_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_090_id_014_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_091_id_014_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_092_id_012_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_093_id_012_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_094_id_012_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_095_id_028_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_096_id_028_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_097_id_065_p0() -> void:
	GameRegistry.set_switch(163, true)
	# TELEPORT (opcode 0x01)

func run_event_098_id_065_p0() -> void:
	GameRegistry.set_switch(163, true)
	# TELEPORT (opcode 0x01)
