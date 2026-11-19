extends Node2D
## Generated PS1 RPG Maker map script for Map 09: Heat-Treat

@export var map_id: int = 9
@export var map_name: String = "Heat-Treat"
@export var bgm_id: int = 15
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	# REMOVE_PARTY (opcode 0x46)
	# REMOVE_PARTY (opcode 0x46)
	# REMOVE_PARTY (opcode 0x46)
	# SET_HERO_FACING (opcode 0x49)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(11, 9)
	# CALL_EVENT (opcode 0x0F)

func run_event_001_id_001_p1() -> void:
	AudioDirector.play_sfx(11, 9)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(365, false)
	GameRegistry.set_switch(449, true)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	AudioDirector.play_bgm(15)
	AudioDirector.set_bgm_tempo_index(6)
	# SET_PARTY (opcode 0x47)
	# MOVE_PARTY_TO (opcode 0x4B)
	GameRegistry.set_switch(290, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_001_id_001_p2() -> void:
	AudioDirector.play_sfx(11, 9)
	# SET_EVENT_GFX (opcode 0x54)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	AudioDirector.play_sfx(11, 9)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(116, false)
	GameRegistry.set_switch(281, false)

func run_event_001_id_001_p3() -> void:
	await MenuStack.show_message("\nPRIMARY HEAT-TREAT FURNACE", 0)
	AudioDirector.play_sfx(11, 9)
	# SET_EVENT_GFX (opcode 0x54)
	# MOVE_PARTY_TO (opcode 0x4B)
	AudioDirector.play_sfx(11, 9)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(116, true)

func run_event_002_id_002_p0() -> void:
	AudioDirector.play_bgm(0)
	# TELEPORT (opcode 0x01)

func run_event_002_id_002_p1() -> void:
	AudioDirector.play_sfx(33, 13)
	AudioDirector.play_sfx(38, 15)
	await ScreenFX.wait_psx_frames(20)
	# CALL_EVENT (opcode 0x0F)

func run_event_002_id_002_p2() -> void:
	AudioDirector.play_sfx(35, 9)
	await PartyCaterpillar.step_sequence(2, 1)
	# SHOW_PORTRAIT (opcode 0x42)
	# CHANGE_HP (opcode 0x24)

func run_event_003_id_003_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_004_id_004_p0() -> void:
	pass

func run_event_004_id_004_p1() -> void:
	pass

func run_event_004_id_004_p2() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(449, false)
	AudioDirector.play_sfx(11, 9)
	GameRegistry.set_switch(365, true)

func run_event_004_id_004_p3() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	await MenuStack.show_message("Thorin Sunderman:\n  You have shown true cour-\nage, Warriors.\nAs a token of my gratitude,\nallow me to upgradeth any\nKEEN FINE tool thou dost\nwield.\n\n\nFollow me!", 0)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(449, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_004_id_004_p4() -> void:
	await MenuStack.show_message("Thorin Sunderman:\n Ahhhh! I see that you wear\nthe armor of a WARRIOR!\n  Will you listen to my\ntale?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await ScreenFX.fade_screen_tint(7, 40, 40, 40)
	AudioDirector.play_bgm(14)
	await MenuStack.show_message("  'Long ago, my brethren,\nalthough dwarvish and very\ngrizzled, lived peacefully,\nhappilly serving NSK by\nforging the finest inner\nand outer rings the world\nhad ever seen.\n  Then, the order was given\nto forge a bearing so keen\nand fine it would make all\nothers look...       umm...\n...less keen and less fine.\n  We toiled many nights and\nweekend shifts, and finally\nwe finished it.\n  But our technological ac-\ncomplishment came at a bit-\nter price.\n  Those who handled the De-\nvice began acting strangely\nor even deranged, driven by\na sudden lust for power.\n  They turned on me, then\non each other. Friends be-\ncame enemies. MY friend al-\nso became my enemy...\n   He no longer acts of his\nown will and has locked\nhimself in the H.T. Office,\nguarding the temperature\ncontrols with a great\nWeapon!\"", 3)
	await ScreenFX.fade_screen_tint(6, 128, 128, 128)
	await ScreenFX.fade_screen_tint(1, 128, 56, 40)
	await MenuStack.show_message("Thorin:\n  That is my tale.", 0)
	AudioDirector.play_bgm(15)
	# END_BRANCH (opcode 0x39)

func run_event_005_id_005_p0() -> void:
	pass

func run_event_005_id_005_p1() -> void:
	await MenuStack.show_message("Tim:\n  I can't do it...\n\nJames:\n  Then let me do it! Here-", 0)
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message("NOOO!!!", 2)
	# INN_RESTORE (opcode 0x5B)
	# BOSS_BATTLE (opcode 0x31)
	AudioDirector.play_bgm(24)
	await MenuStack.show_message("Colby:\n  James, reflect his\nPiercing Wit!", 0)
	AudioDirector.play_sfx(14, 10)
	AudioDirector.play_sfx(32, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(46, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(40, 10)
	await MenuStack.show_message("Craig:\nIt worked! Tim's paralized!\n\nJames:\n  Now we just need to get\nthat ring off his finger.\nColby, use your Hook. I\ndon't think it's safe to\ntouch it.\nColby:\n  OK. Here goes-", 0)
	# SET_LEADER (opcode 0x48)
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(47, 10)
	await MenuStack.show_message("Colby:\n It's stuck!\n\nCraig:\n Hurry, before he cures\nhimself!\nColby:\n  I'm ... trying!\n\nJames:\n Sorry, Tim-\n\nColby:\n  No, James, not the\nFLAME HOOK!", 0)
	# SET_LEADER (opcode 0x48)
	AudioDirector.play_sfx(57, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(38, 10)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(17, 10)
	GameRegistry.set_switch(334, true)
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message("OWWWWW!!!!", 2)
	# CALL_EVENT (opcode 0x0F)

func run_event_005_id_005_p2() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message("Tim:\n   NO!!\nIt is MY burden to carry!!!", 0)
	# SET_EVENT_DIR (opcode 0x4E)
	await ScreenFX.flash_screen()

func run_event_005_id_005_p3() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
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
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.add_item(129, -1)
	GameRegistry.change_currency(-100)
	await MenuStack.show_message("Your Keen Fine Hook was\nHeat-Treated and upgraded\nto a -\n\n       FLAME Hook!!\n\nThorin:\n With this weapon thou will\nsmite thy foes mightily!\nIt's also quite useful as a\nsteel drum smasher and\nloofah.", 0)
	GameRegistry.add_item(3, 1)

func run_event_005_id_005_p4() -> void:
	await MenuStack.show_message("Thorin:\n  Bringeth a KEEN FINE tool\nto upgrade.\n   ... And more Change.", 0)

func run_event_005_id_005_p5() -> void:
	pass

func run_event_006_id_006_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_006_id_006_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_006_id_006_p2() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Scurvy:\n  Well, Molder, it looks\nlike our work here is done.", 0)
	await MenuStack.show_message("Molder:\n  Yeah...     let's go.", 0)
	# CALL_EVENT (opcode 0x0F)

func run_event_006_id_006_p3() -> void:
	await MenuStack.show_message("Molder:\n  That thing has to be de-\nstroyed!", 0)

func run_event_006_id_006_p4() -> void:
	await MenuStack.show_message("There he is!", 2)
	# CALL_EVENT (opcode 0x0F)

func run_event_006_id_006_p5() -> void:
	pass

func run_event_007_id_007_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_007_id_007_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_007_id_007_p2() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_007_id_007_p3() -> void:
	await MenuStack.show_message("Scurvy:\n  I would like to examine\nit.", 0)

func run_event_007_id_007_p4() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Molder:\n   You have it...\n   don't you?\n   Listen very carefully:\nThe longer that thing\nexists, the more it will\ndestablize reality around\nit.", 0)
	AudioDirector.play_sfx(33, 8)
	await ScreenFX.fade_to_black()
	await MenuStack.show_message("Molder:\n   It has to be destroyed.\n\nScurvy:\nMolder, stop harassing him.\n\n  Can I take a look at that\nball-bearing, janitor? If I\ncould just get it to a lab\nand run some tests-", 0)
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_007_id_007_p5() -> void:
	pass

func run_event_008_id_008_p0() -> void:
	pass

func run_event_008_id_008_p1() -> void:
	AudioDirector.play_sfx(51, 8)
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.flash_screen()

func run_event_008_id_008_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_009_id_009_p0() -> void:
	pass

func run_event_009_id_009_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_009_id_009_p2() -> void:
	pass

func run_event_010_id_010_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_011_id_011_p0() -> void:
	pass

func run_event_011_id_011_p1() -> void:
	await MenuStack.show_message("Thorin:\n  Shall I taketh thine Keen\nFine Hook and upgradeth it\nfor 100 Change?", 0)

func run_event_011_id_011_p2() -> void:
	pass

func run_event_012_id_012_p0() -> void:
	pass

func run_event_012_id_012_p1() -> void:
	pass

func run_event_013_id_013_p0() -> void:
	pass

func run_event_013_id_013_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_013_id_013_p2() -> void:
	GameRegistry.set_switch(18, false)
	# CALL_EVENT (opcode 0x0F)

func run_event_013_id_013_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_013_id_013_p4() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(135, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_013_id_013_p5() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(135, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_013_id_013_p6() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(135, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_013_id_013_p7() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_014_id_014_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	AudioDirector.play_sfx(30, 13)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	await MenuStack.show_message("100 loose change", 0)
	AudioDirector.play_sfx(28, 13)
	GameRegistry.change_currency(100)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Mentos", 0)
	GameRegistry.add_item(88, 1)
	# ELSE_BRANCH (opcode 0x3A)
	await MenuStack.show_message("Trash", 0)
	GameRegistry.add_item(134, 1)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Over-Alls!", 0)
	GameRegistry.add_item(20, 1)
	# ELSE_BRANCH (opcode 0x3A)
	await MenuStack.show_message("Nutrients", 0)
	GameRegistry.add_item(8, 1)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Pure-Energy!", 0)
	GameRegistry.add_item(63, 1)
	# ELSE_BRANCH (opcode 0x3A)
	await MenuStack.show_message("Ear Plugs!", 0)
	GameRegistry.add_item(57, 1)

func run_event_014_id_014_p1() -> void:
	await MenuStack.show_message("Towing a trash can already!", 0)

func run_event_014_id_014_p2() -> void:
	await MenuStack.show_message("Set free?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(18, false)
	# END_BRANCH (opcode 0x39)

func run_event_014_id_014_p3() -> void:
	GameRegistry.set_switch(331, true)
	await MenuStack.show_message("A wild TRASH CAN!\nWrangle and haul it in with\na HOOK.", 0)

func run_event_014_id_014_p4() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(49, 12)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("You Hooked it!", 0)
	GameRegistry.set_switch(18, true)

func run_event_014_id_014_p5() -> void:
	AudioDirector.play_sfx(50, 10)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(21, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(67, 8)
	# CHANGE_HP (opcode 0x24)
	await MenuStack.show_message("You were not victorious.\nHP -5", 0)

func run_event_014_id_014_p6() -> void:
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("  A beam of sunlight has\npenetrated the gloom, re-\nstoring your vitality.", 0)
	# CURE_STATUS (opcode 0x2A)
	# CHANGE_HP (opcode 0x24)
	# CHANGE_MP (opcode 0x25)

func run_event_015_id_015_p0() -> void:
	GameRegistry.set_switch(112, true)
	# TELEPORT (opcode 0x01)

func run_event_016_id_017_p0() -> void:
	pass

func run_event_016_id_017_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_016_id_017_p2() -> void:
	GameRegistry.set_switch(18, false)
	# CALL_EVENT (opcode 0x0F)

func run_event_016_id_017_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_016_id_017_p4() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(136, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_016_id_017_p5() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(136, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_016_id_017_p6() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.add_item(136, 1)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_016_id_017_p7() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_017_id_018_p0() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(18, false)
	GameRegistry.set_switch(17, true)
	GameRegistry.add_item(136, -1)
	# END_BRANCH (opcode 0x39)

func run_event_017_id_018_p1() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(18, false)
	GameRegistry.set_switch(16, true)
	GameRegistry.add_item(135, -1)
	# END_BRANCH (opcode 0x39)

func run_event_017_id_018_p2() -> void:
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

func run_event_017_id_018_p3() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 13)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(134, -1)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +25!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_017_id_018_p4() -> void:
	await MenuStack.show_message("\n    Heat Treat Dumpster", 0)

func run_event_018_id_041_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_019_id_047_p0() -> void:
	pass

func run_event_019_id_047_p1() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)
	AudioDirector.play_sfx(46, 10)
	GameRegistry.set_switch(115, true)
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_019_id_047_p2() -> void:
	pass

func run_event_020_id_054_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_020_id_054_p1() -> void:
	AudioDirector.play_sfx(63, 11)
	await MenuStack.show_message("This door is locked.\nIt says: 'H.T. Office.\"", 0)

func run_event_021_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_022_id_067_p0() -> void:
	await ScreenFX.flash_screen()
	await ScreenFX.wait_psx_frames(10)
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	AudioDirector.set_bgm_volume_level(4)
	AudioDirector.play_bgm(18)
	AudioDirector.set_bgm_tempo_index(3)
	await MenuStack.show_message("Cart:\n  Hop in!", 0)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	GameRegistry.set_switch(285, true)
	# REMOVE_PARTY (opcode 0x46)
	# ADD_PARTY (opcode 0x45)
	# ADD_PARTY (opcode 0x45)
	# ADD_PARTY (opcode 0x45)
	# ADD_PARTY (opcode 0x45)
	# SET_LEADER (opcode 0x48)
	# SET_HERO_GFX (opcode 0x43)
	# TELEPORT (opcode 0x01)

func run_event_022_id_067_p1() -> void:
	# SET_SCREEN_TINT (opcode 0x0C)
	await ScreenFX.fade_screen_tint(7, 128, 56, 40)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("James:\n  Tim, did you do it?\n\nTim:\n  Huh?\n\nJames:\n Did you throw the RING in?\n\nTim:\n  Oh,...  umm...\n                    ...no.", 0)
	# CALL_EVENT (opcode 0x0F)

func run_event_022_id_067_p2() -> void:
	pass

func run_event_023_id_070_p0() -> void:
	AudioDirector.play_bgm(15)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("---", 2)
	await MenuStack.show_message("Ahhhhhh-", 2)
	await MenuStack.show_message("---", 2)
	await MenuStack.show_message("Ahhhhhh-", 2)
	await MenuStack.show_message("---", 2)
	await MenuStack.show_message("Ahhhhhh-", 2)
	await MenuStack.show_message("---", 2)
	await MenuStack.show_message("Ahhhhhh-", 2)
	await MenuStack.show_message("James:\n  Sorry about your finger,\nman.\nTim:\n I hate to think about what\ncould have happened if you\nhadn't cut it off though...", 0)
	await ScreenFX.wait_psx_frames(20)
	await MenuStack.show_message("Tim:\n  I understand now...\n\n  The RING. It was alive.\nThat nasty D4M grease must\nhave somehow given it a\ndim consciousness...\n\n   ...But it needed a host.\nColby:\n  Why?\n\nTim:\n  Because... it couldn't\nspin itself-\nJames:\n  And go to where it truely\nbelonged.\nCraig:\n The Nether NSK.\n\nTim:\n  Eventually, it melded\ncompletely with its first\nvictim and they became one.\n  That was almost my fate\nas well...", 0)
	AudioDirector.set_bgm_volume_level(4)
	AudioDirector.play_bgm(13)
	# CALL_EVENT (opcode 0x0F)

func run_event_023_id_070_p1() -> void:
	pass

func run_event_024_id_076_p0() -> void:
	pass

func run_event_024_id_076_p1() -> void:
	pass

func run_event_025_id_078_p0() -> void:
	pass

func run_event_025_id_078_p1() -> void:
	pass

func run_event_026_id_090_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(366, true)
	# TELEPORT (opcode 0x01)

func run_event_026_id_090_p1() -> void:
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
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(366, true)
	# TELEPORT (opcode 0x01)

func run_event_027_id_095_p0() -> void:
	pass

func run_event_027_id_095_p1() -> void:
	pass

func run_event_028_id_097_p0() -> void:
	pass

func run_event_028_id_097_p1() -> void:
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(2, 2)
	AudioDirector.play_sfx(56, 8)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, false)

func run_event_028_id_097_p2() -> void:
	await MenuStack.show_message("Step through door?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(44, true)
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(0, 1)
	# RESET_CAMERA (opcode 0x4C)
	# HIDE_HERO (opcode 0x40)
	AudioDirector.play_sfx(56, 8)
	# SET_EVENT_GFX (opcode 0x54)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_029_id_098_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_030_id_099_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# OPEN_SAVE_MENU (opcode 0x3F)
	# END_BRANCH (opcode 0x39)

func run_event_031_id_100_p0() -> void:
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("\n       HEAT - TREAT", 4)
	GameRegistry.set_switch(114, false)

func run_event_031_id_100_p1() -> void:
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("\n       HEAT - TREAT", 4)
	GameRegistry.set_switch(114, false)
	GameRegistry.set_switch(116, false)
	# SCREEN_SHAKE (opcode 0x08)
	await MenuStack.show_message("The heat is unbearable!!", 0)
	# SET_HERO_FACING (opcode 0x49)
	AudioDirector.play_sfx(38, 9)
	# TELEPORT (opcode 0x01)

func run_event_031_id_100_p2() -> void:
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("\n       HEAT - TREAT", 4)
	GameRegistry.set_switch(114, false)
	GameRegistry.set_switch(117, false)
	await MenuStack.show_message("The heat is unbearable!!", 0)
	# SET_HERO_FACING (opcode 0x49)
	AudioDirector.play_sfx(38, 9)
	# TELEPORT (opcode 0x01)

func run_event_031_id_100_p3() -> void:
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("\n       HEAT - TREAT", 4)
	GameRegistry.set_switch(114, false)
	GameRegistry.set_switch(118, false)
	await MenuStack.show_message("The heat is unbearable!!", 0)
	# SET_HERO_FACING (opcode 0x49)
	AudioDirector.play_sfx(38, 9)
	# TELEPORT (opcode 0x01)

func run_event_031_id_100_p4() -> void:
	pass

func run_event_032_id_102_p0() -> void:
	GameRegistry.set_switch(113, true)
	# TELEPORT (opcode 0x01)

func run_event_033_id_110_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(366, false)
	# TELEPORT (opcode 0x01)

func run_event_034_id_117_p0() -> void:
	await ScreenFX.wait_psx_frames(10)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()

func run_event_034_id_117_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_035_id_117_p0() -> void:
	pass

func run_event_035_id_117_p1() -> void:
	AudioDirector.play_sfx(58, 10)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.flash_screen()
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(43, 10)
	GameRegistry.set_switch(109, true)
	await ScreenFX.wait_psx_frames(10)
	# CALL_EVENT (opcode 0x0F)

func run_event_036_id_072_p0() -> void:
	pass

func run_event_036_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_037_id_016_p0() -> void:
	pass

func run_event_037_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(62, 1)

func run_event_038_id_072_p0() -> void:
	pass

func run_event_038_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_039_id_072_p0() -> void:
	pass

func run_event_039_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_040_id_072_p0() -> void:
	pass

func run_event_040_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_041_id_032_p0() -> void:
	pass

func run_event_041_id_032_p1() -> void:
	await ScreenFX.fade_screen_tint(1, 136, 40, 40)
	AudioDirector.play_sfx(6, 11)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(6, 9)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(6, 11)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(6, 12)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(6, 9)
	# SET_HERO_FACING (opcode 0x49)
	# INN_RESTORE (opcode 0x5B)
	await MenuStack.show_message("Tim:\n  Whoa! What the heck is\nthat!\nColby:\n Oh no, the Bearded Wraith!", 0)
	# FLASH_BRIEF (opcode 0x09)
	AudioDirector.play_bgm(0)
	# BATTLE (opcode 0x30)
	AudioDirector.play_bgm(28)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_HERO_FACING (opcode 0x49)
	# SCREEN_EFFECT (opcode 0x32)
	await ScreenFX.fade_screen_tint(1, 128, 56, 40)
	await MenuStack.show_message("Beside the Bearded Wraith\nyou found:\n\n\n     Jim's Dust Pan!!!", 0)
	GameRegistry.add_item(27, 1)
	GameRegistry.set_switch(178, true)
	GameRegistry.add_item(41, -1)
	await MenuStack.show_message("\n    New SKILL unlocked!", 0)

func run_event_042_id_110_p0() -> void:
	pass

func run_event_042_id_110_p1() -> void:
	AudioDirector.play_sfx(62, 11)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You took the\n  H.T. OFFICE KEY.", 0)
	GameRegistry.add_item(41, 1)

func run_event_043_id_072_p0() -> void:
	pass

func run_event_043_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_044_id_002_p0() -> void:
	pass

func run_event_044_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)

func run_event_045_id_002_p0() -> void:
	pass

func run_event_045_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)
	GameRegistry.set_switch(496, true)

func run_event_046_id_016_p0() -> void:
	pass

func run_event_046_id_016_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	GameRegistry.add_item(49, 1)

func run_event_047_id_002_p0() -> void:
	pass

func run_event_047_id_002_p1() -> void:
	AudioDirector.play_sfx(16, 10)

func run_event_048_id_072_p0() -> void:
	pass

func run_event_048_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_049_id_019_p0() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(18, false)
	GameRegistry.set_switch(17, true)
	GameRegistry.add_item(136, -1)
	# END_BRANCH (opcode 0x39)

func run_event_049_id_019_p1() -> void:
	await MenuStack.show_message("Secure wild trash can?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(34, 10)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(21, 9)
	GameRegistry.set_switch(18, false)
	GameRegistry.set_switch(16, true)
	GameRegistry.add_item(135, -1)
	# END_BRANCH (opcode 0x39)

func run_event_049_id_019_p2() -> void:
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

func run_event_049_id_019_p3() -> void:
	await MenuStack.show_message("Deposit trash?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(42, 13)
	await ScreenFX.wait_psx_frames(2)
	GameRegistry.add_item(134, -1)
	# GIVE_EXP (opcode 0x26)
	AudioDirector.play_sfx(77, 10)
	await MenuStack.show_message("Whimsy +25!", 0)
	# END_BRANCH (opcode 0x39)

func run_event_049_id_019_p4() -> void:
	await MenuStack.show_message("\n    Heat Treat Dumpster", 0)

func run_event_050_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_051_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_052_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_053_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_054_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_055_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_056_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_057_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_058_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_059_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_060_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_061_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_062_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_063_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_064_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_065_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_066_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_067_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_068_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_069_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_070_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_071_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_072_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_073_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_074_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_075_id_056_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_076_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_077_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_078_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_079_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_080_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_081_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_082_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_083_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_084_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_085_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_086_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_087_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_088_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_089_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_090_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_091_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_092_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_093_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_094_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_095_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_096_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_097_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_098_id_062_p0() -> void:
	AudioDirector.play_sfx(38, 13)
	await MenuStack.show_message("You've been 'Heat-treated\".\n(HP -25)", 0)
	# CHANGE_HP (opcode 0x24)
	# TELEPORT (opcode 0x01)

func run_event_099_id_010_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_100_id_010_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_101_id_010_p0() -> void:
	GameRegistry.set_switch(114, true)
	# TELEPORT (opcode 0x01)

func run_event_102_id_030_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_103_id_030_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_104_id_030_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_105_id_030_p0() -> void:
	GameRegistry.set_switch(119, true)
	# TELEPORT (opcode 0x01)

func run_event_106_id_103_p0() -> void:
	GameRegistry.set_switch(113, true)
	# TELEPORT (opcode 0x01)

func run_event_107_id_103_p0() -> void:
	GameRegistry.set_switch(113, true)
	# TELEPORT (opcode 0x01)

func run_event_108_id_103_p0() -> void:
	GameRegistry.set_switch(113, true)
	# TELEPORT (opcode 0x01)

func run_event_109_id_103_p0() -> void:
	GameRegistry.set_switch(113, true)
	# TELEPORT (opcode 0x01)

func run_event_110_id_021_p0() -> void:
	GameRegistry.set_switch(112, true)
	# TELEPORT (opcode 0x01)

func run_event_111_id_021_p0() -> void:
	GameRegistry.set_switch(112, true)
	# TELEPORT (opcode 0x01)

func run_event_112_id_021_p0() -> void:
	GameRegistry.set_switch(112, true)
	# TELEPORT (opcode 0x01)

func run_event_113_id_021_p0() -> void:
	GameRegistry.set_switch(112, true)
	# TELEPORT (opcode 0x01)

func run_event_114_id_005_p0() -> void:
	pass

func run_event_114_id_005_p1() -> void:
	await MenuStack.show_message("Thorin:\n  Shall I taketh thine Keen\nFine Hook and upgradeth it\nfor 100 Change?", 0)

func run_event_114_id_005_p2() -> void:
	pass
