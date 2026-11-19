extends Node2D
## Generated PS1 RPG Maker map script for Map 05: Breakrooms

@export var map_id: int = 5
@export var map_name: String = "Breakrooms"
@export var bgm_id: int = 4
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

func run_event_001_id_001_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# OPEN_SAVE_MENU (opcode 0x3F)
	# END_BRANCH (opcode 0x39)

func run_event_002_id_002_p0() -> void:
	AudioDirector.play_bgm(25)
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(4)

func run_event_003_id_003_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_003_id_003_p1() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n   Need some stuff?", 0)
	await MenuStack.show_choices(["Shop", "Learn about 'The Hook\"", "Learn Skills"])
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)
	AudioDirector.play_bgm(4)
	# ELSE_BRANCH (opcode 0x3A)
	# CALL_EVENT (opcode 0x0F)

func run_event_003_id_003_p2() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n   Need some stuff?", 0)
	await MenuStack.show_choices(["Shop", "Learn about 'The Hook\"", "Learn Skills"])
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(4)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)
	AudioDirector.play_bgm(4)
	# ELSE_BRANCH (opcode 0x3A)
	# CALL_EVENT (opcode 0x0F)

func run_event_003_id_003_p3() -> void:
	pass

func run_event_004_id_004_p0() -> void:
	await MenuStack.show_message("      TOOL UPGRADES >\n     Cost: 50 Change\n      + Scrap Metal", 4)

func run_event_005_id_005_p0() -> void:
	pass

func run_event_005_id_005_p1() -> void:
	# FLASH_EVENT (opcode 0x51)
	# SCREEN_EFFECT (opcode 0x32)
	# CHANGE_HP (opcode 0x24)
	await MenuStack.show_message("Doh!", 1)
	GameRegistry.set_switch(54, true)

func run_event_006_id_006_p0() -> void:
	pass

func run_event_006_id_006_p1() -> void:
	await MenuStack.show_message("James:\n   Hi Tim!", 0)
	await MenuStack.show_message("Tim:\n   Hi James!\nWhy are you here so early?", 0)
	await MenuStack.show_message("James:\n   I want to be a Janitor\nlike my father.", 0)
	await MenuStack.show_message("Tim:\n   I too am on a quest to\nbecome a true janitor.\nMaybe we should team up!\n\n\n   There have been some\nwierd things going on here,\nand I'd like to get to the\nbottom of it all.\n   But, I could use some\nhelp.", 0)
	await MenuStack.show_message("James:\n   I don't think I can help\nyou.", 0)
	await MenuStack.show_message("Tim:\n   Please.... I implore you\nto reconsider!!", 0)
	await MenuStack.show_message("hmmmmm", 2)
	await MenuStack.show_message("OKAY!!", 2)
	# INN_RESTORE (opcode 0x5B)
	AudioDirector.play_bgm(22)
	await MenuStack.show_message("\nJames has joined the party!", 0)
	# LEARN_MAGIC (opcode 0x2B)
	# ADD_PARTY (opcode 0x45)
	GameRegistry.set_switch(79, true)

func run_event_007_id_007_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_007_id_007_p1() -> void:
	await MenuStack.show_message("James:\n   Oh, wait.  I almost\nforgot.  Dad asked me to\nsweep up the dirt in the\nGrind break room, but I\ncouldn't find a broom.", 0)
	await MenuStack.show_message("Tim:\n   That's right!\nWe need to find Jim's Broom\nand the rest of his stolen\njanitor weapons.  Then\nmaybe everything will make\nsense.", 0)
	GameRegistry.set_switch(375, true)
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_007_id_007_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_008_id_008_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(113, true)
	# TELEPORT (opcode 0x01)

func run_event_008_id_008_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("This door is blocked.", 0)

func run_event_009_id_009_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_010_id_010_p0() -> void:
	await MenuStack.show_message("NSKer:\n   I'm staying in here\nwhere it's safe.", 0)

func run_event_011_id_011_p0() -> void:
	await MenuStack.show_message("NSKer:\n   This place sucks.", 0)

func run_event_012_id_012_p0() -> void:
	await MenuStack.show_message("Good job!", 2)

func run_event_012_id_012_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_012_id_012_p2() -> void:
	await MenuStack.show_message("Supervisor:\n  There's more work to be\ndone, boys.", 0)

func run_event_012_id_012_p3() -> void:
	await MenuStack.show_message("Supervisor:\n  Thank you, janitors. The\nmanagement is pleased.\nHere's a bonus -", 0)
	AudioDirector.play_sfx(28, 10)
	GameRegistry.change_currency(1000)
	await MenuStack.show_message("You got paid 1000 in loose\nchange!", 0)
	GameRegistry.set_switch(328, true)

