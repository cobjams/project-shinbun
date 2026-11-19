extends Node2D
## Generated PS1 RPG Maker map script for Map 14: Assembly

@export var map_id: int = 14
@export var map_name: String = "Assembly"
@export var bgm_id: int = 15
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	GameRegistry.set_switch(495, false)

func run_event_000_id_000_p0() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_000_id_000_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p2() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_001_id_001_p0() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 13)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(134, -1)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +25!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_001_id_001_p1() -> void:
	await MenuStack.show_message("\n     Assembly Dumpster", 0)

func run_event_002_id_002_p0() -> void:
	pass

func run_event_002_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(474, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(183, true)

func run_event_004_id_004_p0() -> void:
	await MenuStack.show_message("Keep trying!", 0)

func run_event_004_id_004_p1() -> void:
	await MenuStack.show_message("Cardboard collected!\n\n\nNow that the bin has been\nemptied, it should be\neasier to move.", 0)
	GameRegistry.add_item(137, 1)

func run_event_004_id_004_p2() -> void:
	await MenuStack.show_message("\n         ASSEMBLY", 4)
	await ScreenFX.wait_psx_frames(7)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_FACING (opcode 0x49)
	GameRegistry.set_switch(163, false)
	# CALL_EVENT (opcode 0x0F)

func run_event_004_id_004_p3() -> void:
	await MenuStack.show_message("\n         ASSEMBLY", 4)
	GameRegistry.set_switch(267, false)
	GameRegistry.set_switch(46, false)
	GameRegistry.set_switch(163, false)

func run_event_004_id_004_p4() -> void:
	pass

func run_event_005_id_005_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(183, true)
	GameRegistry.set_switch(495, true)
	# TELEPORT (opcode 0x01)

func run_event_005_id_005_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_005_id_005_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(495, true)
	# TELEPORT (opcode 0x01)

func run_event_006_id_006_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(495, true)
	# TELEPORT (opcode 0x01)

func run_event_006_id_006_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("The door is locked.", 0)

func run_event_007_id_007_p0() -> void:
	await MenuStack.show_message("This door is blocked.", 0)

func run_event_008_id_008_p0() -> void:
	pass

func run_event_008_id_008_p1() -> void:
	pass

func run_event_008_id_008_p2() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found 'Crib Key #5\"!", 0)
	GameRegistry.add_item(69, 1)
	GameRegistry.add_item(31, -1)

func run_event_008_id_008_p3() -> void:
	await MenuStack.show_message("It's too slippery to pull\nwith your hands...", 0)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(185, true)
	# TELEPORT (opcode 0x01)

func run_event_009_id_009_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_009_id_009_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(185, true)
	# TELEPORT (opcode 0x01)

func run_event_009_id_009_p3() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(185, true)

func run_event_010_id_010_p0() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_011_id_011_p0() -> void:
	pass

func run_event_011_id_011_p1() -> void:
	AudioDirector.play_bgm(17)
	# MOVE_EVENT_TO (opcode 0x50)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("'...Jim's Cart appeared and\ngave those creatures a run\nfor their money!\"", 0)
	# MOVE_EVENT_TO (opcode 0x50)
	# CALL_EVENT (opcode 0x0F)

func run_event_011_id_011_p2() -> void:
	pass

func run_event_012_id_013_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_012_id_013_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_012_id_013_p2() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_013_id_014_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_SELF (opcode 0x4F)

func run_event_013_id_014_p1() -> void:
	await MenuStack.show_message("This bin full of cardboard\nis blocking your path.\n\nWill you battle?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# RAND_BRANCH_2 (opcode 0x37)
	# BATTLE (opcode 0x30)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# BATTLE (opcode 0x30)
	AudioDirector.play_sfx(75, 10)
	GameRegistry.set_switch(254, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_014_id_015_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_SELF (opcode 0x4F)

func run_event_014_id_015_p1() -> void:
	await MenuStack.show_message("This bin full of cardboard\nis blocking your path.\n\nWill you battle?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# RAND_BRANCH_2 (opcode 0x37)
	# RAND_BRANCH_2 (opcode 0x37)
	# BATTLE (opcode 0x30)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# BATTLE (opcode 0x30)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# RAND_BRANCH_2 (opcode 0x37)
	# BATTLE (opcode 0x30)
	AudioDirector.play_sfx(75, 10)
	GameRegistry.set_switch(255, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# BATTLE (opcode 0x30)
	AudioDirector.play_sfx(75, 10)
	GameRegistry.set_switch(255, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_015_id_016_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(161, true)
	# TELEPORT (opcode 0x01)

func run_event_015_id_016_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_015_id_016_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(161, true)
	# TELEPORT (opcode 0x01)

func run_event_016_id_017_p0() -> void:
	pass

func run_event_016_id_017_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_017_id_019_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(161, true)
	# TELEPORT (opcode 0x01)

func run_event_017_id_019_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_017_id_019_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_018_id_020_p0() -> void:
	AudioDirector.play_sfx(42, 9)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(42, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(42, 11)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(17, 10)
	await MenuStack.show_message("You caught a treasure chest\nWill you pull it in?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(51, 9)
	GameRegistry.set_switch(316, true)
	# END_BRANCH (opcode 0x39)

func run_event_019_id_021_p0() -> void:
	pass

func run_event_019_id_021_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(219, true)
	GameRegistry.set_switch(312, true)

func run_event_019_id_021_p2() -> void:
	pass

func run_event_019_id_021_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(219, true)

func run_event_020_id_022_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_021_id_023_p0() -> void:
	await MenuStack.show_message("GO GET EM!", 2)

func run_event_021_id_023_p1() -> void:
	await MenuStack.show_message("Hap:\n  It's useful for getting\nthings that are out of\nreach.", 0)

func run_event_021_id_023_p2() -> void:
	await MenuStack.show_message("Hap:\n  Nicely done Tim. You've\nstopped those hideous cre-\ntures from producing any\nmore duplicates.\n\nTim:\n But, we still have to con-\ntend with the beasts them-\nselves.\n\n\nHap:\n  Jim's Cart would make\nshort work of them, but\nwithout the No-slip Shoes\nit will be impossible to\nreach it.\nJames:\n Do you know where we can\nfind them?\nHap:\n  Nope.\n\n  However, I can give you\nthis -", 0)
	AudioDirector.play_sfx(9, 12)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(9, 13)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(9, 14)
	await MenuStack.show_message("You got:\n   a Yellow Noose-Thing!", 0)
	await MenuStack.show_message("?", 1)
	GameRegistry.add_item(31, 1)
	await MenuStack.show_message("Hap:\n  I hope it's useful.", 0)

func run_event_021_id_023_p3() -> void:
	await MenuStack.show_message("Hap:\n  Good work boys! Now, go\nsmash those eggs!", 0)

func run_event_021_id_023_p4() -> void:
	await MenuStack.show_message("Hap:\n  Please find some way to\nshut down these machines.\nUse violence if you have\nto.\n\n  But be careful, you're no\nmatch for those beasts in\nyour current state.", 0)
	# SET_EVENT_DIR (opcode 0x4E)

func run_event_021_id_023_p5() -> void:
	AudioDirector.set_bgm_volume_level(4)
	# SHOW_HERO (opcode 0x41)
	await ScreenFX.fade_screen_tint(7, 128, 80, 40)
	# SET_SCREEN_TINT (opcode 0x0C)
	AudioDirector.play_bgm(15)
	AudioDirector.set_bgm_volume_level(9)
	await MenuStack.show_message("...However, the Cart was\ncaptured.\n\nJames:\n  How?\n\nHap:\nBy a fearsome mob wielding\npowerful weapons.\nTim:\n  Hmmm...the stolen Janitor\nWeapons maybe.\nJames:\n  We have reclaimed those\nweapons!\nTim:\nYes, and now we must free\nJim's Cart and put a stop\nto this madness!\n\nWhere is it being held?\nHap:\n  The Cart is imprisoned\nbehind a huge pile of boxes\nin the middle of a grease\nslick. To get to it you'll\nneed the No-slip Shoes.", 0)
	await MenuStack.show_message("But, first things first. If\nyou shut down the machines\nthat are feeding the mon-\nsters, that will distract\nthem. Then, you might be\nable to destroy their eggs.\n  Hmmm... if only you had\nsome kind of 'Egg-smashing\nHammer\"...\n  ...By the way, have you\nseen the cardboard?\n                HOOO-WHEE!", 0)
	# SET_EVENT_DIR (opcode 0x4E)
	GameRegistry.set_switch(309, true)

func run_event_021_id_023_p6() -> void:
	await MenuStack.show_message("'...Those terrible beasts\ntook control of Assembly\nand trapped us in!\nSome of us put up a fight,\nbut our efforts were in\nvain...    poor Clayton...", 0)
	await ScreenFX.flash_screen()
	await ScreenFX.fade_screen_tint(7, 128, 80, 40)
	# SET_SCREEN_TINT (opcode 0x0C)
	await MenuStack.show_message(" 'Then we were forced to\nfeed the creatures ball-\nbearings.\n  Evidently, this somehow\nenables them to produce\nduplicates...", 0)
	await ScreenFX.flash_screen()
	# SET_EVENT_DIR (opcode 0x4E)
	GameRegistry.set_switch(308, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_021_id_023_p7() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message("Hap Murphy:\n  Hey, How did you boys get\nin here?\nTim:\n  Well I-\n\nHap:\n  Never mind that. It sure\nis good to see you. The\nASSEMBLY has never been in\nsuch a mess.\n\nTim:\n  What is going on?\n\nHap:\n  I'll try to explain it\nthe best I can...", 0)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	# HIDE_HERO (opcode 0x40)
	# SET_EVENT_DIR (opcode 0x4E)
	AudioDirector.play_bgm(26)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.fade_screen_tint(7, 128, 128, 128)
	await MenuStack.show_message("'I was finishing up some\nwork late last night, when,\nall of a sudden there was\na bright flash of light...", 0)
	await ScreenFX.wait_psx_frames(7)
	# FLASH_BRIEF (opcode 0x09)
	await ScreenFX.wait_psx_frames(7)
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message("...I turned to look, and I\nsaw the strangest thing...\"", 0)
	GameRegistry.set_switch(262, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_022_id_024_p0() -> void:
	pass

func run_event_022_id_024_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(220, true)
	GameRegistry.set_switch(312, true)

func run_event_022_id_024_p2() -> void:
	pass

func run_event_022_id_024_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(220, true)

func run_event_023_id_025_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(495, true)
	# TELEPORT (opcode 0x01)

func run_event_023_id_025_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_024_id_026_p0() -> void:
	pass

func run_event_024_id_026_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_024_id_026_p2() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(253, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_024_id_026_p3() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(253, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_024_id_026_p4() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(253, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_024_id_026_p5() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(253, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_024_id_026_p6() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_025_id_027_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(183, true)
	GameRegistry.set_switch(495, true)
	# TELEPORT (opcode 0x01)

func run_event_025_id_027_p1() -> void:
	await MenuStack.show_message("Cart:\n We're not finished in here\nyet.", 0)

func run_event_025_id_027_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(183, true)
	GameRegistry.set_switch(495, true)
	# TELEPORT (opcode 0x01)

func run_event_026_id_028_p0() -> void:
	pass

func run_event_026_id_028_p1() -> void:
	AudioDirector.play_sfx(55, 10)
	GameRegistry.set_switch(257, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_026_id_028_p2() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(257, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_026_id_028_p3() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(257, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_026_id_028_p4() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(257, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_026_id_028_p5() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(257, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_026_id_028_p6() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_027_id_029_p0() -> void:
	pass

func run_event_027_id_029_p1() -> void:
	AudioDirector.play_sfx(15, 10)
	GameRegistry.set_switch(344, true)

func run_event_027_id_029_p2() -> void:
	AudioDirector.play_sfx(65, 6)
	await ScreenFX.wait_psx_frames(5)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("  'But, there was a glimmer\nof hope...", 0)
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_027_id_029_p3() -> void:
	pass

func run_event_028_id_030_p0() -> void:
	pass

func run_event_028_id_030_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# ADD_PARTY (opcode 0x45)
	GameRegistry.add_item(72, -1)
	# CALL_EVENT (opcode 0x0F)

func run_event_028_id_030_p2() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_028_id_030_p3() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_028_id_030_p4() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_028_id_030_p5() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_028_id_030_p6() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_028_id_030_p7() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# TURN_RIGHT (opcode 0x52)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_028_id_030_p8() -> void:
	await MenuStack.show_message("Craig:\n  I suppose you want me to\nclean this up too.", 0)

func run_event_028_id_030_p9() -> void:
	pass

func run_event_029_id_031_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_029_id_031_p1() -> void:
	# REMOVE_PARTY (opcode 0x46)
	GameRegistry.set_switch(206, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_030_id_032_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_030_id_032_p1() -> void:
	pass

func run_event_030_id_032_p2() -> void:
	await PartyCaterpillar.step_sequence(2, 1)

func run_event_031_id_033_p0() -> void:
	pass

func run_event_031_id_033_p1() -> void:
	await MenuStack.show_message("NSKer:\n   Thank you, janitors!\n\nHere, you can have this-", 0)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You received a small metal\nrod bent in a 'hook\" shape.", 0)
	GameRegistry.add_item(44, 1)

func run_event_031_id_033_p2() -> void:
	await MenuStack.show_message("NSKer:\n   Please help...", 0)

func run_event_032_id_034_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_032_id_034_p1() -> void:
	pass

func run_event_032_id_034_p2() -> void:
	pass

func run_event_033_id_035_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_033_id_035_p1() -> void:
	pass

func run_event_033_id_035_p2() -> void:
	pass

func run_event_034_id_036_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_034_id_036_p1() -> void:
	pass

func run_event_034_id_036_p2() -> void:
	pass

func run_event_035_id_037_p0() -> void:
	AudioDirector.play_sfx(65, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_035_id_037_p1() -> void:
	await PartyCaterpillar.step_sequence(0, 1)

func run_event_036_id_039_p0() -> void:
	pass

func run_event_036_id_039_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_036_id_039_p2() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(251, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_036_id_039_p3() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(251, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_036_id_039_p4() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(251, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_036_id_039_p5() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(251, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_036_id_039_p6() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_037_id_040_p0() -> void:
	pass

func run_event_037_id_040_p1() -> void:
	await MenuStack.show_message("NSKer:\n   I promised that I would\ndo anything for you if you\nshut these machines down.\n   Now, what'll it be?", 0)
	await MenuStack.show_choices(["Money", "Food", "Advice"])
	await MenuStack.show_message("NSKer:\n   Well, I don't have much\nbut here, take this-", 0)
	AudioDirector.play_sfx(28, 10)
	await MenuStack.show_message("You received:\n     400 loose change!", 0)
	GameRegistry.change_currency(400)
	await MenuStack.show_message("Tim:\n   THANKS!", 0)
	GameRegistry.set_switch(21, true)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("NSKer:\n   Well, I don't have much\nbut here, take this-", 0)
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You received:\n5 bottles of Mountain Dew!", 0)
	GameRegistry.add_item(62, 1)
	GameRegistry.add_item(62, 1)
	GameRegistry.add_item(62, 1)
	GameRegistry.add_item(62, 1)
	GameRegistry.add_item(62, 1)
	await MenuStack.show_message("Tim:\n   THANKS!", 0)
	GameRegistry.set_switch(21, true)
	# ELSE_BRANCH (opcode 0x3A)
	await MenuStack.show_message("NSKer:\n   I do have helpful piece\nof info:\n   There is a pair of shoes\nthat will allow you to walk\nover slippery floors. These\nshoes can be found in the\nCRIB, but you'll need a KEY\nto get them. It can be\nfound here in ASSEMBLY.\n\nAlso, I hear that there is\nanother CRIB KEY in the\nGRIND. It will be benefic-\nial for you to find it.", 0)
	await MenuStack.show_message("Tim:\n   THANKS!", 0)
	GameRegistry.set_switch(21, true)

func run_event_037_id_040_p2() -> void:
	await MenuStack.show_message("NSKer:\n  If you can shut down this\nline, I promise I will do\nanything for you.", 0)
	# SET_EVENT_DIR (opcode 0x4E)

func run_event_038_id_041_p0() -> void:
	await MenuStack.show_message("NSKer:\n  That's a load off!", 0)

func run_event_038_id_041_p1() -> void:
	await MenuStack.show_message("NSKer:\n   I'm being forced to do\nterrible things...", 0)

func run_event_039_id_042_p0() -> void:
	await MenuStack.show_message("Oh, my!", 2)

func run_event_039_id_042_p1() -> void:
	await MenuStack.show_message("NSKer:\n   Are you here to save me?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Oh, my!", 2)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Oh, my!", 2)

func run_event_040_id_044_p0() -> void:
	pass

func run_event_040_id_044_p1() -> void:
	AudioDirector.play_sfx(55, 10)
	GameRegistry.set_switch(248, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_040_id_044_p2() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(248, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_040_id_044_p3() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(248, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_040_id_044_p4() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(248, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_040_id_044_p5() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(248, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_040_id_044_p6() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_041_id_045_p0() -> void:
	pass

func run_event_041_id_045_p1() -> void:
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_042_id_053_p0() -> void:
	pass

func run_event_042_id_053_p1() -> void:
	AudioDirector.play_sfx(55, 10)
	GameRegistry.set_switch(250, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_042_id_053_p2() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(250, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_042_id_053_p3() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(250, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_042_id_053_p4() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(250, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_042_id_053_p5() -> void:
	AudioDirector.play_sfx(55, 10)
	# RAND_BRANCH_2 (opcode 0x37)
	GameRegistry.set_switch(250, true)
	GameRegistry.add_item(134, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_042_id_053_p6() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_043_id_055_p0() -> void:
	pass

func run_event_043_id_055_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(236, true)
	GameRegistry.set_switch(313, true)

func run_event_043_id_055_p2() -> void:
	pass

func run_event_043_id_055_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(236, true)

func run_event_044_id_056_p0() -> void:
	pass

func run_event_044_id_056_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_045_id_059_p0() -> void:
	pass

func run_event_046_id_060_p0() -> void:
	pass

func run_event_046_id_060_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(317, true)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(323, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_046_id_060_p2() -> void:
	pass

func run_event_046_id_060_p3() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(317, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_046_id_060_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_046_id_060_p5() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_047_id_062_p0() -> void:
	pass

func run_event_048_id_063_p0() -> void:
	pass

func run_event_048_id_063_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(224, true)
	GameRegistry.set_switch(311, true)

func run_event_048_id_063_p2() -> void:
	pass

func run_event_048_id_063_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(224, true)

func run_event_049_id_064_p0() -> void:
	pass

func run_event_049_id_064_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(311, true)
	GameRegistry.set_switch(225, true)

func run_event_049_id_064_p2() -> void:
	pass

func run_event_049_id_064_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(225, true)

func run_event_050_id_065_p0() -> void:
	pass

func run_event_050_id_065_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(311, true)
	GameRegistry.set_switch(226, true)

func run_event_050_id_065_p2() -> void:
	pass

func run_event_050_id_065_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(226, true)

func run_event_051_id_066_p0() -> void:
	pass

func run_event_051_id_066_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(312, true)
	GameRegistry.set_switch(218, true)

func run_event_051_id_066_p2() -> void:
	pass

func run_event_051_id_066_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(218, true)

func run_event_052_id_067_p0() -> void:
	await MenuStack.show_message("Tim:\n  We're no match for those\nbeasts without Jim's Cart!", 0)
	GameRegistry.set_switch(497, false)

func run_event_052_id_067_p1() -> void:
	AudioDirector.play_sfx(18, 7)
	# BOSS_BATTLE (opcode 0x31)
	AudioDirector.play_sfx(8, 7)
	GameRegistry.set_switch(497, true)
	# TELEPORT (opcode 0x01)

func run_event_052_id_067_p2() -> void:
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("You were victorious!", 0)

func run_event_053_id_068_p0() -> void:
	await MenuStack.show_message("Use something to SCOOP up\nthis trash.", 0)

func run_event_053_id_068_p1() -> void:
	await MenuStack.show_message("You've encountered a pile\nof THOSE PAPER RIBBONS!", 0)
	GameRegistry.set_switch(267, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_053_id_068_p2() -> void:
	await MenuStack.show_message("You've encountered a pile\nof THOSE STRINGY THINGS!", 0)
	GameRegistry.set_switch(46, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_053_id_068_p3() -> void:
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(67, 9)
	await MenuStack.show_message("You have become severely\nannoyed. HP -10", 0)
	# CHANGE_HP (opcode 0x24)

func run_event_054_id_069_p0() -> void:
	pass

func run_event_054_id_069_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(233, true)
	GameRegistry.set_switch(310, true)

func run_event_054_id_069_p2() -> void:
	pass

func run_event_054_id_069_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(233, true)

func run_event_055_id_070_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	AudioDirector.play_sfx(30, 13)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("A Keen-Fine Hook!", 0)
	GameRegistry.add_item(129, 1)
	# ELSE_BRANCH (opcode 0x3A)
	await MenuStack.show_message("Trash", 0)
	GameRegistry.add_item(134, 1)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("No-Doz", 0)
	GameRegistry.add_item(74, 1)
	# ELSE_BRANCH (opcode 0x3A)
	await MenuStack.show_message("Mentos", 0)
	GameRegistry.add_item(88, 1)

func run_event_056_id_072_p0() -> void:
	pass

func run_event_056_id_072_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(318, true)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(323, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_056_id_072_p2() -> void:
	pass

func run_event_056_id_072_p3() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(318, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_056_id_072_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_056_id_072_p5() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_057_id_073_p0() -> void:
	pass

func run_event_057_id_073_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(234, true)
	GameRegistry.set_switch(313, true)

func run_event_057_id_073_p2() -> void:
	pass

func run_event_057_id_073_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(234, true)

func run_event_058_id_074_p0() -> void:
	await MenuStack.show_message("Cart:\n Now, let's crush those\ndamned beasts!", 0)

func run_event_058_id_074_p1() -> void:
	# SCREEN_EFFECT (opcode 0x32)
	AudioDirector.play_bgm(30)
	# INN_RESTORE (opcode 0x5B)
	await MenuStack.show_message("Cart:\n   Hey, guys! Have you been\nlooking for me?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Cart:\n   Well then, what are you\nwaiting for?\n\n          Hop in!\n\nTim:\n   But, I don't think\nthat's --\nCart:\n   I said HOP IN!", 0)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(56, 10)
	# SET_HERO_GFX (opcode 0x43)
	# REMOVE_PARTY (opcode 0x46)
	# SET_LEADER (opcode 0x48)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(56, 11)
	# SET_HERO_GFX (opcode 0x43)
	# SET_LEADER (opcode 0x48)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(56, 12)
	# SET_HERO_GFX (opcode 0x43)
	# SET_LEADER (opcode 0x48)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(56, 13)
	# SET_HERO_GFX (opcode 0x43)
	GameRegistry.add_item(33, 1)
	GameRegistry.add_item(24, 1)
	GameRegistry.set_switch(207, true)
	AudioDirector.play_bgm(17)
	# SLOW_DOWN (opcode 0x19)
	# ADD_PARTY (opcode 0x45)
	# SET_LEADER (opcode 0x48)
	# SET_HERO_FACING (opcode 0x49)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_058_id_074_p2() -> void:
	await MenuStack.show_message("HELP!", 2)

func run_event_059_id_075_p0() -> void:
	pass

func run_event_059_id_075_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(239, true)
	GameRegistry.set_switch(314, true)

func run_event_059_id_075_p2() -> void:
	pass

func run_event_059_id_075_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(239, true)

func run_event_060_id_076_p0() -> void:
	# MOVE_PARTY_TO (opcode 0x4B)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_060_id_076_p1() -> void:
	await ScreenFX.fade_screen_tint(6, 128, 128, 128)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_FACING (opcode 0x49)
	# SHOW_HERO (opcode 0x41)
	# CALL_EVENT (opcode 0x0F)

func run_event_060_id_076_p2() -> void:
	pass

func run_event_061_id_077_p0() -> void:
	pass

func run_event_061_id_077_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(240, true)
	GameRegistry.set_switch(315, true)

func run_event_061_id_077_p2() -> void:
	pass

func run_event_061_id_077_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(240, true)

func run_event_062_id_079_p0() -> void:
	await MenuStack.show_message("NSKer:\n   Thank you! The yoke of\noppression has been lifted!\nSee ya in the breakroom!", 0)

func run_event_062_id_079_p1() -> void:
	await MenuStack.show_message("NSKer:\n   Help, help! I'm being\nrepressed!", 0)

func run_event_063_id_080_p0() -> void:
	pass

func run_event_063_id_080_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(241, true)
	GameRegistry.set_switch(315, true)

func run_event_063_id_080_p2() -> void:
	pass

func run_event_063_id_080_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(241, true)

func run_event_064_id_081_p0() -> void:
	pass

func run_event_064_id_081_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(232, true)
	GameRegistry.set_switch(310, true)

func run_event_064_id_081_p2() -> void:
	pass

func run_event_064_id_081_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(232, true)

func run_event_065_id_082_p0() -> void:
	pass

func run_event_065_id_082_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(231, true)
	GameRegistry.set_switch(310, true)

func run_event_065_id_082_p2() -> void:
	pass

func run_event_065_id_082_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(231, true)

func run_event_066_id_084_p0() -> void:
	pass

func run_event_066_id_084_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(319, true)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(323, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_066_id_084_p2() -> void:
	pass

func run_event_066_id_084_p3() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(319, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_066_id_084_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_066_id_084_p5() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_067_id_085_p0() -> void:
	pass

func run_event_067_id_085_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(235, true)
	GameRegistry.set_switch(313, true)

func run_event_067_id_085_p2() -> void:
	pass

func run_event_067_id_085_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(235, true)

func run_event_068_id_086_p0() -> void:
	pass

func run_event_068_id_086_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(320, true)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(323, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_068_id_086_p2() -> void:
	pass

func run_event_068_id_086_p3() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(320, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_068_id_086_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_068_id_086_p5() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_069_id_087_p0() -> void:
	pass

func run_event_069_id_087_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(238, true)
	GameRegistry.set_switch(314, true)

func run_event_069_id_087_p2() -> void:
	pass

func run_event_069_id_087_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(238, true)

func run_event_070_id_088_p0() -> void:
	pass

func run_event_070_id_088_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(237, true)
	GameRegistry.set_switch(314, true)

func run_event_070_id_088_p2() -> void:
	pass

func run_event_070_id_088_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(237, true)

func run_event_071_id_089_p0() -> void:
	pass

func run_event_071_id_089_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(321, true)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(323, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_071_id_089_p2() -> void:
	pass

func run_event_071_id_089_p3() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(321, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_071_id_089_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_071_id_089_p5() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_072_id_090_p0() -> void:
	pass

func run_event_072_id_090_p1() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(242, true)
	GameRegistry.set_switch(315, true)

func run_event_072_id_090_p2() -> void:
	pass

func run_event_072_id_090_p3() -> void:
	AudioDirector.play_sfx(21, 15)
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(242, true)

func run_event_073_id_091_p0() -> void:
	pass

func run_event_073_id_091_p1() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(322, true)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(323, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_073_id_091_p2() -> void:
	pass

func run_event_073_id_091_p3() -> void:
	AudioDirector.play_sfx(15, 9)
	GameRegistry.set_switch(322, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_073_id_091_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_073_id_091_p5() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_074_id_092_p0() -> void:
	pass

func run_event_074_id_092_p1() -> void:
	await MenuStack.show_message("Uh-oh.", 2)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Cart:\n  It's...running away.\n\nTim:\n  Looks like it's headed in\nthe direction of the FILTER\nROOM.\n\n\nCart:\n  Strange. Maybe Jim will\nknow what to make of it.\nI'll take you guys back to\nhim.", 0)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_074_id_092_p2() -> void:
	AudioDirector.play_bgm(15)
	# CALL_EVENT (opcode 0x0F)

func run_event_074_id_092_p3() -> void:
	await MenuStack.show_message("Cart:\n  That's the last of 'em.\nNow we can get back to-", 0)
	AudioDirector.play_bgm(0)
	# SET_SCREEN_TINT (opcode 0x0C)
	# HIDE_HERO (opcode 0x40)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_GFX (opcode 0x54)
	# SET_SCREEN_TINT (opcode 0x0C)
	# MOVE_EVENT_TO (opcode 0x50)
	# CALL_EVENT (opcode 0x0F)

func run_event_074_id_092_p4() -> void:
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_074_id_092_p5() -> void:
	# SCREEN_EFFECT (opcode 0x32)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_074_id_092_p6() -> void:
	await ScreenFX.flash_screen()
	AudioDirector.play_bgm(15)
	await ScreenFX.fade_screen_tint(7, 128, 80, 40)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(55, 8)
	await ScreenFX.wait_psx_frames(10)
	# CALL_EVENT (opcode 0x0F)

func run_event_074_id_092_p7() -> void:
	pass

func run_event_075_id_093_p0() -> void:
	pass

func run_event_075_id_093_p1() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(15, 9)
	await ScreenFX.wait_psx_frames(7)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_075_id_093_p2() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message("?!", 2)
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_075_id_093_p3() -> void:
	pass

func run_event_075_id_093_p4() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_075_id_093_p5() -> void:
	AudioDirector.play_sfx(12, 0)
	AudioDirector.play_sfx(12, 18)
	await ScreenFX.wait_psx_frames(7)
	# CALL_EVENT (opcode 0x0F)

func run_event_075_id_093_p6() -> void:
	pass

func run_event_076_id_094_p0() -> void:
	pass

func run_event_076_id_094_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_076_id_094_p2() -> void:
	AudioDirector.play_sfx(12, 0)
	AudioDirector.play_sfx(12, 18)
	await ScreenFX.wait_psx_frames(7)
	# CALL_EVENT (opcode 0x0F)

func run_event_076_id_094_p3() -> void:
	pass

func run_event_077_id_095_p0() -> void:
	pass

func run_event_077_id_095_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	await ScreenFX.wait_psx_frames(10)
	GameRegistry.set_switch(307, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_077_id_095_p2() -> void:
	# INN_RESTORE (opcode 0x5B)
	AudioDirector.play_sfx(12, 0)
	AudioDirector.play_sfx(12, 18)
	# CALL_EVENT (opcode 0x0F)

func run_event_077_id_095_p3() -> void:
	pass

func run_event_078_id_108_p0() -> void:
	pass

func run_event_078_id_108_p1() -> void:
	await PartyCaterpillar.step_sequence(1, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_079_id_110_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_SELF (opcode 0x4F)

func run_event_079_id_110_p1() -> void:
	await MenuStack.show_message("There is a HORDE OF BOXES\nin this bin.\n\nWill you battle?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# BATTLE (opcode 0x30)
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("The HORDE OF BOXES has been\nsubdued!", 0)
	GameRegistry.set_switch(258, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_080_id_002_p0() -> void:
	pass

func run_event_080_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(183, true)

func run_event_081_id_072_p0() -> void:
	pass

func run_event_081_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_082_id_018_p0() -> void:
	pass

func run_event_082_id_018_p1() -> void:
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("You found Craig's Knife!!", 0)
	GameRegistry.add_item(82, 1)

func run_event_083_id_023_p0() -> void:
	pass

func run_event_083_id_023_p1() -> void:
	AudioDirector.play_sfx(15, 10)
	GameRegistry.set_switch(346, true)

func run_event_084_id_023_p0() -> void:
	pass

func run_event_084_id_023_p1() -> void:
	AudioDirector.play_sfx(15, 10)
	GameRegistry.set_switch(345, true)

func run_event_085_id_023_p0() -> void:
	pass

func run_event_085_id_023_p1() -> void:
	AudioDirector.play_sfx(15, 10)
	GameRegistry.set_switch(347, true)

func run_event_086_id_023_p0() -> void:
	pass

func run_event_086_id_023_p1() -> void:
	AudioDirector.play_sfx(15, 10)
	GameRegistry.set_switch(348, true)

func run_event_087_id_023_p0() -> void:
	pass

func run_event_087_id_023_p1() -> void:
	AudioDirector.play_sfx(15, 10)
	GameRegistry.set_switch(349, true)

func run_event_088_id_072_p0() -> void:
	pass

func run_event_088_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_089_id_072_p0() -> void:
	pass

func run_event_089_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_090_id_072_p0() -> void:
	pass

func run_event_090_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_091_id_072_p0() -> void:
	pass

func run_event_091_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_092_id_032_p0() -> void:
	pass

func run_event_092_id_032_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n   A new Dust Mop Grip!", 0)
	GameRegistry.add_item(125, 1)

func run_event_093_id_013_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_093_id_013_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_093_id_013_p2() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_094_id_013_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_094_id_013_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_094_id_013_p2() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_095_id_046_p0() -> void:
	pass

func run_event_095_id_046_p1() -> void:
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_096_id_046_p0() -> void:
	pass

func run_event_096_id_046_p1() -> void:
	await PartyCaterpillar.step_sequence(1, 1)

func run_event_097_id_056_p0() -> void:
	pass

func run_event_097_id_056_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_098_id_056_p0() -> void:
	pass

func run_event_098_id_056_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_099_id_108_p0() -> void:
	pass

func run_event_099_id_108_p1() -> void:
	await PartyCaterpillar.step_sequence(1, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_100_id_108_p0() -> void:
	pass

func run_event_100_id_108_p1() -> void:
	await PartyCaterpillar.step_sequence(1, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_101_id_108_p0() -> void:
	pass

func run_event_101_id_108_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_102_id_108_p0() -> void:
	pass

func run_event_102_id_108_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_103_id_027_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(183, true)
	GameRegistry.set_switch(495, true)
	# TELEPORT (opcode 0x01)

func run_event_103_id_027_p1() -> void:
	await MenuStack.show_message("Cart:\n We're not finished in here\nyet.", 0)

func run_event_103_id_027_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(183, true)
	GameRegistry.set_switch(495, true)
	# TELEPORT (opcode 0x01)

func run_event_104_id_025_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(495, true)
	# TELEPORT (opcode 0x01)

func run_event_104_id_025_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_105_id_010_p0() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_106_id_010_p0() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_107_id_001_p0() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_107_id_001_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_107_id_001_p2() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_108_id_001_p0() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_108_id_001_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_108_id_001_p2() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_109_id_001_p0() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_109_id_001_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_109_id_001_p2() -> void:
	GameRegistry.set_switch(162, true)
	# TELEPORT (opcode 0x01)

func run_event_110_id_019_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(161, true)
	# TELEPORT (opcode 0x01)

func run_event_110_id_019_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_110_id_019_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_111_id_038_p0() -> void:
	pass

func run_event_111_id_038_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_112_id_038_p0() -> void:
	pass

func run_event_112_id_038_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_113_id_038_p0() -> void:
	pass

func run_event_113_id_038_p1() -> void:
	await PartyCaterpillar.step_sequence(3, 1)

func run_event_114_id_037_p0() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 13)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(134, -1)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +25!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_114_id_037_p1() -> void:
	await MenuStack.show_message("\n     Assembly Dumpster", 0)

func run_event_115_id_037_p0() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 13)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(134, -1)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +25!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_115_id_037_p1() -> void:
	await MenuStack.show_message("\n     Assembly Dumpster", 0)

func run_event_116_id_002_p0() -> void:
	pass

func run_event_116_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(474, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_117_id_003_p0() -> void:
	pass

func run_event_117_id_003_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(183, true)

func run_event_118_id_048_p0() -> void:
	pass

func run_event_119_id_062_p0() -> void:
	pass
