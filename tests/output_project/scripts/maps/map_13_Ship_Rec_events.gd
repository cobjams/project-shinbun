extends Node2D
## Generated PS1 RPG Maker map script for Map 13: Ship. & Rec.

@export var map_id: int = 13
@export var map_name: String = "Ship. & Rec."
@export var bgm_id: int = 8
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p0() -> void:
	AudioDirector.play_sfx(11, 10)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(42, 11)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(11, 10)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)

func run_event_000_id_000_p1() -> void:
	AudioDirector.play_sfx(11, 10)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)

func run_event_000_id_000_p2() -> void:
	pass

func run_event_001_id_001_p0() -> void:
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(5, 6)
	GameRegistry.add_item(137, -1)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +50!", 0)
	# GIVE_EXP (opcode 0x26)

func run_event_001_id_001_p1() -> void:
	AudioDirector.play_sfx(11, 10)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)

func run_event_001_id_001_p2() -> void:
	AudioDirector.play_sfx(11, 10)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)

func run_event_001_id_001_p3() -> void:
	pass

func run_event_002_id_002_p0() -> void:
	GameRegistry.set_switch(161, true)
	GameRegistry.set_switch(370, true)
	# TELEPORT (opcode 0x01)

func run_event_002_id_002_p1() -> void:
	GameRegistry.set_switch(161, true)
	# TELEPORT (opcode 0x01)

func run_event_003_id_007_p0() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Help!", 2)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("James:\n   It sounded like that cry\nfor help came from the\nCRAM-A-LOT.\n   Maybe we should check it\nout.", 0)

func run_event_004_id_008_p0() -> void:
	pass

func run_event_004_id_008_p1() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(387, true)

func run_event_005_id_009_p0() -> void:
	# ADD_PARTY (opcode 0x45)
	pass

