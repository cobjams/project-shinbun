extends Node2D
## Generated PS1 RPG Maker map script for Map 12: Q.C.

@export var map_id: int = 12
@export var map_name: String = "Q.C."
@export var bgm_id: int = 8
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	pass

func run_event_000_id_000_p0() -> void:
	await MenuStack.show_message("There's a desk calendar\nhere. Will you examine it?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("It indicates that a 'grease\ninsertion\" was scheduled\nyesterday for 'K.F.B.B.U.P.\n6000\"", 0)
	# END_BRANCH (opcode 0x39)

func run_event_001_id_005_p0() -> void:
	pass

func run_event_001_id_005_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(2, 1)
	# REVIVE_ALL (opcode 0x27)

func run_event_002_id_006_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_002_id_006_p1() -> void:
	await MenuStack.show_message("Scurvy:\n  I'll go check it out,\nMolder.", 0)
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	# CALL_EVENT (opcode 0x0F)

func run_event_002_id_006_p2() -> void:
	await MenuStack.show_message("Scurvy:\n  I believe I've found the\nsource of the contamina-\ntion. It looks as if some-\none deliberately spilled a\nhighly toxic grease outside\nQ.C.", 0)

func run_event_002_id_006_p3() -> void:
	pass

func run_event_003_id_007_p0() -> void:
	pass

