extends Node2D
## Generated PS1 RPG Maker map script for Map 07: Screw Mach.1

@export var map_id: int = 7
@export var map_name: String = "Screw Mach.1"
@export var bgm_id: int = 7
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# REMOVE_PARTY (opcode 0x46)
	# SET_SCREEN_TINT (opcode 0x0C)
	# MOVE_PARTY_TO (opcode 0x4B)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p0() -> void:
	pass

func run_event_000_id_000_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(271, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_001_id_001_p0() -> void:
	pass

func run_event_001_id_001_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_001_id_001_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(270, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_002_id_002_p0() -> void:
	pass

func run_event_002_id_002_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_002_id_002_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(272, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_004_id_004_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_004_id_004_p1() -> void:
	pass

func run_event_005_id_005_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_006_id_006_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_006_id_006_p1() -> void:
	await MenuStack.show_message("This barrel is blocking the\ndoor to the breakroom. The\nright tool could smash it.", 0)

func run_event_007_id_007_p0() -> void:
	pass

func run_event_007_id_007_p1() -> void:
	GameRegistry.set_switch(46, true)
	GameRegistry.set_switch(81, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_007_id_007_p2() -> void:
	AudioDirector.play_sfx(23, 18)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(81, true)

func run_event_008_id_008_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	# TELEPORT (opcode 0x01)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(36, 8)
	# TELEPORT (opcode 0x01)

func run_event_009_id_009_p1() -> void:
	GameRegistry.set_switch(92, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_010_id_010_p0() -> void:
	AudioDirector.play_sfx(36, 8)
	# TELEPORT (opcode 0x01)

func run_event_010_id_010_p1() -> void:
	GameRegistry.set_switch(91, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_011_id_011_p0() -> void:
	pass

func run_event_011_id_011_p1() -> void:
	pass

func run_event_012_id_012_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_012_id_012_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_012_id_012_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_012_id_012_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_012_id_012_p4() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.set_switch(88, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_012_id_012_p5() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.set_switch(88, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_012_id_012_p6() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.set_switch(88, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_012_id_012_p7() -> void:
	GameRegistry.set_switch(331, true)
	await MenuStack.show_message("A wild TRASH CAN!\nCatch it with a HOOK to\ndeposit trash.", 0)

func run_event_012_id_012_p8() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_012_id_012_p9() -> void:
	pass

func run_event_013_id_013_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_014_id_014_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_015_id_015_p0() -> void:
	AudioDirector.play_sfx(36, 8)
	# TELEPORT (opcode 0x01)

func run_event_015_id_015_p1() -> void:
	GameRegistry.set_switch(93, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_016_id_016_p0() -> void:
	AudioDirector.play_sfx(36, 8)
	# TELEPORT (opcode 0x01)

func run_event_016_id_016_p1() -> void:
	GameRegistry.set_switch(94, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_017_id_017_p0() -> void:
	AudioDirector.play_sfx(36, 8)
	# TELEPORT (opcode 0x01)

func run_event_017_id_017_p1() -> void:
	GameRegistry.set_switch(95, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_018_id_018_p0() -> void:
	pass

func run_event_018_id_018_p1() -> void:
	await MenuStack.show_message("Scurvy:\n  Did you find something?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Scurvy:\n  Let's see...\nHuh...      infine preciso?\nSounds like Italian.\n  Can you take this to\nMolder? I'm going to dig\naround here some more.", 0)
	# END_BRANCH (opcode 0x39)

func run_event_018_id_018_p2() -> void:
	await MenuStack.show_message("Scurvy:\n  That Japanese scientist\nwas kind enough to give me\na key to this room.\n  Help me search for clues.", 0)

func run_event_018_id_018_p3() -> void:
	pass

func run_event_019_id_019_p0() -> void:
	AudioDirector.play_sfx(36, 8)
	# TELEPORT (opcode 0x01)

func run_event_020_id_020_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_021_id_021_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	# SET_HERO_FACING (opcode 0x49)
	# TELEPORT (opcode 0x01)

func run_event_022_id_022_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_023_id_023_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_024_id_024_p0() -> void:
	pass

func run_event_024_id_024_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(85, true)

func run_event_025_id_025_p0() -> void:
	await MenuStack.show_message("This door needs a Piano Key\nto open.", 0)

func run_event_026_id_028_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_026_id_028_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(117, true)
	# TELEPORT (opcode 0x01)

func run_event_027_id_029_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_027_id_029_p1() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 13)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(134, -1)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +25!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_027_id_029_p2() -> void:
	await MenuStack.show_message("\n  Screw-Machine Dumpster", 0)

func run_event_028_id_033_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Trash", 0)
	GameRegistry.add_item(134, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Cheetos", 0)
	GameRegistry.add_item(37, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Rubber Bands!", 0)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Nutrients!", 0)
	GameRegistry.add_item(8, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Skittles +2", 0)
	GameRegistry.add_item(36, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(76, 7)
	await MenuStack.show_message("a Greasy Rag", 0)
	GameRegistry.add_item(140, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Doritos!", 0)
	GameRegistry.add_item(38, 1)

func run_event_028_id_033_p1() -> void:
	await MenuStack.show_message("\n      SCREW - MACHINE", 4)
	GameRegistry.set_switch(113, false)

func run_event_029_id_034_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_030_id_035_p0() -> void:
	pass

func run_event_030_id_035_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Scurvy:\n  Thank you very much.", 0)
	# INN_RESTORE (opcode 0x5B)
	# SET_HERO_FACING (opcode 0x49)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(174, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_030_id_035_p2() -> void:
	pass

func run_event_031_id_036_p0() -> void:
	pass

func run_event_031_id_036_p1() -> void:
	pass

func run_event_031_id_036_p2() -> void:
	await MenuStack.show_message("There's a folder in this\nfile cabinet.\n  It says: 'K.F.B.B.U.P.\"", 0)
	await MenuStack.show_choices(["Open it.", "Don't open it."])
	AudioDirector.play_bgm(4)
	await MenuStack.show_message("Inside you found a detailed\ndrawing of what appears to\nbe a ball-bearing. In addi-\ntion to an inner and outer\nring, it has a third MIDDLE\nring.\nThe words: 'INFINE PRECISO\"\nare written at the bottom\nof the page.", 0)
	AudioDirector.play_bgm(7)
	GameRegistry.add_item(23, 1)
	AudioDirector.play_bgm(7)
	# END_BRANCH (opcode 0x39)

func run_event_032_id_037_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_032_id_037_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_032_id_037_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_032_id_037_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_032_id_037_p4() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.set_switch(274, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_032_id_037_p5() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.set_switch(274, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_032_id_037_p6() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.set_switch(274, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_032_id_037_p7() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_032_id_037_p8() -> void:
	pass

func run_event_033_id_038_p0() -> void:
	GameRegistry.set_switch(86, true)
	GameRegistry.set_switch(88, true)
	# TELEPORT (opcode 0x01)

func run_event_033_id_038_p1() -> void:
	GameRegistry.set_switch(86, true)
	# TELEPORT (opcode 0x01)

func run_event_033_id_038_p2() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_033_id_038_p3() -> void:
	pass

func run_event_034_id_040_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_034_id_040_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("This door is locked.\nIt says:  'Spindle Lab\".", 0)

func run_event_035_id_041_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_036_id_042_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_036_id_042_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("This door is locked.\n   It says:\n  'Grease Research Lab\".", 0)

func run_event_037_id_043_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_038_id_045_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_038_id_045_p1() -> void:
	await MenuStack.show_message("Scientist:\n  Pardon me, I forgot you\nwould need this -", 0)
	GameRegistry.add_item(83, 1)
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You got a KEY!!", 0)
	await MenuStack.show_message("Scientist:\n   But, if anyone asks, you\ndidn't get it from me, OK?", 0)

func run_event_038_id_045_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_038_id_045_p3() -> void:
	await MenuStack.show_message("Scientist:\n  I hope this works. By\nneutralizing the poison of\nthe D4M grease in the\nFilter Room, the contamina-\ntion should have stopped.\nTHANK YOU!!!\n\n\nTim:\n  Aren't you forgetting\nsomething?\nScientist:\n Hmmm?         - Oh, right.\nThe explanation.\n  All I can say is-\ncheck the Q.C. lab...", 0)
	GameRegistry.set_switch(364, true)

func run_event_038_id_045_p4() -> void:
	await MenuStack.show_message("Scientist:\n Need some antidote to take\nto the Filter Room?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_bgm(32)
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(7)
	# END_BRANCH (opcode 0x39)

func run_event_038_id_045_p5() -> void:
	await MenuStack.show_message("Scientist:\n  Well, was the Filter Room\ncontaminated?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Scientist:\n  No... That means...  that\nthe whole factory must be\ncontaminated!\n  Our only hope is to dump\nsome of this antidote into\nthe Filter Room pools.\n That should neutralize the\npoison.\nTim:\n  Why would NSK condone the\nuse of such a hazardous\nsubstance?\n\n\nScientist:\n I'm sorry, I can't discuss\nthat. It's TOP SECRET.\nTim:\n  C'mon, I think we deserve\nto know.\nScientist:\n  I'll tell you what, if\nyou take the antidote to\nthe Filter Room and dump\nsome into each of the 6\npools, then maybe I'll ex-\nplain it.", 0)
	GameRegistry.set_switch(300, true)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Scientist:\n  That's a relief - HEY!\nwhat's that on your shoes?", 0)

func run_event_038_id_045_p6() -> void:
	await MenuStack.show_message("Scientist:\n  Need some antidote?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_bgm(32)
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(7)
	await MenuStack.show_message("Scientist:\n  Please use this Antidote\nif you are poisoned, or if\nsomeone else you find has\nbeen exposed to contamina-\ntion.", 0)
	# END_BRANCH (opcode 0x39)

func run_event_038_id_045_p7() -> void:
	pass

func run_event_039_id_047_p0() -> void:
	await MenuStack.show_message(" The cover of this notebook\nsays:\n  'New Grease Experiments\"\n     Will you read it?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.fade_screen_tint(7, 48, 48, 48)
	AudioDirector.play_bgm(29)
	AudioDirector.set_bgm_tempo_index(5)
	await MenuStack.show_message("8/1 -\n  'New grease arrived to\nClarinda plant for tests.\nCode: D4M\"\n\n8/7 -\n  'Initial testing success-\nful, however, some employ-\nees have complained about\nside-effects. Further study\nrequired.\"\n\n\n8/15 -\n   'There appears to be a\nconnection between D4M and\noutbreaks of skin rashes,\nlesions, mutations and even\npsychotic behavior.\nRequesting termination of\ntesting.\"\n\n8/16 -\n  'Request for termination\nof D4M testing denied. Will\nproceed with final stage.\nHowever, I will continue to\nwork on antidote.\"\n\n8/18 -\n  'Employee #686 has\nvolunteered to handle final\ninsertion of D4M, and per-\nform Spin Test.\"", 3)
	AudioDirector.play_bgm(7)
	# SET_SCREEN_TINT (opcode 0x0C)
	await ScreenFX.fade_screen_tint(1, 72, 152, 80)
	# END_BRANCH (opcode 0x39)

func run_event_040_id_048_p0() -> void:
	pass

func run_event_040_id_048_p1() -> void:
	pass

func run_event_041_id_049_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_041_id_049_p1() -> void:
	await MenuStack.show_message("Unlock shortcut to the\nScrew-Machine break room?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(12, true)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_042_id_050_p0() -> void:
	pass

func run_event_042_id_050_p1() -> void:
	pass

func run_event_043_id_051_p0() -> void:
	pass

func run_event_043_id_051_p1() -> void:
	pass

func run_event_043_id_051_p2() -> void:
	await MenuStack.show_message("  On the desk you found a\nsmall vial containing a\nstrange fluid.\nWill you take it?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You got:  The Antidote!", 0)
	GameRegistry.add_item(77, 1)
	# END_BRANCH (opcode 0x39)

func run_event_044_id_053_p0() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 13)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(134, -1)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +25!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_044_id_053_p1() -> void:
	await MenuStack.show_message("Set free?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(274, false)
	GameRegistry.set_switch(88, false)
	# END_BRANCH (opcode 0x39)

func run_event_044_id_053_p2() -> void:
	await MenuStack.show_message("Collect trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(3, 10)
	await MenuStack.show_message("Deposit Bag of Trash first.", 0)
	# END_BRANCH (opcode 0x39)

func run_event_044_id_053_p3() -> void:
	AudioDirector.play_sfx(55, 9)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(45, 10)
	GameRegistry.add_item(130, 1)
	# SLOW_DOWN (opcode 0x19)
	await MenuStack.show_message("Party Encumbered.", 0)

func run_event_044_id_053_p4() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(49, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("You Hooked it!", 0)

func run_event_044_id_053_p5() -> void:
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

func run_event_044_id_053_p6() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found: Pure Energy!", 0)
	GameRegistry.add_item(63, 1)

func run_event_044_id_053_p7() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(21, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(67, 8)
	# CHANGE_HP (opcode 0x24)
	await MenuStack.show_message("You were not victorious.\nHP -5", 0)

func run_event_044_id_053_p8() -> void:
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("  A beam of sunlight has\npenetrated the gloom, re-\nstoring your vitality.", 0)
	# CURE_STATUS (opcode 0x2A)
	# CHANGE_HP (opcode 0x24)
	# CHANGE_MP (opcode 0x25)

func run_event_045_id_055_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	GameRegistry.set_switch(451, true)
	# TELEPORT (opcode 0x01)

func run_event_046_id_056_p0() -> void:
	AudioDirector.play_sfx(7, 8)
	GameRegistry.set_switch(163, true)
	# TELEPORT (opcode 0x01)

func run_event_047_id_057_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(105, true)
	# TELEPORT (opcode 0x01)

func run_event_047_id_057_p1() -> void:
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

func run_event_048_id_058_p0() -> void:
	AudioDirector.play_sfx(7, 8)
	# TELEPORT (opcode 0x01)

func run_event_049_id_059_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_049_id_059_p1() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(27, true)

func run_event_050_id_060_p0() -> void:
	pass

func run_event_050_id_060_p1() -> void:
	await MenuStack.show_message("This pile of dirt needs\nSWEPT up.", 0)

func run_event_051_id_061_p0() -> void:
	AudioDirector.play_sfx(55, 10)

func run_event_051_id_061_p1() -> void:
	GameRegistry.set_switch(46, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_051_id_061_p2() -> void:
	pass

func run_event_052_id_009_p0() -> void:
	pass

func run_event_052_id_009_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found:  Mountain Dew!", 0)
	GameRegistry.add_item(62, 1)

func run_event_053_id_072_p0() -> void:
	pass

func run_event_053_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_054_id_072_p0() -> void:
	pass

func run_event_054_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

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

func run_event_057_id_009_p0() -> void:
	pass

func run_event_057_id_009_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_058_id_009_p0() -> void:
	pass

func run_event_058_id_009_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_059_id_006_p0() -> void:
	pass

func run_event_059_id_006_p1() -> void:
	await MenuStack.show_message("You found a cheap, flimsy,\naluminum Dust Pan!", 0)
	AudioDirector.play_sfx(76, 7)
	GameRegistry.add_item(113, 1)

func run_event_060_id_035_p0() -> void:
	pass

func run_event_060_id_035_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_061_id_035_p0() -> void:
	pass

func run_event_061_id_035_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_062_id_018_p0() -> void:
	pass

func run_event_062_id_018_p1() -> void:
	# BATTLE (opcode 0x30)
	# SET_EVENT_GFX (opcode 0x54)
	# SCREEN_EFFECT (opcode 0x32)
	AudioDirector.play_sfx(75, 10)
	GameRegistry.add_item(81, 1)
	await MenuStack.show_message("  Hooray!!\nCheck your inventory for a\nsuprise!", 0)

func run_event_063_id_062_p0() -> void:
	pass

func run_event_063_id_062_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n    A new Wet Mop Head!", 0)
	GameRegistry.add_item(117, 1)

func run_event_064_id_002_p0() -> void:
	pass

func run_event_064_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(379, true)

func run_event_065_id_050_p0() -> void:
	pass

func run_event_065_id_050_p1() -> void:
	await MenuStack.show_message("Imaginary monkey:\n When you see a grease spot\nnext to a box, that usually\nmeans the box can be moved\nin that direction.", 0)
	AudioDirector.play_sfx(77, 10)

func run_event_066_id_039_p0() -> void:
	pass

func run_event_066_id_039_p1() -> void:
	await MenuStack.show_message("Imaginary monkey:\nYou cannot USE an item when\nit is EQUIPPED.", 0)
	AudioDirector.play_sfx(77, 10)

func run_event_067_id_054_p0() -> void:
	pass

func run_event_067_id_054_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(11, 11)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.add_item(84, -1)

func run_event_068_id_006_p0() -> void:
	pass

func run_event_068_id_006_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_069_id_032_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_069_id_032_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(117, true)
	# TELEPORT (opcode 0x01)

func run_event_070_id_032_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_070_id_032_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(117, true)
	# TELEPORT (opcode 0x01)

func run_event_071_id_032_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_071_id_032_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(117, true)
	# TELEPORT (opcode 0x01)

func run_event_072_id_032_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_072_id_032_p1() -> void:
	GameRegistry.set_switch(114, true)
	GameRegistry.set_switch(117, true)
	# TELEPORT (opcode 0x01)

func run_event_073_id_029_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_073_id_029_p1() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 13)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(134, -1)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +25!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_073_id_029_p2() -> void:
	await MenuStack.show_message("\n  Screw-Machine Dumpster", 0)

func run_event_074_id_027_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_075_id_027_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_076_id_027_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_077_id_027_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)

func run_event_078_id_027_p0() -> void:
	GameRegistry.set_switch(112, true)
	GameRegistry.set_switch(138, false)
	# TELEPORT (opcode 0x01)