func run_event_012_id_012_p4() -> void:
	await MenuStack.show_message("Supervisor:\n The trash out in the plant\nis overflowing!\nPlease do something about\nthe 6 full trash cans in\nSCREW-MACHINE.", 0)

func run_event_012_id_012_p5() -> void:
	pass

func run_event_013_id_013_p0() -> void:
	pass

func run_event_013_id_013_p1() -> void:
	GameRegistry.set_switch(13, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_013_id_013_p2() -> void:
	AudioDirector.play_sfx(54, 8)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(13, true)

func run_event_014_id_014_p0() -> void:
	AudioDirector.play_sfx(55, 10)

func run_event_014_id_014_p1() -> void:
	GameRegistry.set_switch(14, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_014_id_014_p2() -> void:
	AudioDirector.play_sfx(54, 8)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(14, true)

func run_event_015_id_015_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_015_id_015_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("Door is locked.", 0)

func run_event_016_id_016_p0() -> void:
	pass

func run_event_016_id_016_p1() -> void:
	AudioDirector.play_sfx(54, 10)
	GameRegistry.set_switch(177, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_016_id_016_p2() -> void:
	pass

func run_event_016_id_016_p3() -> void:
	pass

func run_event_017_id_017_p0() -> void:
	pass

func run_event_017_id_017_p1() -> void:
	AudioDirector.play_sfx(54, 10)
	GameRegistry.set_switch(8, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_017_id_017_p2() -> void:
	pass

func run_event_017_id_017_p3() -> void:
	pass

func run_event_018_id_018_p0() -> void:
	pass

func run_event_018_id_018_p1() -> void:
	AudioDirector.play_sfx(54, 10)
	GameRegistry.set_switch(7, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_018_id_018_p2() -> void:
	pass

func run_event_018_id_018_p3() -> void:
	pass

func run_event_019_id_019_p0() -> void:
	AudioDirector.play_bgm(25)
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(4)

func run_event_020_id_020_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_020_id_020_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_020_id_020_p2() -> void:
	# SET_HERO_FACING (opcode 0x49)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_021_id_021_p0() -> void:
	await MenuStack.show_message("\nJanitorial Upgrade Station", 0)
	await MenuStack.show_message("To activate:\nInsert an old implement you\nwish to upgrade once you\nhave a new part.", 0)

func run_event_022_id_022_p0() -> void:
	pass

func run_event_022_id_022_p1() -> void:
	AudioDirector.play_sfx(43, 14)
	# SHOW_PORTRAIT (opcode 0x42)
	# REVIVE_ALL (opcode 0x27)

func run_event_023_id_023_p0() -> void:
	pass

func run_event_024_id_024_p0() -> void:
	pass

func run_event_025_id_025_p0() -> void:
	AudioDirector.play_bgm(25)
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(4)

func run_event_026_id_026_p0() -> void:
	pass

func run_event_026_id_026_p1() -> void:
	pass

func run_event_026_id_026_p2() -> void:
	AudioDirector.play_sfx(43, 14)
	await PartyCaterpillar.step_sequence(3, 1)
	# SHOW_PORTRAIT (opcode 0x42)
	# REVIVE_ALL (opcode 0x27)

func run_event_027_id_027_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_028_id_028_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_029_id_029_p0() -> void:
	pass

func run_event_029_id_029_p1() -> void:
	AudioDirector.play_sfx(43, 14)
	# SHOW_PORTRAIT (opcode 0x42)
	# REVIVE_ALL (opcode 0x27)

func run_event_030_id_030_p0() -> void:
	pass

func run_event_031_id_031_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_032_id_033_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_033_id_034_p0() -> void:
	pass

func run_event_033_id_034_p1() -> void:
	await MenuStack.show_message("Tim:\n   Hey! ...\n                ...Colby?!\nWhat are YOU doing here?", 0)
	await MenuStack.show_message("Colby:\n   Unlike some people...\n\n...I work.", 0)
	await MenuStack.show_message("Tim and James:\n        Oh yeah.", 0)
	await MenuStack.show_message("Colby:\n   Actually, I was working\nwith Olsen at HY-VEE when a\nfat drunk guy ran off with\nmy buffer.  So I came here.", 0)
	await MenuStack.show_message("Tim:\n  Well, a grim darkness has\nstrangely descended upon\nthe realm of NSK.  Will you\ndrop what you're doing and\nblindly follow us in our\nhopeless quest to fight off\nthe forces of evil, risking\nlife and limb?", 0)
	await MenuStack.show_message("Colby:\n   Sounds mysterious.", 0)
	await ScreenFX.wait_psx_frames(6)
	await MenuStack.show_message("Tim:\n   So ...?", 0)
	await MenuStack.show_message("Colby:\n   Well, I DO have this\nhook I made because SOMEONE\nlost the original one.", 0)
	await MenuStack.show_message("James:\n   How ... unfortunate.", 0)
	await MenuStack.show_message("Colby:\n   Here it is.  I call it:", 0)
	AudioDirector.play_sfx(57, 8)
	# INN_RESTORE (opcode 0x5B)
	await MenuStack.show_message("\n        'Mr. Hook\"!\n\n   ... But here's the deal.\nThe smell in this place is\nmaking me sick.", 0)
	await MenuStack.show_message("?", 1)
	await MenuStack.show_message("Colby:\n   ... I mean, it's like\nbreathing metal shards ...", 0)
	AudioDirector.play_bgm(22)
	await MenuStack.show_message("\nColby has joined the party!", 0)
	GameRegistry.set_switch(120, true)
	# ADD_PARTY (opcode 0x45)

func run_event_033_id_034_p2() -> void:
	pass

func run_event_034_id_035_p0() -> void:
	AudioDirector.play_bgm(25)
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(4)

func run_event_035_id_036_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_035_id_036_p1() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n   Need some stuff?", 0)
	await MenuStack.show_choices(["Shop", "Learn Skills", "Equipment Upgrades"])
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(4)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)
	# ELSE_BRANCH (opcode 0x3A)
	# CALL_EVENT (opcode 0x0F)

func run_event_035_id_036_p2() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n   Need some stuff?", 0)
	await MenuStack.show_choices(["Shop", "Learn Skills", "Equipment Upgrades"])
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(4)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)
	# ELSE_BRANCH (opcode 0x3A)
	# CALL_EVENT (opcode 0x0F)

func run_event_035_id_036_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_035_id_036_p4() -> void:
	pass

func run_event_036_id_038_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_037_id_039_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_037_id_039_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_038_id_040_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_039_id_041_p0() -> void:
	pass

func run_event_039_id_041_p1() -> void:
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(2, 2)
	AudioDirector.play_sfx(56, 8)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, false)

func run_event_039_id_041_p2() -> void:
	AudioDirector.play_sfx(56, 8)
	await ScreenFX.wait_psx_frames(10)
	GameRegistry.set_switch(215, false)
	GameRegistry.set_switch(126, false)
	# TELEPORT (opcode 0x01)

func run_event_039_id_041_p3() -> void:
	AudioDirector.play_sfx(55, 8)
	await ScreenFX.wait_psx_frames(10)
	await PartyCaterpillar.step_sequence(0, 1)
	# RESET_CAMERA (opcode 0x4C)
	# HIDE_HERO (opcode 0x40)
	GameRegistry.set_switch(215, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_039_id_041_p4() -> void:
	await MenuStack.show_message("There is a mysterious door-\nway in the wall here.\n\nWill you step through it?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(46, true)
	GameRegistry.set_switch(126, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_039_id_041_p5() -> void:
	await MenuStack.show_message("There's a mysterious door\nhere.\n\nIt won't open.", 0)

func run_event_040_id_042_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_041_id_043_p0() -> void:
	pass

func run_event_041_id_043_p1() -> void:
	GameRegistry.set_switch(15, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_041_id_043_p2() -> void:
	AudioDirector.play_sfx(54, 8)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(15, true)

func run_event_042_id_044_p0() -> void:
	AudioDirector.play_bgm(25)
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(4)

func run_event_043_id_045_p0() -> void:
	await MenuStack.show_message("NSKer:\n   All I know about moving\nthat huge box is that\nyou'll need to use the\nconveyor system.", 0)
	GameRegistry.set_switch(188, true)

func run_event_043_id_045_p1() -> void:
	await MenuStack.show_message("NSKer:\n   I've tried getting into\nthe 'Assembly\", but every\nway is blocked somehow.", 0)
	GameRegistry.set_switch(186, true)

func run_event_044_id_046_p0() -> void:
	await MenuStack.show_message("NSKer:\n   The access code to the\n'Palletizer Control Room\"\nis in the 'Shipping &\nReceiving Office\" as if\nthat'll do you any good.\nThe office is locked.", 0)

func run_event_044_id_046_p1() -> void:
	await MenuStack.show_message("NSKer:\n   There's some pretty\nterrible things going on\nin 'Assembly\" today, but I\nlack the enthusiasm to do\nanything about it.", 0)

func run_event_045_id_047_p0() -> void:
	await MenuStack.show_message("NSKer:\n   Conveyor system? Yeah, I\nused to operate that, but I\ndon't have access anymore.", 0)
	GameRegistry.set_switch(189, true)

func run_event_045_id_047_p1() -> void:
	await MenuStack.show_message("NSKer:\n   Well, looks like the\nfactory's gone to pot. I'm\njust gonna waste my time in\nhere until it's my turn to\ndie.", 0)

func run_event_046_id_048_p0() -> void:
	await MenuStack.show_message("Good job!", 2)

func run_event_046_id_048_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_046_id_048_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_046_id_048_p3() -> void:
	await MenuStack.show_message("Supervisor:\n  Good work janitors.\nHere-", 0)
	AudioDirector.play_sfx(28, 10)
	GameRegistry.change_currency(1000)
	await MenuStack.show_message("You got paid 1000 in loose\nchange!", 0)
	GameRegistry.set_switch(341, true)

func run_event_046_id_048_p4() -> void:
	await MenuStack.show_message("Supervisor:\nThere are 5 wild trash cans\nin HEAT TREAT and GRIND.\nPlease corral them into\ntheir respective dumpsters.\n\nFYI - They'll likely escape\nif you move too quickly or\nleave the area.", 0)

func run_event_047_id_049_p0() -> void:
	await MenuStack.show_message("NSKer:\n   In order to use the\nconveyor system you'll need\nto gain access to the\n'Palletizer Control Room\".", 0)
	GameRegistry.set_switch(190, true)

func run_event_047_id_049_p1() -> void:
	await MenuStack.show_message("NSKer:\n The only way you might be\nable to get in is through\nthe entrace by 'Shipping &\nReceiving\", but you'd have\nto move that large box\nfirst.", 0)
	GameRegistry.set_switch(187, true)

func run_event_047_id_049_p2() -> void:
	await MenuStack.show_message("NSKer:\n  Are you the NSK Warriors\nthat I've been hearing\nabout?\n\n\nTim:\n Well, technically, umm...\n\nOK - Yes we are.\n\n\nNSKer:\n  Word of your janitorial\nprowess has spread through\nthe factory.\n  Can you help our friends\nin ASSEMBLY?", 0)

func run_event_048_id_050_p0() -> void:
	pass

func run_event_048_id_050_p1() -> void:
	# INN_RESTORE (opcode 0x5B)
	# FLASH_BRIEF (opcode 0x09)
	AudioDirector.play_bgm(0)
	# SET_EVENT_GFX (opcode 0x54)
	# BATTLE (opcode 0x30)
	AudioDirector.play_bgm(20)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_HERO_FACING (opcode 0x49)
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("In Steve Huddle's hand you\nfound:\n\n\n     Jim's Dust Mop!!!", 0)
	GameRegistry.add_item(26, 1)
	GameRegistry.set_switch(180, true)
	GameRegistry.add_item(55, -1)
	await MenuStack.show_message("Colby:\n   Hmmm...\nI wonder if what happened\nto Steve Huddle will happen\nto us.\n\nJames:\n  I don't want to stick\naround down here long\nenough to find out.\n\n\nTim:\n  I agree. Let's get outta\nhere. We need to report\nback to that scientist.\n\n\nJames:\n  And Dad will appreciate\nknowing that we found his\nDust Mop.", 0)
	# CALL_EVENT (opcode 0x0F)

func run_event_048_id_050_p2() -> void:
	AudioDirector.play_sfx(31, 0)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(354, true)

func run_event_049_id_052_p0() -> void:
	await MenuStack.show_message("Good job!", 2)

func run_event_049_id_052_p1() -> void:
	await MenuStack.show_message("Supervisor:\n  Well done, janitors!\nYou've got SKILLS!", 0)
	AudioDirector.play_sfx(76, 10)
	GameRegistry.set_switch(450, true)

func run_event_049_id_052_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_049_id_052_p3() -> void:
	await MenuStack.show_message("Supervisor:\n  Good job! Take this -", 0)
	GameRegistry.add_item(80, 1)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You got a -\n    Toilet Bowl Brush!", 0)
	await MenuStack.show_message("?", 1)
	GameRegistry.set_switch(342, true)

func run_event_049_id_052_p4() -> void:
	await MenuStack.show_message("Supervisor:\nNicely done, but that card-\nboard still needs crushed.", 0)

func run_event_049_id_052_p5() -> void:
	await MenuStack.show_message("Supervisor:\n Please do something about\nthe cardboard in ASSEMBLY.\nThere are 3 full BLUE bins.", 0)

func run_event_050_id_053_p0() -> void:
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n  Greetings customer!\nI have new wares!", 0)
	await MenuStack.show_choices(["Shop", "Learn Skills"])
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_050_id_053_p1() -> void:
	pass

func run_event_051_id_055_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(281, false)
	GameRegistry.set_switch(381, false)
	# TELEPORT (opcode 0x01)

func run_event_052_id_056_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_052_id_056_p1() -> void:
	await MenuStack.show_message("Hooksmithe:\n  Giveth thy hook!", 0)

func run_event_052_id_056_p2() -> void:
	await MenuStack.show_message("Hooksmithe:\n  How may I help thee?", 0)

func run_event_052_id_056_p3() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(11, 11)
	# FLASH_BRIEF (opcode 0x09)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(11, 12)
	# FLASH_BRIEF (opcode 0x09)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(11, 13)
	# FLASH_BRIEF (opcode 0x09)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(57, 10)
	# SET_EVENT_DIR (opcode 0x4E)
	# MOVE_EVENT_TO (opcode 0x50)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.add_item(2, -1)
	GameRegistry.add_item(138, -1)
	GameRegistry.change_currency(-50)
	GameRegistry.add_item(129, 1)
	GameRegistry.set_switch(381, false)
	await MenuStack.show_message("Your Keen Hook is now a -\n     KEEN FINE Hook!", 0)

func run_event_052_id_056_p4() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(11, 11)
	# FLASH_BRIEF (opcode 0x09)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(11, 12)
	# FLASH_BRIEF (opcode 0x09)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(11, 13)
	# FLASH_BRIEF (opcode 0x09)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(57, 10)
	# SET_EVENT_DIR (opcode 0x4E)
	# MOVE_EVENT_TO (opcode 0x50)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.add_item(1, -1)
	GameRegistry.add_item(138, -1)
	GameRegistry.change_currency(-50)
	GameRegistry.add_item(2, 1)
	GameRegistry.set_switch(281, false)
	GameRegistry.set_switch(381, false)
	GameRegistry.set_switch(371, true)
	await MenuStack.show_message("Your Rusty Hook is now a -\n       KEEN Hook!", 0)

func run_event_052_id_056_p5() -> void:
	await MenuStack.show_choices(["Upgrade RUSTY Hook", "Upgrade KEEN Hook", "Leave"])
	GameRegistry.set_switch(281, true)
	GameRegistry.set_switch(381, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	GameRegistry.set_switch(381, true)
	# CALL_EVENT (opcode 0x0F)
	# ELSE_BRANCH (opcode 0x3A)

func run_event_052_id_056_p6() -> void:
	await MenuStack.show_choices(["Upgrade KEEN Hook", "Leave"])
	GameRegistry.set_switch(381, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_052_id_056_p7() -> void:
	await MenuStack.show_choices(["Upgrade RUSTY Hook", "Leave"])
	GameRegistry.set_switch(281, true)
	GameRegistry.set_switch(381, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_052_id_056_p8() -> void:
	await MenuStack.show_choices(["I found this metal shard", "Leave"])
	await MenuStack.show_message("Hooksmithe:\nTo reforge a HOOK, 3 pieces\nare needed.", 0)
	# END_BRANCH (opcode 0x39)

func run_event_052_id_056_p9() -> void:
	await MenuStack.show_message("Hooksmithe:\n   A wonderful thing can be\ndoneth with that which is\nthine! -", 0)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(13, 10)
	# FLASH_BRIEF (opcode 0x09)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(13, 11)
	# FLASH_BRIEF (opcode 0x09)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(13, 12)
	# FLASH_BRIEF (opcode 0x09)
	await ScreenFX.wait_psx_frames(5)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	AudioDirector.play_bgm(5)
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("BEHOLD!!!", 2)
	# INN_RESTORE (opcode 0x5B)
	AudioDirector.play_sfx(57, 10)
	GameRegistry.add_item(39, -1)
	GameRegistry.add_item(40, -1)
	GameRegistry.add_item(44, -1)
	await MenuStack.show_message("  Duane's Hook has been-\n        REFORGED!!", 0)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(75, 10)
	GameRegistry.add_item(5, 1)

func run_event_052_id_056_p10() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_052_id_056_p11() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_052_id_056_p12() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_052_id_056_p13() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_052_id_056_p14() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_052_id_056_p15() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_052_id_056_p16() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_052_id_056_p17() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_052_id_056_p18() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_052_id_056_p19() -> void:
	await MenuStack.show_message("Hooksmithe:\n  Hast thou readeth yonder\nsign?", 0)

func run_event_053_id_058_p0() -> void:
	await MenuStack.show_message("NSKer:\n   Decided to take a break\ntoo huh?", 0)

func run_event_053_id_058_p1() -> void:
	pass

func run_event_054_id_059_p0() -> void:
	pass

func run_event_054_id_059_p1() -> void:
	await MenuStack.show_message("Contractor:\nHello. Are you the janitor?\n\nTim:\n   Yes.\n\nContractor:\n   Boy, do I feel sorry for\nyou!\nThis place is a disaster.\nEspecially with all the\nconstruction going on.\nDespite the mess, it's pos-\nsible to get to the GRIND\nbreak room once you've\nentered the HALLWAYS.", 0)

func run_event_055_id_061_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	GameRegistry.set_switch(126, true)
	# TELEPORT (opcode 0x01)

func run_event_056_id_062_p0() -> void:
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

func run_event_056_id_062_p1() -> void:
	AudioDirector.play_bgm(15)
	AudioDirector.play_sfx(74, 0)
	AudioDirector.play_sfx(31, 0)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("James:\n  Ewww...What's that?\n\nTim:\n  It looks like a zombie!\n\nColby:\n  Did it hatch from that\negg?!\nJames:\n  Hey! Look what it's\nholding!\nTim:\n  That's Jim's Dust Mop!", 0)
	# CALL_EVENT (opcode 0x0F)

func run_event_057_id_065_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(28, 14)
	await MenuStack.show_message("10 loose change", 0)
	GameRegistry.change_currency(10)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(76, 7)
	await MenuStack.show_message("a Greasy Rag", 0)
	GameRegistry.add_item(140, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 12)
	await MenuStack.show_message("Skittles!", 0)
	GameRegistry.add_item(35, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(30, 12)
	await MenuStack.show_message("Keen Funyuns!", 0)
	GameRegistry.add_item(7, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Trash", 0)
	GameRegistry.add_item(134, 1)
	# ELSE_BRANCH (opcode 0x3A)
	await MenuStack.show_message("Funyuns!  Oh yeah!", 0)
	AudioDirector.play_sfx(30, 13)
	GameRegistry.add_item(6, 1)

func run_event_058_id_066_p0() -> void:
	await MenuStack.show_message("\n    New SKILL unlocked!", 0)

func run_event_058_id_066_p1() -> void:
	AudioDirector.play_bgm(0)
	AudioDirector.play_sfx(17, 10)
	# INN_RESTORE (opcode 0x5B)
	# FLASH_BRIEF (opcode 0x09)
	# SET_EVENT_GFX (opcode 0x54)
	# BATTLE (opcode 0x30)
	AudioDirector.play_bgm(20)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_HERO_FACING (opcode 0x49)
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("From the Monster you took:\n\n\n\n     Jim's Wet Mop!!!\n\n  You feel a sudden rush of\nenergy and the urge to\nclean things...", 0)
	GameRegistry.add_item(25, 1)
	GameRegistry.set_switch(63, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_058_id_066_p2() -> void:
	AudioDirector.play_sfx(17, 7)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_059_id_067_p0() -> void:
	pass

func run_event_059_id_067_p1() -> void:
	pass

func run_event_059_id_067_p2() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n   The Emergency Med-kit!", 0)
	GameRegistry.add_item(56, 1)

func run_event_060_id_068_p0() -> void:
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(377, false)

func run_event_060_id_068_p1() -> void:
	AudioDirector.play_sfx(26, 13)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(376, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_061_id_069_p0() -> void:
	# RAND_BRANCH_3 (opcode 0x38)
	# SET_EVENT_GFX (opcode 0x54)
	# BATTLE (opcode 0x30)
	# END_BRANCH (opcode 0x39)
	# SET_EVENT_GFX (opcode 0x54)
	# BATTLE (opcode 0x30)
	# ELSE_BRANCH (opcode 0x3A)
	# SET_EVENT_GFX (opcode 0x54)
	# BATTLE (opcode 0x30)
	pass

func run_event_062_id_070_p0() -> void:
	await MenuStack.show_message("Duane:\n   I'll see you in the next\nbreakroom...\nIf you survive.", 0)

func run_event_062_id_070_p1() -> void:
	await MenuStack.show_message("Duane:\nI invented this simple tool\nto ease the burden of haul-\ning trash cans.\n  It can also be used to\nclear away large obstacles.\n  A Hook always has 3 main\ncomponents:\n A Handle, a Metal Rod, and\n...ummm...\nOh - a Bent Metal Rod.", 0)

func run_event_062_id_070_p2() -> void:
	# EQUIP_SHOP (opcode 0x2E)
	AudioDirector.play_bgm(4)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p0() -> void:
	GameRegistry.add_item(115, -1)
	GameRegistry.add_item(128, -1)
	GameRegistry.add_item(116, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p1() -> void:
	GameRegistry.add_item(115, -1)
	GameRegistry.add_item(127, -1)
	GameRegistry.add_item(116, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p2() -> void:
	GameRegistry.add_item(115, -1)
	GameRegistry.add_item(126, -1)
	GameRegistry.add_item(116, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p3() -> void:
	GameRegistry.add_item(114, -1)
	GameRegistry.add_item(126, -1)
	GameRegistry.add_item(115, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p4() -> void:
	GameRegistry.add_item(114, -1)
	GameRegistry.add_item(127, -1)
	GameRegistry.add_item(115, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p5() -> void:
	GameRegistry.add_item(114, -1)
	GameRegistry.add_item(128, -1)
	GameRegistry.add_item(115, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p6() -> void:
	GameRegistry.add_item(113, -1)
	GameRegistry.add_item(128, -1)
	GameRegistry.add_item(114, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p7() -> void:
	GameRegistry.add_item(113, -1)
	GameRegistry.add_item(126, -1)
	GameRegistry.add_item(114, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p8() -> void:
	GameRegistry.add_item(113, -1)
	GameRegistry.add_item(127, -1)
	GameRegistry.add_item(114, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p9() -> void:
	GameRegistry.add_item(111, -1)
	GameRegistry.add_item(125, -1)
	GameRegistry.add_item(112, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p10() -> void:
	GameRegistry.add_item(111, -1)
	GameRegistry.add_item(124, -1)
	GameRegistry.add_item(112, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p11() -> void:
	GameRegistry.add_item(111, -1)
	GameRegistry.add_item(123, -1)
	GameRegistry.add_item(112, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p12() -> void:
	GameRegistry.add_item(110, -1)
	GameRegistry.add_item(123, -1)
	GameRegistry.add_item(111, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p13() -> void:
	GameRegistry.add_item(110, -1)
	GameRegistry.add_item(124, -1)
	GameRegistry.add_item(111, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p14() -> void:
	GameRegistry.add_item(110, -1)
	GameRegistry.add_item(125, -1)
	GameRegistry.add_item(111, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p15() -> void:
	GameRegistry.add_item(109, -1)
	GameRegistry.add_item(125, -1)
	GameRegistry.add_item(110, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p16() -> void:
	GameRegistry.add_item(109, -1)
	GameRegistry.add_item(124, -1)
	GameRegistry.add_item(110, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p17() -> void:
	GameRegistry.add_item(109, -1)
	GameRegistry.add_item(123, -1)
	GameRegistry.add_item(110, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p18() -> void:
	GameRegistry.add_item(107, -1)
	GameRegistry.add_item(122, -1)
	GameRegistry.add_item(108, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p19() -> void:
	GameRegistry.add_item(107, -1)
	GameRegistry.add_item(121, -1)
	GameRegistry.add_item(108, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p20() -> void:
	GameRegistry.add_item(107, -1)
	GameRegistry.add_item(120, -1)
	GameRegistry.add_item(108, 1)
	GameRegistry.set_switch(269, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p21() -> void:
	GameRegistry.add_item(106, -1)
	GameRegistry.add_item(120, -1)
	GameRegistry.add_item(107, 1)
	GameRegistry.set_switch(269, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p22() -> void:
	GameRegistry.add_item(106, -1)
	GameRegistry.add_item(121, -1)
	GameRegistry.add_item(107, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p23() -> void:
	GameRegistry.add_item(106, -1)
	GameRegistry.add_item(122, -1)
	GameRegistry.add_item(107, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p24() -> void:
	GameRegistry.add_item(105, -1)
	GameRegistry.add_item(122, -1)
	GameRegistry.add_item(106, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p25() -> void:
	GameRegistry.add_item(105, -1)
	GameRegistry.add_item(121, -1)
	GameRegistry.add_item(106, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p26() -> void:
	GameRegistry.add_item(105, -1)
	GameRegistry.add_item(120, -1)
	GameRegistry.add_item(106, 1)
	GameRegistry.set_switch(269, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p27() -> void:
	GameRegistry.add_item(103, -1)
	GameRegistry.add_item(119, -1)
	GameRegistry.add_item(104, 1)
	GameRegistry.set_switch(256, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p28() -> void:
	GameRegistry.add_item(103, -1)
	GameRegistry.add_item(118, -1)
	GameRegistry.add_item(104, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p29() -> void:
	GameRegistry.add_item(103, -1)
	GameRegistry.add_item(117, -1)
	GameRegistry.add_item(104, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p30() -> void:
	GameRegistry.add_item(102, -1)
	GameRegistry.add_item(119, -1)
	GameRegistry.add_item(103, 1)
	GameRegistry.set_switch(256, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p31() -> void:
	GameRegistry.add_item(102, -1)
	GameRegistry.add_item(118, -1)
	GameRegistry.add_item(103, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p32() -> void:
	GameRegistry.add_item(102, -1)
	GameRegistry.add_item(117, -1)
	GameRegistry.add_item(103, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p33() -> void:
	GameRegistry.add_item(101, -1)
	GameRegistry.add_item(119, -1)
	GameRegistry.add_item(102, 1)
	GameRegistry.set_switch(256, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p34() -> void:
	GameRegistry.add_item(101, -1)
	GameRegistry.add_item(118, -1)
	GameRegistry.add_item(102, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p35() -> void:
	GameRegistry.add_item(101, -1)
	GameRegistry.add_item(117, -1)
	GameRegistry.add_item(102, 1)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_071_p36() -> void:
	pass

func run_event_064_id_072_p0() -> void:
	pass

func run_event_064_id_072_p1() -> void:
	GameRegistry.set_switch(175, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_065_id_073_p0() -> void:
	await MenuStack.show_message("Rummage for tools?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# RAND_BRANCH_3 (opcode 0x38)
	AudioDirector.play_sfx(67, 10)
	await MenuStack.show_message("You found nothing but metal\nfilings.\n\nAll this rummaging has made\nyou tired. (HP -2)", 0)
	# CHANGE_HP (opcode 0x24)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("Rusty Hook found!", 0)
	GameRegistry.add_item(1, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("Keen Hook found!", 0)
	GameRegistry.add_item(2, 1)
	# END_BRANCH (opcode 0x39)

func run_event_066_id_074_p0() -> void:
	await MenuStack.show_message("Duane:\n  I only sell parts. If you\nwant to upgrade your equip-\nment with new parts, go to\nthe Tool Room.", 0)
	AudioDirector.play_bgm(4)

func run_event_066_id_074_p1() -> void:
	AudioDirector.play_sfx(17, 9)
	await MenuStack.show_message("\n   Upgrading Implement...", 4)
	AudioDirector.play_sfx(58, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(12, 11)
	await MenuStack.show_message("Your cleaning implement is\nnow more effective!", 0)

func run_event_067_id_006_p0() -> void:
	pass

func run_event_067_id_006_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_068_id_017_p0() -> void:
	pass

func run_event_068_id_017_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_069_id_017_p0() -> void:
	pass

func run_event_069_id_017_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_070_id_005_p0() -> void:
	pass

func run_event_070_id_005_p1() -> void:
	AudioDirector.play_sfx(51, 6)

func run_event_071_id_029_p0() -> void:
	pass

func run_event_071_id_029_p1() -> void:
	AudioDirector.play_sfx(51, 6)

func run_event_072_id_003_p0() -> void:
	pass

func run_event_072_id_003_p1() -> void:
	AudioDirector.play_sfx(62, 11)
	# CALL_EVENT (opcode 0x0F)

func run_event_073_id_006_p0() -> void:
	pass

func run_event_073_id_006_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_074_id_006_p0() -> void:
	pass

func run_event_074_id_006_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_075_id_069_p0() -> void:
	pass

func run_event_075_id_069_p1() -> void:
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_076_id_003_p0() -> void:
	pass

func run_event_076_id_003_p1() -> void:
	AudioDirector.play_sfx(62, 11)
	# CALL_EVENT (opcode 0x0F)

func run_event_077_id_010_p0() -> void:
	pass

func run_event_077_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_078_id_010_p0() -> void:
	pass

func run_event_078_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_079_id_003_p0() -> void:
	pass

func run_event_079_id_003_p1() -> void:
	AudioDirector.play_sfx(62, 11)
	# CALL_EVENT (opcode 0x0F)

func run_event_080_id_003_p0() -> void:
	pass

func run_event_080_id_003_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_081_id_021_p0() -> void:
	pass

func run_event_081_id_021_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_082_id_021_p0() -> void:
	pass

func run_event_082_id_021_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_083_id_021_p0() -> void:
	pass

func run_event_083_id_021_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_084_id_006_p0() -> void:
	pass

func run_event_084_id_006_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_085_id_017_p0() -> void:
	pass

func run_event_085_id_017_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found:\n    A new Wet Mop Hilt!", 0)
	GameRegistry.add_item(118, 1)

func run_event_086_id_010_p0() -> void:
	pass

func run_event_086_id_010_p1() -> void:
	GameRegistry.set_switch(305, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_087_id_010_p0() -> void:
	pass

func run_event_087_id_010_p1() -> void:
	GameRegistry.set_switch(306, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_088_id_023_p0() -> void:
	pass

func run_event_089_id_057_p0() -> void:
	pass

func run_event_090_id_057_p0() -> void:
	pass