func run_event_003_id_007_p1() -> void:
	await MenuStack.show_message("half-a-Craig:\n   Hey Tim, I'm good at\ncleaning up grease.\nLet me get that for you.", 0)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_FACING (opcode 0x49)
	# REMOVE_PARTY (opcode 0x46)
	GameRegistry.set_switch(159, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_003_id_007_p2() -> void:
	pass

func run_event_004_id_008_p0() -> void:
	pass

func run_event_004_id_008_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_004_id_008_p2() -> void:
	pass

func run_event_005_id_009_p0() -> void:
	pass

func run_event_005_id_009_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_005_id_009_p2() -> void:
	pass

func run_event_006_id_012_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_007_id_013_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_008_id_014_p0() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_009_id_015_p0() -> void:
	AudioDirector.play_bgm(24)
	await ScreenFX.wait_psx_frames(5)
	await MenuStack.show_message("Tim:\n  OH NO! We're being pulled\nin!", 0)
	AudioDirector.play_sfx(5, 10)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	AudioDirector.play_sfx(5, 10)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	# SET_HERO_FACING (opcode 0x49)
	AudioDirector.play_sfx(5, 10)
	# MOVE_PARTY_TO (opcode 0x4B)
	# RESET_CAMERA (opcode 0x4C)
	AudioDirector.play_sfx(36, 10)
	# HIDE_HERO (opcode 0x40)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(7, 8)
	GameRegistry.set_switch(182, true)
	GameRegistry.set_switch(126, true)
	GameRegistry.add_item(83, -1)
	# TELEPORT (opcode 0x01)

func run_event_009_id_015_p1() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Molder:\n   I knew it! The creation\nof this device has caused\nsmall holes in space-time!\nAnd here's the proof.\n\nWhy is Scurvy never here to\nsee these things?!", 0)
	AudioDirector.play_sfx(26, 13)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(209, true)
	GameRegistry.set_switch(214, false)
	# CALL_EVENT (opcode 0x0F)

func run_event_009_id_015_p2() -> void:
	await MenuStack.show_message("Molder:\n  Hmmm...   who could have\nthe key?", 0)

func run_event_009_id_015_p3() -> void:
	await MenuStack.show_message("Molder:\n   What do you have there?", 0)
	await MenuStack.show_choices(["Show Drawing.", "Don't show it."])
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("Molder:\n  Hmmm.  It looks like some\nkind of ball-bearing.", 0)
	await MenuStack.show_message("James:\n   Duh.", 0)
	await MenuStack.show_message("Tim:\n   Yeah.  I could have told\nyou that.", 0)
	await MenuStack.show_message("James:\n   But what could be so\nspecial about this one ball\nbearing?", 0)
	await MenuStack.show_message("Tim:\n   K.F.B.B.U.P.  I wonder\nwhat that stands for.", 0)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	await ScreenFX.wait_psx_frames(10)
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message("Molder:\n   We might be able to find\nout if we could just get\ninto this file cabinet.\nUnfortunately, it's locked.\nDo you know someone who\nmight have a key?", 0)
	GameRegistry.add_item(23, -1)
	GameRegistry.set_switch(214, true)
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	# END_BRANCH (opcode 0x39)

func run_event_009_id_015_p4() -> void:
	await MenuStack.show_message("Molder:\n  You should help Scurvy in\nthe SPINDLE LAB. I'm going\nto stay here and watch for\nspace-time anomalies.\n\nAvoid the toxic grease\nspill outside Q.C. It's the\nsource of the contamination", 0)
	AudioDirector.play_bgm(8)

func run_event_009_id_015_p5() -> void:
	await MenuStack.show_message("Molder:\n  I found a desk calendar\nthat had something sched-\nuled for yesterday called:\n   'Grease Insertion for\n     K.F.B.B.U.P. 6000\"\nWhatever that means...\n\n\nThere might be some helpful\ninformation in the SPINDLE\nLAB.", 0)
	GameRegistry.set_switch(127, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_009_id_015_p6() -> void:
	pass

func run_event_010_id_016_p0() -> void:
	await MenuStack.show_message("Enter the GREASE ROOM?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_011_id_018_p0() -> void:
	pass

func run_event_011_id_018_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_011_id_018_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_012_id_019_p0() -> void:
	pass

func run_event_012_id_019_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_013_id_020_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_014_id_021_p0() -> void:
	pass

func run_event_014_id_021_p1() -> void:
	AudioDirector.play_sfx(54, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# MOVE_EVENT_TO (opcode 0x50)
	await ScreenFX.wait_psx_frames(10)
	# MOVE_EVENT_TO (opcode 0x50)
	# CALL_EVENT (opcode 0x0F)

func run_event_014_id_021_p2() -> void:
	GameRegistry.set_switch(327, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_014_id_021_p3() -> void:
	AudioDirector.play_bgm(0)
	AudioDirector.play_sfx(8, 2)
	AudioDirector.play_bgm(15)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(10)
	# CALL_EVENT (opcode 0x0F)

func run_event_014_id_021_p4() -> void:
	await ScreenFX.fade_screen_tint(1, 32, 112, 40)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(5, 16)
	# FLASH_BRIEF (opcode 0x09)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(15)
	AudioDirector.play_sfx(17, 12)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(17, 9)
	# FLASH_BRIEF (opcode 0x09)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(17, 12)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(17, 9)
	# FLASH_BRIEF (opcode 0x09)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(17, 12)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(17, 9)
	# FLASH_BRIEF (opcode 0x09)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(17, 12)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.fade_screen_tint(1, 72, 152, 80)
	await MenuStack.show_message("James:\n   Wow! A WORMHOLE!\n\nTim:\n   How do you know?\n\nJames:\n   Trust me. I know a worm-\nhole when I see one. And\nthat's a wormhole.\n\n\nColby:\n    What's a wormhole?", 0)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(372, true)

func run_event_015_id_022_p0() -> void:
	pass

func run_event_015_id_022_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_015_id_022_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_016_id_023_p0() -> void:
	await MenuStack.show_message("This door is blocked.", 0)

func run_event_017_id_024_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_018_id_025_p0() -> void:
	pass

func run_event_018_id_025_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_019_id_027_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_019_id_027_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_020_id_029_p0() -> void:
	# ADD_PARTY (opcode 0x45)
	await MenuStack.show_message("Tim:\n   Wow! Great job Craig -\ner - half-a-Craig...", 0)
	# REVIVE_ALL (opcode 0x27)
	await MenuStack.show_message("  ...But we shouldn't have\nshook hands.", 0)

func run_event_020_id_029_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(160, true)
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_020_id_029_p2() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_020_id_029_p3() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_020_id_029_p4() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_020_id_029_p5() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_020_id_029_p6() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_020_id_029_p7() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_020_id_029_p8() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_020_id_029_p9() -> void:
	await ScreenFX.flash_screen()
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)

func run_event_020_id_029_p10() -> void:
	pass

func run_event_021_id_030_p0() -> void:
	pass

func run_event_022_id_031_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_022_id_031_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_022_id_031_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_023_id_032_p0() -> void:
	pass

func run_event_023_id_032_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(3, 1)
	# REVIVE_ALL (opcode 0x27)

func run_event_024_id_033_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_024_id_033_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_025_id_034_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# HIDE_HERO (opcode 0x40)
	# MOVE_PARTY_TO (opcode 0x4B)
	# RESET_CAMERA (opcode 0x4C)
	# SHOW_HERO (opcode 0x41)
	GameRegistry.set_switch(161, false)

func run_event_025_id_034_p1() -> void:
	AudioDirector.play_sfx(63, 10)
	# HIDE_HERO (opcode 0x40)
	# MOVE_PARTY_TO (opcode 0x4B)
	# RESET_CAMERA (opcode 0x4C)
	# SHOW_HERO (opcode 0x41)
	GameRegistry.set_switch(161, true)

func run_event_026_id_035_p0() -> void:
	await MenuStack.show_message("Tim:\n  Whoa! I feel kinda funny.", 0)
	# REVIVE_ALL (opcode 0x27)

func run_event_026_id_035_p1() -> void:
	AudioDirector.play_sfx(78, 11)
	await MenuStack.show_message("Jumbo-Roll:\n  WHO DISTURBS MY SLUMBER!?", 0)
	# MOVE_EVENT_TO (opcode 0x50)
	# BATTLE (opcode 0x30)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.add_item(32, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_026_id_035_p2() -> void:
	pass

func run_event_027_id_036_p0() -> void:
	pass

func run_event_027_id_036_p1() -> void:
	await MenuStack.show_message("You found a bucket full of\na strange liquid.\n  Will you drink it?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(12, 10)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	# SET_HERO_GFX (opcode 0x43)
	# INN_RESTORE (opcode 0x5B)
	await MenuStack.show_message("Don't worry. The effects\nwill wear off eventually.", 0)
	# END_BRANCH (opcode 0x39)

func run_event_028_id_037_p0() -> void:
	# RAND_BRANCH_3 (opcode 0x38)
	await MenuStack.show_message("You found:\n         GREASE!!", 0)
	# BATTLE (opcode 0x30)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("You found:\n         GREASE!!", 0)
	# BATTLE (opcode 0x30)
	await MenuStack.show_message("...And a new Dust Mop Head!", 0)
	AudioDirector.play_sfx(46, 10)
	GameRegistry.add_item(123, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n    A new Dust Mop Head!", 0)
	GameRegistry.add_item(123, 1)

func run_event_029_id_038_p0() -> void:
	pass

func run_event_029_id_038_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_030_id_041_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_030_id_041_p1() -> void:
	pass

func run_event_031_id_042_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_031_id_042_p1() -> void:
	pass

func run_event_032_id_043_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_032_id_043_p1() -> void:
	pass

func run_event_033_id_044_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_033_id_044_p1() -> void:
	pass

func run_event_034_id_045_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_034_id_045_p1() -> void:
	pass

func run_event_035_id_046_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_035_id_046_p1() -> void:
	pass

func run_event_036_id_067_p0() -> void:
	pass

func run_event_036_id_067_p1() -> void:
	# REVIVE_ALL (opcode 0x27)
	await PartyCaterpillar.step_sequence(0, 1)

func run_event_037_id_070_p0() -> void:
	pass

func run_event_037_id_070_p1() -> void:
	# REVIVE_ALL (opcode 0x27)
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_038_id_071_p0() -> void:
	pass

func run_event_038_id_071_p1() -> void:
	# REVIVE_ALL (opcode 0x27)
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_039_id_072_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(163, true)
	# TELEPORT (opcode 0x01)

func run_event_040_id_073_p0() -> void:
	await MenuStack.show_message("\n       QUALITY CONTROL", 4)
	GameRegistry.set_switch(161, false)

func run_event_041_id_075_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_042_id_079_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_042_id_079_p1() -> void:
	await MenuStack.show_message("Matt:\n  Well, Tim, Tim, Tim, I\ncan see that our splicing\nDNA hasn't benefited you at\nall. Oh well, no matter,\nlet me expain it to you...\nIt sounds like this\n'Keen- Fine Ball-bearing\nof Ultimate Precision\" is a\nvery strange object indeed.\nIt's based on 'extradimen-\nsional topography\", which\nis a theory that deals with\n5th dimensional objects.\nPut simply, the 'Keen- Fine\nBall-bearing of Ultimate\nPrecision\" is a googleplex-\nahedron - an object posses-\nsing a googleplex of sides\nor facets. Since our uni-\nverse contains less than\nhalf that amount of parti-\ncles, such an object could\nnever exist in our slice of\nspace-time. Instead it oc-\ncupies multiple dimensions\nsimultaneously. In essense\nit is the smoothest object\nin the universe! So smooth\nin fact that it is able to\nslip through holes in\nspace-time and even create\nbaby universes.\nIt's THAT smooth!\n   Is that a sufficient\nexplanation?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Tim:\n   Oh Matt, your wisdom is\nbeyond comprehension.\nMatt:\n   No, no brother Shepherd,\nI am but your humble slave.", 0)
	AudioDirector.play_sfx(58, 8)
	AudioDirector.play_bgm(8)
	await MenuStack.show_message("James:\n   So what did he say?\n\nTim:\n   He basically said that\nthe KEEN-FINE BALL-BEARING\nof ULTIMATE PRECISION is so\nprecise, it can't exist in\nthis universe.\nColby:\n   What about the wormhole?\n\nTim:\n   I guess it was like a\nhole cut in space-time -\nJames:\n   - as a result of the\nspin-test!\nCraig:\n   YEAH!\n\nTim:\n  So, we must have 'fallen\"\ninto another dimention. An\nalternate NSK!\n\n\nColby:\n   Bizzaro NSK!\n\nJames:\n   NETHER-NSK!\n\nCraig:\n   YEAH!", 0)
	await MenuStack.show_message("Tim:\n   I hope we don't have to\ngo there again.", 0)
	GameRegistry.set_switch(194, true)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_042_id_079_p2() -> void:
	await MenuStack.show_choices(["Save steps?", "Call Matt Olsen"])
	# OPEN_SAVE_MENU (opcode 0x3F)
	# END_BRANCH (opcode 0x39)
	await ScreenFX.wait_psx_frames(20)
	AudioDirector.play_sfx(40, 9)
	await ScreenFX.wait_psx_frames(20)
	AudioDirector.play_sfx(40, 9)
	AudioDirector.play_bgm(26)
	await MenuStack.show_message("Matt:\n   Hello?\n\nTim:\n   Hey Matt, this is Tim.\n\nMatt:\n   Hi, Tim! What can I do\nfor ya.\nTim:\n   I was hoping you could\nexplain some strange things\nhappening to us at NSK.\n\n\nMatt:\n   OK. Like what?\n\nTim:\n   Well, it's like this ...", 0)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	AudioDirector.set_bgm_tempo_index(20)
	await ScreenFX.wait_psx_frames(70)
	AudioDirector.set_bgm_tempo_index(10)
	await ScreenFX.fade_screen_tint(7, 72, 152, 80)
	# SET_SCREEN_TINT (opcode 0x0C)
	GameRegistry.set_switch(20, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_042_id_079_p3() -> void:
	await MenuStack.show_message("Save steps?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# OPEN_SAVE_MENU (opcode 0x3F)
	# END_BRANCH (opcode 0x39)

func run_event_043_id_081_p0() -> void:
	pass

func run_event_043_id_081_p1() -> void:
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Tim:\n   Whoa! What the heck!?\n\nJames:\n   That was wierd.\n\nTim:\n   I can only think of one\nperson who might be able to\nexplain to us what just\nhappened.\n\nColby, James, Tim:\n\n        MATT OLSEN!!\nColby:\n   Let's call him. There's\na phone over there.", 0)

func run_event_043_id_081_p2() -> void:
	pass

func run_event_044_id_083_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_045_id_088_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_045_id_088_p1() -> void:
	await MenuStack.show_message("The floor outside this door\nis impassable.", 0)

func run_event_046_id_089_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_047_id_090_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_048_id_091_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_049_id_092_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_049_id_092_p1() -> void:
	await MenuStack.show_message("Unlock shortcut to the\nCAFETERIA?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(246, true)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_050_id_094_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_051_id_095_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_052_id_098_p0() -> void:
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	# TELEPORT (opcode 0x01)
	pass

func run_event_053_id_099_p0() -> void:
	pass

func run_event_054_id_016_p0() -> void:
	pass

func run_event_054_id_016_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("AH-HAH!  In this drawer\nthere is a binder with the\ninitils 'K.F.B.B.U.P.\" on\nthe cover.  This should\nshed some light on things.", 0)
	await MenuStack.show_message("James:\n   What did you find, Tim?", 0)
	await MenuStack.show_message("Tim:\n   It says in here that\nK.F.B.B.U.P. stands for\n'KEEN-FINE BALL-BEARING of\nULTIMATE PRECISION\". Wow!\nCool!", 0)
	await MenuStack.show_message("Colby:\n   Sounds like something I\nwould make up.", 0)
	await MenuStack.show_message("James:\n   What else does it say?", 0)
	await MenuStack.show_message("Tim:\n   Well, it's mostly a lot\nof technical stuff.  There\nis a sort of log here\nthough.  According to this\nthe final testing was\nscheduled for yesterday.", 0)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Molder:\n   The 'SPIN TEST\"!", 0)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Tim:\n   There's quite a long\nentry here.  Would you like\nme to read it?", 0)
	await MenuStack.show_message("James:\n   Sure.", 0)
	await MenuStack.show_message("Tim:\n   OK. It says...", 0)
	AudioDirector.play_bgm(27)
	await ScreenFX.fade_screen_tint(7, 48, 48, 48)
	await MenuStack.show_message("   'About one year ago some\ndocuments surfaced in Italy\ndating from the 15th cen-\ntury. They outlined a pro-\ncedure to create a device\nof ultimate precision. The\nfirst ball-bearing!\n   'Despite their age, the\nplans were far more ad-\nvanced than any current\ndesigns. However, It ap-\npears that the scientist\nresponsible for these ino-\nvations was never able to\nactually complete the con-\nstruction of the device. He\nmysteriously vanished one\nday, never to return. His\nname was Milo Grimbaldi.\n   'An attempt is now being\nmade to finish the task\nGrimbaldi set out to accom-\nplish: To create a ball-\nbearing of ultimate preci-\nsion. But if all goes well,\nit will be even more 'keen\"\nand 'fine.\"", 3)
	await ScreenFX.fade_screen_tint(7, 128, 128, 128)
	AudioDirector.play_bgm(8)
	await MenuStack.show_message("Tim:\n   That's all I can read.\nThe rest looks like it's\nwritten in Japanese.", 0)
	GameRegistry.set_switch(128, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_055_id_029_p0() -> void:
	pass

func run_event_055_id_029_p1() -> void:
	AudioDirector.play_sfx(51, 6)

func run_event_056_id_000_p0() -> void:
	pass

func run_event_056_id_000_p1() -> void:
	AudioDirector.play_sfx(61, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found:\n   Duane's Cowboy Boots!\n\n  They are quite heavy,\nand there are two strange-\nlooking holes in the left\nheel...", 0)
	GameRegistry.set_switch(247, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_057_id_072_p0() -> void:
	pass

func run_event_057_id_072_p1() -> void:
	await MenuStack.show_message("You found:  Cheetos", 0)
	AudioDirector.play_sfx(30, 13)
	GameRegistry.add_item(37, 1)

func run_event_058_id_016_p0() -> void:
	pass

func run_event_058_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("You found a crappy old,\nbarely usable Dust Mop!", 0)
	GameRegistry.add_item(109, 1)

func run_event_059_id_002_p0() -> void:
	pass

func run_event_059_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(368, true)

func run_event_060_id_014_p0() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_061_id_014_p0() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_062_id_014_p0() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_063_id_014_p0() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_064_id_040_p0() -> void:
	pass

func run_event_064_id_040_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_065_id_040_p0() -> void:
	pass

func run_event_065_id_040_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_066_id_040_p0() -> void:
	pass

func run_event_066_id_040_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_067_id_025_p0() -> void:
	pass

func run_event_067_id_025_p1() -> void:
	# REVIVE_ALL (opcode 0x27)
	await PartyCaterpillar.step_sequence(0, 1)

func run_event_068_id_025_p0() -> void:
	pass

func run_event_068_id_025_p1() -> void:
	# REVIVE_ALL (opcode 0x27)
	await PartyCaterpillar.step_sequence(0, 1)

func run_event_069_id_025_p0() -> void:
	pass

func run_event_069_id_025_p1() -> void:
	# REVIVE_ALL (opcode 0x27)
	await PartyCaterpillar.step_sequence(0, 1)

func run_event_070_id_060_p0() -> void:
	pass

func run_event_070_id_060_p1() -> void:
	# REVIVE_ALL (opcode 0x27)
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_071_id_060_p0() -> void:
	pass

func run_event_071_id_060_p1() -> void:
	# REVIVE_ALL (opcode 0x27)
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_072_id_056_p0() -> void:
	pass

func run_event_072_id_056_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(2, 1)
	# REVIVE_ALL (opcode 0x27)

func run_event_073_id_056_p0() -> void:
	pass

func run_event_073_id_056_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(2, 1)
	# REVIVE_ALL (opcode 0x27)

func run_event_074_id_056_p0() -> void:
	pass

func run_event_074_id_056_p1() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	await PartyCaterpillar.step_sequence(2, 1)
	# REVIVE_ALL (opcode 0x27)

func run_event_075_id_017_p0() -> void:
	pass

func run_event_076_id_017_p0() -> void:
	pass

func run_event_077_id_017_p0() -> void:
	pass

func run_event_078_id_017_p0() -> void:
	pass

func run_event_079_id_017_p0() -> void:
	pass

func run_event_080_id_017_p0() -> void:
	pass

func run_event_081_id_083_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_082_id_083_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_083_id_083_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_084_id_083_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_085_id_001_p0() -> void:
	await MenuStack.show_message("This door is blocked.", 0)

func run_event_086_id_001_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_086_id_001_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass
