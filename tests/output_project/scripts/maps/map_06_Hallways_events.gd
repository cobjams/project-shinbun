extends Node2D
## Generated PS1 RPG Maker map script for Map 06: Hallways

@export var map_id: int = 6
@export var map_name: String = "Hallways"
@export var bgm_id: int = 8
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	pass

func run_event_000_id_000_p0() -> void:
	# HIDE_HERO (opcode 0x40)
	pass

func run_event_001_id_003_p0() -> void:
	pass

func run_event_002_id_007_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_003_id_010_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_003_id_010_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(116, true)
	# TELEPORT (opcode 0x01)

func run_event_004_id_012_p0() -> void:
	GameRegistry.set_switch(113, true)
	# TELEPORT (opcode 0x01)

func run_event_005_id_018_p0() -> void:
	AudioDirector.play_sfx(43, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_006_id_019_p0() -> void:
	AudioDirector.play_sfx(43, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_007_id_020_p0() -> void:
	AudioDirector.play_sfx(43, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_008_id_021_p0() -> void:
	AudioDirector.play_sfx(43, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_009_id_022_p0() -> void:
	AudioDirector.play_sfx(11, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(5)
	await PartyCaterpillar.step_sequence(2, 1)
	# TELEPORT (opcode 0x01)

func run_event_010_id_024_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_011_id_025_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_012_id_026_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_013_id_027_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_014_id_028_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_015_id_029_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_016_id_030_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_016_id_030_p1() -> void:
	await MenuStack.show_message("Unlock shortcut to the\nOFFICE?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(337, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_017_id_031_p0() -> void:
	AudioDirector.play_sfx(11, 9)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(0, 5)
	AudioDirector.play_sfx(11, 10)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(401, false)

func run_event_017_id_031_p1() -> void:
	AudioDirector.play_sfx(11, 9)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(2, 5)
	AudioDirector.play_sfx(11, 10)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(401, true)

func run_event_017_id_031_p2() -> void:
	AudioDirector.play_sfx(11, 9)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(0, 4)
	AudioDirector.play_sfx(11, 10)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(401, false)

func run_event_017_id_031_p3() -> void:
	AudioDirector.play_sfx(11, 9)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(2, 4)
	AudioDirector.play_sfx(11, 10)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(401, true)

func run_event_018_id_035_p0() -> void:
	pass

func run_event_018_id_035_p1() -> void:
	AudioDirector.set_bgm_tempo_index(14)
	await MenuStack.show_message("Scientist:\n  Hello again. Can you help\nme?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Scientist:\n   Good! D4M grease has\ndrained into the waste oil\nlines beneath GRIND.\n\nThere are 6 PUMPS located\nthroughout GRIND.  To stop\nthe spread of D4M contami-\nnation all of them need to\nbe turned off.\nBut, they must be deactiva-\nted in proper sequence or\nthe system will reset.\n\n\nThe first is here...", 0)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(20)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Scientist:\n  Please hurry! If the con-\ntamination reaches the\nFILTER ROOM -\n\n Well, let's just pray that\nit doesn't.", 0)
	AudioDirector.play_bgm(8)
	AudioDirector.set_bgm_tempo_index(10)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(140, true)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Scientist:\n   OHHH, OHHH!", 0)

func run_event_018_id_035_p2() -> void:
	AudioDirector.play_bgm(32)
	AudioDirector.set_bgm_tempo_index(20)
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_LEFT (opcode 0x53)
	# INN_RESTORE (opcode 0x5B)
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_LEFT (opcode 0x53)
	# TURN_LEFT (opcode 0x53)
	# TURN_RIGHT (opcode 0x52)
	await MenuStack.show_message("Scientist:\n   OH NO!!\nThe contamination is\nspreading!\n  Will this madness never\ncease?!", 0)
	GameRegistry.set_switch(139, true)
	await ScreenFX.flash_screen()

func run_event_018_id_035_p3() -> void:
	pass

func run_event_019_id_036_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_020_id_042_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_021_id_043_p0() -> void:
	AudioDirector.play_bgm(15)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.fade_screen_tint(7, 48, 48, 48)
	AudioDirector.set_bgm_tempo_index(2)
	# SET_BGM_REVERB (opcode 0x15)
	await MenuStack.show_message("SUPERVISOR REPORT -\nSteve Huddle\n\n7/21 -\n   'Today the meeting with\nCorporate Executives really\nstressed me out. The\nconstant criticism wears on\nmy nerves like metal on the\npavement of my soul - I'm\njust sick of it.\"\n\n            -----\n\n8/15 -\n   'There's a very strange\nmood in the plant today.\nEveryone seems depressed\nand no one talked during\nbreak. 8 employees went\nhome sick including 2\nsupervisors. Oh well, I\nfeel fine.\"\n\n           ----\n\n8/27 -\n   'I feel awful. My skin\nkeeps itching and the\nnausea is overwhelming. I\nneed to find a quiet place\nto continue my work. I keep\nhearing screams, and the\nsmell of decay...\nI need to get out.\"", 3)
	await MenuStack.show_message("            -----\n8/? -\n   'What's... happening...\nto ME? -\nTheY locked DOOrs!\n\n   Must get out -\n\n                 GET OUT...\n\n\n           ....!", 3)
	# SET_SCREEN_TINT (opcode 0x0C)
	await ScreenFX.fade_screen_tint(1, 72, 152, 80)
	AudioDirector.play_bgm(8)
	AudioDirector.set_bgm_tempo_index(10)
	# SET_BGM_REVERB (opcode 0x15)

func run_event_022_id_044_p0() -> void:
	pass

func run_event_022_id_044_p1() -> void:
	pass

func run_event_023_id_045_p0() -> void:
	await MenuStack.show_message("Enter the TOOL ROOM?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_024_id_046_p0() -> void:
	# MOVE_PARTY_TO (opcode 0x4B)
	# INN_RESTORE (opcode 0x5B)
	# MOVE_PARTY_TO (opcode 0x4B)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_025_id_047_p0() -> void:
	await ScreenFX.flash_screen()
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_025_id_047_p1() -> void:
	await ScreenFX.wait_psx_frames(10)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(369, true)
	AudioDirector.play_bgm(8)
	# CALL_EVENT (opcode 0x0F)

func run_event_025_id_047_p2() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message("Molder:\n  I guess he was over ex-\nposed to the contamination.", 0)
	await MenuStack.show_message("Scurvy:\n  I have to find the source\nof that poison before more\npeople fall victim to its\nhorrendously mutagenic\neffects.", 0)
	# CALL_EVENT (opcode 0x0F)

func run_event_025_id_047_p3() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_025_id_047_p4() -> void:
	await MenuStack.show_message("Man:\n   Thanks for finding my\npartner.  I guess I should\nintroduce myself.\n My name is Molder and this\nis my partner Scurvy. We're\nF.B.I agents.", 0)
	AudioDirector.play_bgm(12)
	AudioDirector.set_bgm_tempo_index(14)
	await MenuStack.show_message("Tim:\n   WOW!", 0)

func run_event_025_id_047_p5() -> void:
	await MenuStack.show_message("Man:\n  Have you seen my partner?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Man:\n  Please tell her to come\nquickly!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_025_id_047_p6() -> void:
	await MenuStack.show_message("Man:\n I need to get my partner's\nopinion on that. If you see\na red-haired woman, tell\nher to meet me here.", 0)

func run_event_025_id_047_p7() -> void:
	await MenuStack.show_message("Man:\n  There is some seriously\nbizarre stuff going on\nhere.\n  Look at that.", 0)
	# SET_EVENT_DIR (opcode 0x4E)
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(329, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_025_id_047_p8() -> void:
	pass

func run_event_026_id_048_p0() -> void:
	pass

func run_event_026_id_048_p1() -> void:
	pass

func run_event_026_id_048_p2() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	AudioDirector.play_bgm(4)
	AudioDirector.set_bgm_tempo_index(8)
	await MenuStack.show_message("Plant Manager:\n  How did you know about\nthat?\nTim:\n  I uhhh...\n\nPlant Manager:\n  It doesn't matter...\nThe Device is...    ummm...\n It's ummm...\n              ...it's g-", 0)
	await ScreenFX.wait_psx_frames(7)
	await MenuStack.show_message("...gone...\n             ...uhhhg...\n...No...        not again-", 0)
	AudioDirector.play_sfx(65, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(54, 10)
	# TURN_RIGHT (opcode 0x52)
	AudioDirector.play_sfx(55, 10)
	# TURN_LEFT (opcode 0x53)
	AudioDirector.play_sfx(45, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)

func run_event_026_id_048_p3() -> void:
	AudioDirector.play_sfx(26, 11)
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	# CALL_EVENT (opcode 0x0F)

func run_event_026_id_048_p4() -> void:
	await MenuStack.show_message("Plant Manager:\n  Thanks! Man, I'm getting\nout of here!\nTim:\n  Where are you going?\n\nPlant Manager:\n  I don't know...\n                 ...Mexico?", 0)
	# CALL_EVENT (opcode 0x0F)

func run_event_026_id_048_p5() -> void:
	await MenuStack.show_message("Use Antidote?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.add_item(77, -1)
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(20)
	AudioDirector.play_sfx(76, 10)
	GameRegistry.set_switch(338, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_026_id_048_p6() -> void:
	await MenuStack.show_message("...Uugghh...", 2)

func run_event_026_id_048_p7() -> void:
	AudioDirector.play_sfx(54, 10)
	# TURN_RIGHT (opcode 0x52)
	AudioDirector.play_sfx(55, 10)
	# TURN_LEFT (opcode 0x53)
	AudioDirector.play_sfx(54, 10)
	# TURN_RIGHT (opcode 0x52)
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_026_id_048_p8() -> void:
	pass

func run_event_027_id_049_p0() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_027_id_049_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(369, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_027_id_049_p2() -> void:
	await ScreenFX.flash_screen()
	# SET_EVENT_DIR (opcode 0x4E)
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Scurvy:\n  STOP! FEDERAL AGENTS!\n\n I'm sorry, but we need to\nask you some questions.", 0)
	await MenuStack.show_message("Tim:\n  Yeah! Like, what about\nthe 'Device?\"", 0)
	AudioDirector.play_bgm(0)
	await ScreenFX.wait_psx_frames(20)
	# CALL_EVENT (opcode 0x0F)

func run_event_027_id_049_p3() -> void:
	await MenuStack.show_message("Scurvy:\n  Molder thinks that blob\nis intelligent. Does it\nlook intelligent to you?", 0)

func run_event_027_id_049_p4() -> void:
	await MenuStack.show_message("Scurvy:\n  Where's Molder?", 0)

func run_event_027_id_049_p5() -> void:
	pass

func run_event_028_id_050_p0() -> void:
	await MenuStack.show_message("Ewwww...", 1)

func run_event_028_id_050_p1() -> void:
	pass

func run_event_029_id_053_p0() -> void:
	pass

func run_event_029_id_053_p1() -> void:
	pass

func run_event_030_id_054_p0() -> void:
	pass

func run_event_030_id_054_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	# REVIVE_ALL (opcode 0x27)

func run_event_031_id_056_p0() -> void:
	pass

func run_event_032_id_057_p0() -> void:
	await MenuStack.show_message(" 'Trans-dimesional Worm-\n   holes for Dummies\"", 4)

func run_event_033_id_058_p0() -> void:
	await MenuStack.show_message(" 'How to Create Portals in\nthe Fabric of Space Using 5\nOrdinary Household Objects\nand 1 Hypothetical Device\"", 4)

func run_event_034_id_060_p0() -> void:
	await MenuStack.show_message("Thank you!", 2)

func run_event_034_id_060_p1() -> void:
	await MenuStack.show_message("Use Antidote?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.add_item(77, -1)
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(20)
	AudioDirector.play_sfx(76, 10)
	GameRegistry.set_switch(498, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_034_id_060_p2() -> void:
	await MenuStack.show_message("...Uugghh...", 2)

func run_event_035_id_061_p0() -> void:
	await MenuStack.show_message("Thank you!", 2)

func run_event_035_id_061_p1() -> void:
	await MenuStack.show_message("Use Antidote?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.add_item(77, -1)
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(20)
	AudioDirector.play_sfx(76, 10)
	GameRegistry.set_switch(77, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_035_id_061_p2() -> void:
	await MenuStack.show_message("...Uugghh...", 2)

func run_event_036_id_062_p0() -> void:
	await MenuStack.show_choices(["Shop", "Play a game", "Exit"])
	AudioDirector.play_bgm(25)
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(8)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)
	# ELSE_BRANCH (opcode 0x3A)

func run_event_036_id_062_p1() -> void:
	await MenuStack.show_message("Crib Keeper:\n  Welcome to my crib.\nHow can I help you?", 0)
	await MenuStack.show_choices(["Shop", "Play a game", "Exit"])
	AudioDirector.play_bgm(25)
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(8)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)
	# ELSE_BRANCH (opcode 0x3A)

func run_event_036_id_062_p2() -> void:
	await MenuStack.show_message("Use Antidote?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.add_item(77, -1)
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(20)
	AudioDirector.play_sfx(76, 10)
	GameRegistry.set_switch(363, true)
	# SET_EVENT_GFX (opcode 0x54)
	await MenuStack.show_message("Crib Keeper:\n  Thank you for curing me!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_036_id_062_p3() -> void:
	await MenuStack.show_message("Help me!", 2)

func run_event_037_id_063_p0() -> void:
	GameRegistry.set_switch(401, false)
	# TELEPORT (opcode 0x01)

func run_event_038_id_066_p0() -> void:
	pass

func run_event_039_id_067_p0() -> void:
	await MenuStack.show_message("\n   Old vending machine", 4)
	AudioDirector.play_bgm(25)
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(4)

func run_event_040_id_069_p0() -> void:
	# SET_HERO_FACING (opcode 0x49)
	AudioDirector.play_sfx(26, 7)
	GameRegistry.set_switch(401, true)
	# TELEPORT (opcode 0x01)

func run_event_041_id_075_p0() -> void:
	await MenuStack.show_message("Crib Keeper:\n  OK! The game is called:\n'Find the Keys for My Crib\"\n It's simple.\nJust go around the place\nlooking for keys.\nI'll give you a hint:\nThey're numbered 1 to 6 and\nthey're hidden.", 0)
	await MenuStack.show_message(" The only rule is that you\nmust keep whatever you find\nbehind the locked gates.\n But here's the best part:\nIt's free!!\nThat's right, it won't cost\nyou anything to play!\n\n         Except perhaps...\n            ...your lives.\n\n\n\n    AAHA HA HA HA HA HA!", 0)

func run_event_041_id_075_p1() -> void:
	await MenuStack.show_message("You found:", 0)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("A Grease Visor!", 0)
	GameRegistry.add_item(13, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Trash", 0)
	GameRegistry.add_item(134, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Nutrients!", 0)
	GameRegistry.add_item(8, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Doritos", 0)
	GameRegistry.add_item(38, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(76, 7)
	await MenuStack.show_message("Decroded red gloves", 0)
	GameRegistry.add_item(45, 1)

func run_event_041_id_075_p2() -> void:
	await MenuStack.show_message("\n     HALLWAYS of NSK", 4)
	GameRegistry.set_switch(112, false)

func run_event_042_id_078_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_043_id_079_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_044_id_081_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_045_id_084_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_046_id_087_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_047_id_094_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_048_id_095_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_049_id_055_p0() -> void:
	pass

func run_event_049_id_055_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_050_id_072_p0() -> void:
	pass

func run_event_050_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_051_id_072_p0() -> void:
	pass

func run_event_051_id_072_p1() -> void:
	await MenuStack.show_message("You found a grimy, heavily-\nused Broom!", 0)
	AudioDirector.play_sfx(30, 13)
	GameRegistry.add_item(105, 1)

func run_event_052_id_072_p0() -> void:
	pass

func run_event_052_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_053_id_057_p0() -> void:
	pass

func run_event_053_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	GameRegistry.add_item(65, -1)

func run_event_054_id_057_p0() -> void:
	pass

func run_event_054_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	GameRegistry.add_item(66, -1)

func run_event_055_id_057_p0() -> void:
	pass

func run_event_055_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	GameRegistry.add_item(67, -1)

func run_event_056_id_057_p0() -> void:
	pass

func run_event_056_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	GameRegistry.add_item(68, -1)

func run_event_057_id_057_p0() -> void:
	pass

func run_event_057_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	GameRegistry.add_item(69, -1)

func run_event_058_id_057_p0() -> void:
	pass

func run_event_058_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	GameRegistry.add_item(70, -1)

func run_event_059_id_057_p0() -> void:
	pass

func run_event_059_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	AudioDirector.play_bgm(20)
	await MenuStack.show_message("You got the 'HEAT-TREAT\nOVER-ALLS\"!!\n\nAt last, you can don the\narmor of a WARRIOR!", 0)
	GameRegistry.add_item(64, 1)

func run_event_060_id_057_p0() -> void:
	pass

func run_event_060_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You got the:\n   'Shipping & Receiving\n        Office Key\"!!", 0)
	GameRegistry.add_item(46, 1)

func run_event_061_id_090_p0() -> void:
	pass

func run_event_061_id_090_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found 'Crib Key #6\"!", 0)
	GameRegistry.add_item(70, 1)

func run_event_062_id_006_p0() -> void:
	pass

func run_event_062_id_006_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_063_id_070_p0() -> void:
	pass

func run_event_063_id_070_p1() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	# BATTLE (opcode 0x30)
	pass

func run_event_064_id_057_p0() -> void:
	pass

func run_event_064_id_057_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You got the:\n    'No-slip Shoes\"!!\n\nWith these equipped, your\nenemies will tremble!\n\nAlso, you will be able to\nwalk over slippery floors!", 0)
	GameRegistry.add_item(24, 1)

func run_event_065_id_057_p0() -> void:
	pass

func run_event_065_id_057_p1() -> void:
	await MenuStack.show_message("Avoiding Awkward Encounters\n- Keys to Navigating\nConflict in the Workplace", 4)
	await MenuStack.show_message("Will you read this manual?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_bgm(29)
	AudioDirector.set_bgm_tempo_index(12)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await ScreenFX.wait_psx_frames(40)
	await ScreenFX.fade_screen_tint(7, 72, 152, 80)
	# SET_SCREEN_TINT (opcode 0x0C)
	AudioDirector.play_bgm(8)
	AudioDirector.set_bgm_tempo_index(10)
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("You learned -\n         SIDESTEP!", 0)
	# LEARN_MAGIC (opcode 0x2B)
	# END_BRANCH (opcode 0x39)

func run_event_066_id_016_p0() -> void:
	pass

func run_event_066_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found:\n  a Sturdy Leather Belt!\n\nThis accessory will enhance\nyour AGILITY and prevent\naccidental depantsings.", 0)
	GameRegistry.add_item(100, 1)

func run_event_067_id_006_p0() -> void:
	pass

func run_event_067_id_006_p1() -> void:
	await MenuStack.show_message("You found a HAZMAT suit!", 0)
	AudioDirector.play_sfx(76, 7)
	GameRegistry.add_item(89, 1)

func run_event_068_id_035_p0() -> void:
	pass

func run_event_068_id_035_p1() -> void:
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("  A beam of sunlight has\npenetrated the gloom, re-\nstoring your vitality.", 0)
	# CURE_STATUS (opcode 0x2A)
	# CHANGE_HP (opcode 0x24)
	# CHANGE_MP (opcode 0x25)

func run_event_069_id_072_p0() -> void:
	pass

func run_event_069_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_070_id_072_p0() -> void:
	pass

func run_event_070_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_071_id_055_p0() -> void:
	pass

func run_event_071_id_055_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	# REVIVE_ALL (opcode 0x27)

func run_event_072_id_055_p0() -> void:
	pass

func run_event_072_id_055_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	# REVIVE_ALL (opcode 0x27)

func run_event_073_id_055_p0() -> void:
	pass

func run_event_073_id_055_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	# REVIVE_ALL (opcode 0x27)

func run_event_074_id_055_p0() -> void:
	pass

func run_event_074_id_055_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	# REVIVE_ALL (opcode 0x27)

func run_event_075_id_055_p0() -> void:
	pass

func run_event_075_id_055_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	# REVIVE_ALL (opcode 0x27)

func run_event_076_id_055_p0() -> void:
	pass

func run_event_076_id_055_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(1, 1)
	# REVIVE_ALL (opcode 0x27)

func run_event_077_id_011_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_077_id_011_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(116, true)
	# TELEPORT (opcode 0x01)

func run_event_078_id_011_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_078_id_011_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(116, true)
	# TELEPORT (opcode 0x01)

func run_event_079_id_011_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_079_id_011_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(116, true)
	# TELEPORT (opcode 0x01)

func run_event_080_id_011_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_080_id_011_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(116, true)
	# TELEPORT (opcode 0x01)

func run_event_081_id_084_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_082_id_084_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_083_id_094_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_084_id_094_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_085_id_079_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_086_id_078_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_087_id_095_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_088_id_095_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_089_id_040_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_090_id_040_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_091_id_040_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_092_id_040_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_093_id_012_p0() -> void:
	GameRegistry.set_switch(113, true)
	# TELEPORT (opcode 0x01)

func run_event_094_id_012_p0() -> void:
	GameRegistry.set_switch(113, true)
	# TELEPORT (opcode 0x01)

func run_event_095_id_012_p0() -> void:
	GameRegistry.set_switch(113, true)
	# TELEPORT (opcode 0x01)

func run_event_096_id_012_p0() -> void:
	GameRegistry.set_switch(113, true)
	# TELEPORT (opcode 0x01)

func run_event_097_id_012_p0() -> void:
	GameRegistry.set_switch(113, true)
	# TELEPORT (opcode 0x01)
