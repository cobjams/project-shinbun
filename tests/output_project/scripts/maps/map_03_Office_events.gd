extends Node2D
## Generated PS1 RPG Maker map script for Map 03: Office

@export var map_id: int = 3
@export var map_name: String = "Office"
@export var bgm_id: int = 6
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_FACING (opcode 0x49)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p0() -> void:
	pass

func run_event_000_id_000_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p2() -> void:
	# MOVE_SELF (opcode 0x4F)
	GameRegistry.set_switch(292, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(110, true)
	# TELEPORT (opcode 0x01)

func run_event_001_id_001_p1() -> void:
	await MenuStack.show_message("Unlock office door?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(62, 9)
	GameRegistry.set_switch(3, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_002_id_002_p0() -> void:
	AudioDirector.play_sfx(26, 7)

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(26, 7)

func run_event_004_id_004_p0() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message("Nurse:\n  By the way, watch out for\nthe plants.\nTim:\n  The plants?\n\nNurse:\n Yeah, ever since I watered\nthem yesterday they've been\nacting strangely.", 0)

func run_event_004_id_004_p1() -> void:
	await MenuStack.show_message("Nurse Melinda:\n   Are you in need of\nassistance, good janitor?", 0)
	await MenuStack.show_choices(["Please heal my wounds", "No."])
	AudioDirector.play_sfx(76, 10)
	# CURE_STATUS (opcode 0x2A)
	# CHANGE_HP (opcode 0x24)
	# CHANGE_MP (opcode 0x25)
	# END_BRANCH (opcode 0x39)

func run_event_004_id_004_p2() -> void:
	await MenuStack.show_message("Nurse Melinda:\n   Are you in need of\nassistance, good janitor?", 0)
	await MenuStack.show_choices(["Please heal my wounds", "No."])
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	AudioDirector.play_sfx(76, 10)
	# ADD_PARTY (opcode 0x45)
	# SET_LEADER (opcode 0x48)
	# REMOVE_PARTY (opcode 0x46)
	# ADD_PARTY (opcode 0x45)
	# ADD_PARTY (opcode 0x45)
	# ADD_PARTY (opcode 0x45)
	# CURE_STATUS (opcode 0x2A)
	# CHANGE_HP (opcode 0x24)
	# CHANGE_MP (opcode 0x25)
	# REMOVE_PARTY (opcode 0x46)
	# ADD_PARTY (opcode 0x45)
	# SET_LEADER (opcode 0x48)
	# REMOVE_PARTY (opcode 0x46)
	# REMOVE_PARTY (opcode 0x46)
	# REMOVE_PARTY (opcode 0x46)
	await ScreenFX.fade_screen_tint(7, 128, 128, 128)
	# SHOW_HERO (opcode 0x41)
	# END_BRANCH (opcode 0x39)

func run_event_004_id_004_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_004_id_004_p4() -> void:
	await MenuStack.show_message("Nurse Melinda:\n   Thank you, janitor.\nYou are a true NSK WARRIOR!", 0)
	await MenuStack.show_message("Tim:\n   NO!\n\nI'm not an NSK WARRIOR yet.", 0)
	await MenuStack.show_message("Nurse Melinda:\n   Well you sure smell like\none.", 0)
	GameRegistry.set_switch(297, true)

func run_event_004_id_004_p5() -> void:
	await MenuStack.show_message("Nurse:\n  The antidote!\nI hope this works-", 0)
	# SET_EVENT_DIR (opcode 0x4E)
	GameRegistry.add_item(77, -1)
	await ScreenFX.wait_psx_frames(30)
	GameRegistry.set_switch(6, true)
	# SET_HERO_FACING (opcode 0x49)
	# CALL_EVENT (opcode 0x0F)

func run_event_004_id_004_p6() -> void:
	await MenuStack.show_message("Nurse Melinda:\n   Are you in need of\nassistance, good janitor?", 0)
	await MenuStack.show_choices(["Please heal my wounds", "No."])
	AudioDirector.play_sfx(76, 10)
	# CURE_STATUS (opcode 0x2A)
	# CHANGE_HP (opcode 0x24)
	# CHANGE_MP (opcode 0x25)
	# SET_HERO_GFX (opcode 0x43)
	# END_BRANCH (opcode 0x39)

func run_event_004_id_004_p7() -> void:
	await MenuStack.show_message("Nurse:\n  Hurry! Find the antidote!", 0)
	await MenuStack.show_message("Will your journeys take you\nas far as the:\n     HALLWAYS OF NSK?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Nurse Melinda:\n  Then you will need these.", 0)
	AudioDirector.play_sfx(76, 10)
	GameRegistry.add_item(11, 1)
	await MenuStack.show_message("You recieved a pair ugly,\nloose-fitting, translucent,\nnerdy safety glasses ...\nThey are well-used, but\nthey should be helpful.\n\nTim:\n   Thanks nurse.", 0)
	await MenuStack.show_message("Nurse Melinda:\n  You're welcome janitor...\n\n...And Godspeed!", 0)
	GameRegistry.set_switch(19, true)
	# END_BRANCH (opcode 0x39)

func run_event_004_id_004_p8() -> void:
	await MenuStack.show_message("Nurse:\n  What did he say?", 0)

func run_event_004_id_004_p9() -> void:
	await MenuStack.show_message("Nurse Melinda:\n   Oh, you found the\nemergency med-kit. Now this\nman may receive proper\nmedical care.", 0)
	# SET_EVENT_DIR (opcode 0x4E)
	GameRegistry.add_item(56, -1)
	await ScreenFX.wait_psx_frames(30)
	GameRegistry.set_switch(201, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_004_id_004_p10() -> void:
	await MenuStack.show_message("Nurse Melinda:\nIf you want to help, please\nget the Emergency Med-kit\nfrom the Storage Room.", 0)

func run_event_004_id_004_p11() -> void:
	await MenuStack.show_message("Nurse Melinda:\n   Lowly janitor, can't you\nsee that I'm busy tending\nthe wounded. Casualties are\nunusually high today.", 0)
	await MenuStack.show_message("Tim:\n   Is there anything that I\ncan do to help?\nNurse Melinda:\n   Are you a licensed\nphysician? Do you have any\nmedical experience?\n\n\nTim:\n   I--\n\nNurse Melinda:\n   NO! All you do is push a\nbroom around this factory\nfor a couple hours a day.\nWhat could you possibly\nknow about saving lives?!\nTim:\n      .....\n\nNurse Melinda:\n   You see this man here?\nHe's dying and there's\nnothing I can do but watch\nhim suffer.\n\nTim:\n  What happened?\n\nNurse:\n  He slipped in some grease\nspilled outside Q.C.\n  Only gauze can help him\nnow.", 0)
	await MenuStack.show_message("Tim:\n   God.\nYou mean only God can help\nhim now.\n\n\nNurse:\n   No, I mean gauze.\nBecause of the increasing\nrate of casualties, I've\nrun short of supplies.\n  This man is covered with\na slimy film of grease. I\nneed the gauze to wipe it\noff.\n   There are emergency\nmedical supplies in the\nstorage room at the other\nend of the Office, but the\ndoor is locked and I don't\nknow how to open it.\n   Besides, I could never\nmake it in this confounded\ndarkness!", 0)
	await MenuStack.show_message("Tim:\n   I'll get the gauze!\n\nNurse:\n  Are you sure you can find\nyour way?\nTim:\n  Where's the light switch?\n\nNurse:\n  Oh, I think it's down by\nthe other office entrance.", 0)
	GameRegistry.set_switch(374, true)

func run_event_005_id_005_p0() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(71, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(71, 7)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.set_switch(337, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_006_id_006_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_007_id_007_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_007_id_007_p1() -> void:
	AudioDirector.play_sfx(63, 11)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(61, 10)
	await MenuStack.show_message("This door is locked.\nBut it could be pried open\nwith the right item.", 0)

func run_event_008_id_008_p0() -> void:
	pass

func run_event_008_id_008_p1() -> void:
	AudioDirector.play_bgm(32)
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message("Scientist:\n  Thank you for saving my\nlife. I was poisoned by an\nexperimental type of grease\n There was an accident near\nQ.C. and several gallons of\nit were spilled. I'm afraid\nthe entire plant could\nbecome contaminated.\n  I going back to my lab to\nproduce more of the anti-\ndote. If you need some,\njust come see me there.", 0)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	AudioDirector.play_sfx(63, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_bgm(6)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(299, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_008_id_008_p2() -> void:
	AudioDirector.play_sfx(46, 10)
	# MOVE_EVENT_TO (opcode 0x50)
	await MenuStack.show_message("I'm cured!", 2)
	GameRegistry.add_item(76, -1)
	# INN_RESTORE (opcode 0x5B)
	# CALL_EVENT (opcode 0x0F)

func run_event_008_id_008_p3() -> void:
	await MenuStack.show_message("Oh, the pain", 2)

func run_event_008_id_008_p4() -> void:
	await MenuStack.show_message("Sick man:\n  The...antidote...in...\n                   ...Lab.", 0)
	await MenuStack.show_message("Here-", 2)
	await MenuStack.show_message("He gave you a key.", 0)
	GameRegistry.add_item(76, 1)

func run_event_008_id_008_p5() -> void:
	await MenuStack.show_message("Nurse:\n  Well, I've cleaned the\ngrease off him, but he's\nnot getting better-", 0)
	AudioDirector.play_sfx(74, 0)
	await MenuStack.show_message("Antidote...", 2)
	# CALL_EVENT (opcode 0x0F)

func run_event_008_id_008_p6() -> void:
	await MenuStack.show_message("Tim:\n   What happened to you?\n\nSick man:\n   Stay... here...   where\nit...    is...       safe-", 0)

func run_event_008_id_008_p7() -> void:
	await MenuStack.show_message("Oh, the pain", 2)
	GameRegistry.set_switch(199, true)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_009_id_009_p1() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(380, true)
	# TELEPORT (opcode 0x01)

func run_event_010_id_010_p0() -> void:
	pass

func run_event_010_id_010_p1() -> void:
	await MenuStack.show_message("You found a container for\nwatering plants. It has\nsome water left in it.\nWill you drink it?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(12, 10)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(65, 10)
	# SET_HERO_GFX (opcode 0x43)
	# INN_RESTORE (opcode 0x5B)
	await MenuStack.show_message("Don't worry. The effects\nwill wear off eventually.", 0)
	# END_BRANCH (opcode 0x39)

func run_event_011_id_011_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_011_id_011_p1() -> void:
	AudioDirector.play_sfx(3, 17)
	AudioDirector.play_sfx(3, 16)
	AudioDirector.play_sfx(3, 17)
	await MenuStack.show_message("Security clearance code\nrequired to enter\nACCOUNTANT'S OFFICE.", 0)

func run_event_012_id_012_p0() -> void:
	pass

func run_event_012_id_012_p1() -> void:
	await MenuStack.show_message("Man:\n Did you read the Manager's\nLog?", 0)
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message(" OSHA? That'll be the least\nof his troubles.\n I'm going to go look for\nthis 'manager.\"", 0)

func run_event_012_id_012_p2() -> void:
	pass

func run_event_013_id_013_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	# TELEPORT (opcode 0x01)

func run_event_013_id_013_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_014_id_014_p0() -> void:
	AudioDirector.play_sfx(71, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(71, 7)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(62, 11)
	await MenuStack.show_message("It's still locked.", 0)

func run_event_014_id_014_p1() -> void:
	await MenuStack.show_message("You found:", 0)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Cheetos", 0)
	GameRegistry.add_item(37, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Trash", 0)
	GameRegistry.add_item(134, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Doritos", 0)
	GameRegistry.add_item(38, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Rubber Bands!", 0)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	GameRegistry.add_item(86, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Funyuns", 0)
	GameRegistry.add_item(6, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Trash", 0)
	GameRegistry.add_item(134, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Keen Funyuns", 0)
	GameRegistry.add_item(7, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Skittles", 0)
	GameRegistry.add_item(35, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(28, 13)
	await MenuStack.show_message("15 loose change", 0)
	GameRegistry.change_currency(15)

func run_event_015_id_015_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(385, true)
	GameRegistry.add_item(43, -1)
	# TELEPORT (opcode 0x01)

func run_event_015_id_015_p1() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(71, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(71, 7)
	await ScreenFX.wait_psx_frames(5)
	# CALL_EVENT (opcode 0x0F)

func run_event_016_id_016_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(386, true)
	GameRegistry.add_item(42, -1)
	# TELEPORT (opcode 0x01)

func run_event_016_id_016_p1() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(71, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(71, 7)
	await ScreenFX.wait_psx_frames(5)
	# CALL_EVENT (opcode 0x0F)

func run_event_017_id_017_p0() -> void:
	AudioDirector.play_sfx(71, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(71, 7)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(62, 11)
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(204, true)
	await ScreenFX.wait_psx_frames(4)
	# SET_HERO_FACING (opcode 0x49)
	# CALL_EVENT (opcode 0x0F)

func run_event_018_id_018_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	# CHANGE_HP (opcode 0x24)
	await MenuStack.show_message("You have been bitten by the\n'RED STINGING PLANT OF\nFRUSTRATION\".", 0)
	# TELEPORT (opcode 0x01)

func run_event_019_id_019_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_020_id_020_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_020_id_020_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_021_id_021_p0() -> void:
	pass

func run_event_021_id_021_p1() -> void:
	pass

func run_event_021_id_021_p2() -> void:
	AudioDirector.play_bgm(12)
	AudioDirector.set_bgm_tempo_index(14)
	await MenuStack.show_message("Man:\n  Good work! You unlocked\nthe Plant Manager's Office.", 0)
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	AudioDirector.play_sfx(63, 10)
	# SET_EVENT_GFX (opcode 0x54)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_GFX (opcode 0x54)
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	AudioDirector.play_bgm(6)
	GameRegistry.set_switch(367, true)
	GameRegistry.set_switch(380, false)
	# CALL_EVENT (opcode 0x0F)

func run_event_021_id_021_p3() -> void:
	pass

func run_event_022_id_022_p0() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(98, true)

func run_event_023_id_023_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_024_id_024_p0() -> void:
	pass

func run_event_024_id_024_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	# SET_EVENT_GFX (opcode 0x54)
	await MenuStack.show_message("You took a can of grease.\n\n\nThis should come in handy\nfor lubricating stuff.", 0)
	GameRegistry.add_item(59, 1)

func run_event_025_id_025_p0() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(64, true)

func run_event_026_id_026_p0() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(40, true)

func run_event_027_id_027_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_027_id_027_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_028_id_029_p0() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(11, true)

func run_event_029_id_030_p0() -> void:
	# RAND_BRANCH_3 (opcode 0x38)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# BATTLE (opcode 0x30)
	# ELSE_BRANCH (opcode 0x3A)
	# BATTLE (opcode 0x30)
	pass

func run_event_029_id_030_p1() -> void:
	# RAND_BRANCH_3 (opcode 0x38)
	# BATTLE (opcode 0x30)
	# END_BRANCH (opcode 0x39)
	# BATTLE (opcode 0x30)
	# ELSE_BRANCH (opcode 0x3A)
	# BATTLE (opcode 0x30)
	pass

func run_event_029_id_030_p2() -> void:
	# RAND_BRANCH_3 (opcode 0x38)
	# BATTLE (opcode 0x30)
	# END_BRANCH (opcode 0x39)
	# BATTLE (opcode 0x30)
	# ELSE_BRANCH (opcode 0x3A)
	# BATTLE (opcode 0x30)
	pass

func run_event_029_id_030_p3() -> void:
	# RAND_BRANCH_3 (opcode 0x38)
	# BATTLE (opcode 0x30)
	# END_BRANCH (opcode 0x39)
	# BATTLE (opcode 0x30)
	# ELSE_BRANCH (opcode 0x3A)
	# BATTLE (opcode 0x30)
	pass

func run_event_030_id_031_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_030_id_031_p1() -> void:
	AudioDirector.play_sfx(63, 11)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 10)
	await MenuStack.show_message("This door is locked.\n\nIt says:  PLANT MANAGER", 0)
	GameRegistry.set_switch(78, true)

func run_event_031_id_032_p0() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(71, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(71, 7)
	await ScreenFX.wait_psx_frames(5)
	# CALL_EVENT (opcode 0x0F)

func run_event_032_id_034_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_033_id_037_p0() -> void:
	pass

func run_event_033_id_037_p1() -> void:
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(26, 14)
	# MOVE_EVENT_TO (opcode 0x50)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Huh?", 1)
	AudioDirector.play_bgm(6)
	GameRegistry.set_switch(82, true)

func run_event_033_id_037_p2() -> void:
	pass

func run_event_034_id_059_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_035_id_060_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_036_id_061_p0() -> void:
	await MenuStack.show_message("Light switch.", 0)
	await MenuStack.show_choices(["On", "Off"])
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(61, 10)
	# SET_EVENT_GFX (opcode 0x54)
	# SET_SCREEN_TINT (opcode 0x0C)
	GameRegistry.set_switch(58, false)

func run_event_036_id_061_p1() -> void:
	await MenuStack.show_message("Light switch.", 0)
	await MenuStack.show_choices(["On", "Off"])
	AudioDirector.play_sfx(61, 10)
	# SET_EVENT_GFX (opcode 0x54)
	# SET_SCREEN_TINT (opcode 0x0C)
	GameRegistry.set_switch(58, true)
	# END_BRANCH (opcode 0x39)

func run_event_036_id_061_p2() -> void:
	await MenuStack.show_message("Light switch.", 0)
	await MenuStack.show_choices(["On", "Off"])
	AudioDirector.play_sfx(61, 10)
	# SET_EVENT_GFX (opcode 0x54)
	# SET_SCREEN_TINT (opcode 0x0C)
	GameRegistry.set_switch(58, true)
	AudioDirector.play_bgm(15)
	AudioDirector.set_bgm_tempo_index(16)
	# SET_BGM_REVERB (opcode 0x15)
	# SET_HERO_FACING (opcode 0x49)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_037_id_062_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_038_id_063_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_039_id_064_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_040_id_065_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_041_id_066_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_042_id_068_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_043_id_069_p0() -> void:
	await MenuStack.show_message("\n          OFFICE", 4)
	GameRegistry.set_switch(111, false)
	# CALL_EVENT (opcode 0x0F)

func run_event_043_id_069_p1() -> void:
	await MenuStack.show_message("\n          OFFICE", 4)
	GameRegistry.set_switch(111, false)

func run_event_044_id_070_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_044_id_070_p1() -> void:
	AudioDirector.play_sfx(63, 11)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(63, 10)
	await MenuStack.show_message("This door is locked.\nIt says:\n   'CONFERENCE RM. A\"\nIf I only had the right\nKEY ...", 0)

func run_event_045_id_072_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_046_id_073_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_047_id_075_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_047_id_075_p1() -> void:
	await MenuStack.show_message("The file cabinet seems to\nbe stuck.", 0)

func run_event_048_id_076_p0() -> void:
	await ScreenFX.wait_psx_frames(5)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()

func run_event_048_id_076_p1() -> void:
	await MenuStack.show_message("This door is electronically\nsealed.\n\nThere's probably some kind\nof switch hidden near here\nthat will open it.", 0)

func run_event_049_id_077_p0() -> void:
	await MenuStack.show_message("There is a log book here.\nWill you read it?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.fade_screen_tint(7, 48, 48, 48)
	AudioDirector.play_bgm(27)
	await MenuStack.show_message("    - MANAGER'S LOG -\n\n4/12 -\n  'Today I received the\nplans for the 'Device.\" The\ndocuments are very old.\n15th century they tell me.\n   I am anxious to see if\nit can be built.\"\n\n7/20 -\n   'We have made much pro-\ngress over the past few\nmonths interpreting the\nancient documents. The dia-\ngrams and notations are\nvery detailed.\n   I expect a breakthrough\nany day now.\"\n\n8/13 -\n  'Closer yet to our\n'ultimate\" goal.  Computer\nmodels look very promising.\n  Today I gave the final\ngo-ahead.\"\n\n8/27 -\n  'We're in trouble. OSHA\nis coming. I was too dis-\ntracted with the project to\nnotice all the saftey vio-\nlations. I just hope it's\nnot too late to salvage the\nDevice.\"", 3)
	await ScreenFX.fade_screen_tint(7, 128, 128, 128)
	AudioDirector.play_bgm(6)
	# END_BRANCH (opcode 0x39)

func run_event_050_id_078_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_050_id_078_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_051_id_081_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_052_id_083_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_052_id_083_p1() -> void:
	AudioDirector.play_sfx(63, 11)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 10)
	await MenuStack.show_message("This door is locked.\nIt says:\n    'CONFERENCE RM. C\"\nIf I only had the right\nKEY ...", 0)

func run_event_053_id_085_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# OPEN_SAVE_MENU (opcode 0x3F)
	# END_BRANCH (opcode 0x39)

func run_event_054_id_087_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_054_id_087_p1() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_054_id_087_p2() -> void:
	AudioDirector.play_sfx(63, 10)
	AudioDirector.play_bgm(30)
	AudioDirector.set_bgm_tempo_index(15)
	GameRegistry.add_item(60, -1)
	await ScreenFX.wait_psx_frames(30)
	GameRegistry.set_switch(377, true)
	# TELEPORT (opcode 0x01)

func run_event_054_id_087_p3() -> void:
	AudioDirector.play_sfx(3, 17)
	AudioDirector.play_sfx(3, 16)
	AudioDirector.play_sfx(3, 17)
	await MenuStack.show_message("Security clearance code\nrequired to enter STORAGE\nROOM.", 0)

func run_event_055_id_088_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_055_id_088_p1() -> void:
	AudioDirector.play_sfx(63, 11)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(63, 10)
	await MenuStack.show_message("This door is locked.", 0)

func run_event_056_id_089_p0() -> void:
	await MenuStack.show_message("Enter the Screw Machine\nBreakroom?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_057_id_090_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	# MOVE_SELF (opcode 0x4F)

func run_event_057_id_090_p1() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(100, true)

func run_event_057_id_090_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_058_id_091_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(110, true)
	# TELEPORT (opcode 0x01)

func run_event_059_id_092_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(110, true)
	# TELEPORT (opcode 0x01)

func run_event_059_id_092_p1() -> void:
	await MenuStack.show_message("Unlock office door?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(62, 9)
	GameRegistry.set_switch(60, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_060_id_097_p0() -> void:
	await MenuStack.show_message("Enter password to override\nsecurity locks?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(30, 5)
	await MenuStack.show_message("Deactivating door locks.", 0)
	GameRegistry.set_switch(62, true)
	# END_BRANCH (opcode 0x39)

func run_event_060_id_097_p1() -> void:
	await MenuStack.show_message("Enter password to override\nsecurity locks?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(14, 14)
	await ScreenFX.wait_psx_frames(4)
	AudioDirector.play_sfx(14, 14)
	await MenuStack.show_message("You have entered an invalid\npassword.", 0)
	# END_BRANCH (opcode 0x39)

func run_event_061_id_098_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_062_id_100_p0() -> void:
	pass

func run_event_063_id_101_p0() -> void:
	await MenuStack.show_message("Do you wish to enter the\nventilation ducts?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_064_id_073_p0() -> void:
	pass

func run_event_064_id_073_p1() -> void:
	AudioDirector.play_sfx(62, 9)
	# CALL_EVENT (opcode 0x0F)

func run_event_065_id_072_p0() -> void:
	pass

func run_event_065_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_066_id_072_p0() -> void:
	pass

func run_event_066_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_067_id_072_p0() -> void:
	pass

func run_event_067_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_068_id_072_p0() -> void:
	pass

func run_event_068_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_069_id_074_p0() -> void:
	pass

func run_event_069_id_074_p1() -> void:
	AudioDirector.play_sfx(61, 14)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(35, 10)
	GameRegistry.set_switch(51, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_070_id_072_p0() -> void:
	pass

func run_event_070_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_071_id_072_p0() -> void:
	pass

func run_event_071_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_072_id_082_p0() -> void:
	pass

func run_event_072_id_082_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	await MenuStack.show_message("You found a file containing\na password!", 0)
	GameRegistry.add_item(60, 1)

func run_event_073_id_073_p0() -> void:
	pass

func run_event_073_id_073_p1() -> void:
	AudioDirector.play_sfx(62, 9)
	# CALL_EVENT (opcode 0x0F)

func run_event_074_id_067_p0() -> void:
	pass

func run_event_074_id_067_p1() -> void:
	AudioDirector.play_sfx(62, 11)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You took the\nCONFERENCE RM. 'C\" KEY.", 0)
	GameRegistry.add_item(43, 1)

func run_event_075_id_082_p0() -> void:
	pass

func run_event_075_id_082_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found a hammer for\ncracking open egg shells...\n\n...how seemingly unneces-\nsary.", 0)
	GameRegistry.add_item(51, 1)

func run_event_076_id_099_p0() -> void:
	pass

func run_event_076_id_099_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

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

func run_event_079_id_010_p0() -> void:
	pass

func run_event_079_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_080_id_010_p0() -> void:
	pass

func run_event_080_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_081_id_010_p0() -> void:
	pass

func run_event_081_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_082_id_010_p0() -> void:
	pass

func run_event_082_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_083_id_010_p0() -> void:
	pass

func run_event_083_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_084_id_010_p0() -> void:
	pass

func run_event_084_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_085_id_010_p0() -> void:
	pass

func run_event_085_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_086_id_010_p0() -> void:
	pass

func run_event_086_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_087_id_010_p0() -> void:
	pass

func run_event_087_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_088_id_010_p0() -> void:
	pass

func run_event_088_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_089_id_010_p0() -> void:
	pass

func run_event_089_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_090_id_010_p0() -> void:
	pass

func run_event_090_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_091_id_010_p0() -> void:
	pass

func run_event_091_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_092_id_010_p0() -> void:
	pass

func run_event_092_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_093_id_010_p0() -> void:
	pass

func run_event_093_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_094_id_010_p0() -> void:
	pass

func run_event_094_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_095_id_010_p0() -> void:
	pass

func run_event_095_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_096_id_010_p0() -> void:
	pass

func run_event_096_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_097_id_010_p0() -> void:
	pass

func run_event_097_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_098_id_067_p0() -> void:
	pass

func run_event_098_id_067_p1() -> void:
	AudioDirector.play_sfx(62, 11)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You took the\n  CONFERENCE RM. 'A\" KEY.", 0)
	GameRegistry.add_item(42, 1)

func run_event_099_id_095_p0() -> void:
	pass

func run_event_099_id_095_p1() -> void:
	await MenuStack.show_message("You checked the desk and\nfound:  100 loose change.", 0)
	AudioDirector.play_sfx(28, 13)
	GameRegistry.change_currency(100)

func run_event_100_id_073_p0() -> void:
	pass

func run_event_100_id_073_p1() -> void:
	AudioDirector.play_sfx(62, 9)
	# CALL_EVENT (opcode 0x0F)

func run_event_101_id_072_p0() -> void:
	pass

func run_event_101_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_102_id_073_p0() -> void:
	pass

func run_event_102_id_073_p1() -> void:
	AudioDirector.play_sfx(62, 9)
	# CALL_EVENT (opcode 0x0F)

func run_event_103_id_010_p0() -> void:
	pass

func run_event_103_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_104_id_010_p0() -> void:
	pass

func run_event_104_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_105_id_010_p0() -> void:
	pass

func run_event_105_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_106_id_010_p0() -> void:
	pass

func run_event_106_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_107_id_010_p0() -> void:
	pass

func run_event_107_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_108_id_010_p0() -> void:
	pass

func run_event_108_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_109_id_010_p0() -> void:
	pass

func run_event_109_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_110_id_010_p0() -> void:
	pass

func run_event_110_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_111_id_010_p0() -> void:
	pass

func run_event_111_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_112_id_010_p0() -> void:
	pass

func run_event_112_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_113_id_010_p0() -> void:
	pass

func run_event_113_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_114_id_010_p0() -> void:
	pass

func run_event_114_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_115_id_010_p0() -> void:
	pass

func run_event_115_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_116_id_010_p0() -> void:
	pass

func run_event_116_id_010_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_117_id_072_p0() -> void:
	pass

func run_event_117_id_072_p1() -> void:
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("You found a rickety, dried-\nout Wet Mop!", 0)
	GameRegistry.add_item(101, 1)

func run_event_118_id_028_p0() -> void:
	pass

func run_event_118_id_028_p1() -> void:
	await MenuStack.show_message("Imaginary monkey:\n   To find out what\ntreasures are hidden in\ntrash cans like this one,\ncheck them from the top.", 0)
	AudioDirector.play_sfx(77, 10)