func run_event_005_id_009_p1() -> void:
	AudioDirector.play_sfx(36, 11)
	# INN_RESTORE (opcode 0x5B)
	# MOVE_EVENT_TO (opcode 0x50)
	AudioDirector.play_sfx(70, 10)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	await MenuStack.show_message("Craig:\n   Hey Tim.  Hey James.\nHey Colby.  What's up?", 0)
	await MenuStack.show_message("GASP!", 1)
	await MenuStack.show_message("James:\n  You're just a half-a-body\nguy!\nCraig:\n   Well I was partially\ncrushed.\nColby:\n   That'll do it.\n\nTim:\n   Wanna join our party?\n\nhalf-a-Craig:\n   Sure.\nHey, I'm so small I could\nfit in your inventory.\n\n\nTim, James, Colby:\n   HA HA HA HA HA HA HA-\n\nTim:\n   Let's go.", 0)
	GameRegistry.add_item(72, 1)
	AudioDirector.play_bgm(22)
	await MenuStack.show_message("\nCraig has joined the party!", 0)
	GameRegistry.set_switch(155, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_005_id_009_p2() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(154, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_006_id_010_p0() -> void:
	await MenuStack.show_message("Crush Cardboard?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_006_id_010_p1() -> void:
	pass

func run_event_006_id_010_p2() -> void:
	await MenuStack.show_message("Tim:\n   Hello?\n\nCraig:\n   It's me... Craig!\n\nTim:\n   What are you doing in\nthere?\nCraig:\n   Well, I'm not 'scooping\nthe loop!\"\nHelp me get out of here!\n\n\nTim:\n   Hey, you can't be in\nthere...\n... you're not corrugated!\n\n\nCraig:\n   OK, enough with the lame\njokes, Tim, I can't feel my\nlower extremities!\n\n\nTim:\n   How do you suggest we go\nabout this?\nCraig:\n   You'll have to eject me\nlike a bale!  HURRY!!\nJames:\n  Wait Tim, you can't eject\na bale standing THERE!", 0)
	await MenuStack.show_message("Tim:\n   RIGHT!\nYou should never 'eject a\nbale onto a person!\"", 0)
	GameRegistry.set_switch(153, true)

func run_event_006_id_010_p3() -> void:
	pass

func run_event_007_id_011_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_007_id_011_p1() -> void:
	pass

func run_event_008_id_014_p0() -> void:
	GameRegistry.set_switch(192, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_008_id_014_p1() -> void:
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

func run_event_009_id_015_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_010_id_016_p0() -> void:
	pass

func run_event_010_id_016_p1() -> void:
	pass

func run_event_011_id_017_p0() -> void:
	await MenuStack.show_message("\n   SHIPPING & RECEIVING", 4)
	# CALL_EVENT (opcode 0x0F)

func run_event_011_id_017_p1() -> void:
	await MenuStack.show_message("\n   SHIPPING & RECEIVING", 4)
	GameRegistry.set_switch(162, false)

func run_event_012_id_022_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(61, false)

func run_event_013_id_023_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_014_id_024_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_015_id_025_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_016_id_026_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_017_id_027_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_018_id_029_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_018_id_029_p1() -> void:
	pass

func run_event_019_id_030_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_020_id_031_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_021_id_032_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_022_id_033_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(61, false)

func run_event_022_id_033_p1() -> void:
	pass

func run_event_023_id_034_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_024_id_035_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_025_id_036_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(61, true)

func run_event_026_id_037_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_027_id_038_p0() -> void:
	pass

func run_event_027_id_038_p1() -> void:
	AudioDirector.play_sfx(58, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(8, 6)
	# CALL_EVENT (opcode 0x0F)

func run_event_027_id_038_p2() -> void:
	pass

func run_event_028_id_039_p0() -> void:
	pass

func run_event_028_id_039_p1() -> void:
	pass

func run_event_028_id_039_p2() -> void:
	await MenuStack.show_message("Tim:\n   These buckets could be\nmoved if they weren't so\nheavy. If only I could\nremove some grease...", 0)

func run_event_029_id_040_p0() -> void:
	AudioDirector.play_sfx(55, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(56, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(55, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(56, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(55, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(56, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(47, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(47, 11)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("Look!\n You found 'Crib Key #4\"!\n\n\n      (snarfed it.)", 0)
	GameRegistry.add_item(68, 1)

func run_event_029_id_040_p1() -> void:
	await MenuStack.show_message("The barrel says:\n    'HIGH-COST GREASE\"\n\nIt appears to be special...", 0)
	GameRegistry.set_switch(208, true)

func run_event_030_id_041_p0() -> void:
	GameRegistry.set_switch(163, true)
	# TELEPORT (opcode 0x01)

func run_event_031_id_043_p0() -> void:
	await MenuStack.show_message("Rummage for Red Mitts?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# RAND_BRANCH_3 (opcode 0x38)
	AudioDirector.play_sfx(67, 10)
	await MenuStack.show_message("You found nothing but\nshredded rags,\nand broken dreams.\nAll this rummaging has made\nyou tired. (HP -2)", 0)
	# CHANGE_HP (opcode 0x24)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("Red Mitts found!", 0)
	GameRegistry.add_item(15, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("Red Mitts +5 found!", 0)
	GameRegistry.add_item(16, 1)

func run_event_032_id_045_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# OPEN_SAVE_MENU (opcode 0x3F)
	# END_BRANCH (opcode 0x39)

func run_event_033_id_046_p0() -> void:
	GameRegistry.set_switch(61, false)
	# TELEPORT (opcode 0x01)

func run_event_034_id_049_p0() -> void:
	AudioDirector.play_sfx(55, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(56, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(55, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(56, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(55, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(56, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(47, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(47, 11)

func run_event_035_id_050_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_035_id_050_p1() -> void:
	AudioDirector.play_sfx(63, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(63, 11)
	await MenuStack.show_message("This door is locked.\nIt says: 'Shipping &\n       Receiving Office\"", 0)

func run_event_036_id_002_p0() -> void:
	pass

func run_event_036_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(193, true)

func run_event_037_id_014_p0() -> void:
	pass

func run_event_037_id_014_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("In the drawer you found the\n'Palletizer Control Room\nAccess Code\"!!", 0)
	GameRegistry.add_item(47, 1)

func run_event_038_id_034_p0() -> void:
	pass

func run_event_038_id_034_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_039_id_034_p0() -> void:
	pass

func run_event_039_id_034_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_040_id_034_p0() -> void:
	pass

func run_event_040_id_034_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_041_id_034_p0() -> void:
	pass

func run_event_041_id_034_p1() -> void:
	# BATTLE (opcode 0x30)
	pass

func run_event_042_id_039_p0() -> void:
	pass

func run_event_042_id_039_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	# INN_RESTORE (opcode 0x5B)
	await MenuStack.show_message("You found 'Crib Key #3\"!", 0)
	GameRegistry.add_item(67, 1)

func run_event_043_id_006_p0() -> void:
	pass

func run_event_043_id_006_p1() -> void:
	await MenuStack.show_message("You found a decroded pair\nof red gloves.", 0)
	AudioDirector.play_sfx(76, 7)
	GameRegistry.add_item(45, 1)

func run_event_044_id_020_p0() -> void:
	pass

func run_event_044_id_020_p1() -> void:
	await MenuStack.show_message("(HIGH-COST GREASE LOG BOOK)\n   This book inventories\nhigh-cost grease because\nhigh-cost grease is very\nspecial.", 0)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(9, 11)
	await MenuStack.show_message("Whimsy gained: 20", 0)

func run_event_045_id_040_p0() -> void:
	pass

func run_event_045_id_040_p1() -> void:
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found the:\n  'Giganimous Blue Grease\n          Scoop\"!", 0)
	GameRegistry.add_item(29, 1)

func run_event_046_id_072_p0() -> void:
	pass

func run_event_046_id_072_p1() -> void:
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("You found:\n  A new Broom Handle Grip!", 0)
	GameRegistry.add_item(122, 1)

func run_event_047_id_010_p0() -> void:
	await MenuStack.show_message("Crush Cardboard?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_047_id_010_p1() -> void:
	pass

func run_event_047_id_010_p2() -> void:
	await MenuStack.show_message("Tim:\n   Hello?\n\nCraig:\n   It's me... Craig!\n\nTim:\n   What are you doing in\nthere?\nCraig:\n   Well, I'm not 'scooping\nthe loop!\"\nHelp me get out of here!\n\n\nTim:\n   Hey, you can't be in\nthere...\n... you're not corrugated!\n\n\nCraig:\n   OK, enough with the lame\njokes, Tim, I can't feel my\nlower extremities!\n\n\nTim:\n   How do you suggest we go\nabout this?\nCraig:\n   You'll have to eject me\nlike a bale!  HURRY!!\nJames:\n  Wait Tim, you can't eject\na bale standing THERE!", 0)
	await MenuStack.show_message("Tim:\n   RIGHT!\nYou should never 'eject a\nbale onto a person!\"", 0)
	GameRegistry.set_switch(153, true)

func run_event_047_id_010_p3() -> void:
	pass

func run_event_048_id_044_p0() -> void:
	GameRegistry.set_switch(163, true)
	# TELEPORT (opcode 0x01)

func run_event_049_id_044_p0() -> void:
	GameRegistry.set_switch(163, true)
	# TELEPORT (opcode 0x01)

func run_event_050_id_044_p0() -> void:
	GameRegistry.set_switch(163, true)
	# TELEPORT (opcode 0x01)

func run_event_051_id_002_p0() -> void:
	GameRegistry.set_switch(161, true)
	GameRegistry.set_switch(370, true)
	# TELEPORT (opcode 0x01)

func run_event_051_id_002_p1() -> void:
	GameRegistry.set_switch(161, true)
	# TELEPORT (opcode 0x01)

func run_event_052_id_002_p0() -> void:
	GameRegistry.set_switch(161, true)
	GameRegistry.set_switch(370, true)
	# TELEPORT (opcode 0x01)

func run_event_052_id_002_p1() -> void:
	GameRegistry.set_switch(161, true)
	# TELEPORT (opcode 0x01)

func run_event_053_id_002_p0() -> void:
	GameRegistry.set_switch(161, true)
	GameRegistry.set_switch(370, true)
	# TELEPORT (opcode 0x01)

func run_event_053_id_002_p1() -> void:
	GameRegistry.set_switch(161, true)
	# TELEPORT (opcode 0x01)

func run_event_054_id_002_p0() -> void:
	GameRegistry.set_switch(161, true)
	GameRegistry.set_switch(370, true)
	# TELEPORT (opcode 0x01)

func run_event_054_id_002_p1() -> void:
	GameRegistry.set_switch(161, true)
	# TELEPORT (opcode 0x01)
