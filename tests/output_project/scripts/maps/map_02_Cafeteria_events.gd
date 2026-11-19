extends Node2D
## Generated PS1 RPG Maker map script for Map 02: Cafeteria

@export var map_id: int = 2
@export var map_name: String = "Cafeteria"
@export var bgm_id: int = 4
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	AudioDirector.play_bgm(18)
	AudioDirector.set_bgm_tempo_index(3)
	# SET_PARTY (opcode 0x47)
	await PartyCaterpillar.step_sequence(0, 3)
	# SET_HERO_FACING (opcode 0x49)
	# CALL_EVENT (opcode 0x0F)

func run_event_000_id_000_p0() -> void:
	await MenuStack.show_message("       W E L C O M E\n            to\n            NSK", 0)

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(111, true)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_001_id_001_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_002_id_002_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(111, true)
	# TELEPORT (opcode 0x01)

func run_event_002_id_002_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("Door is locked.\n\nIt says: 'OFFICE\"", 0)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_003_id_003_p1() -> void:
	await MenuStack.show_message("Scurvy:\n  I need to investigate\nQuality Control but the\nonly safe route is through\nthis blocked door...", 0)

func run_event_003_id_003_p2() -> void:
	pass

func run_event_004_id_004_p0() -> void:
	AudioDirector.play_sfx(11, 8)
	await ScreenFX.wait_psx_frames(5)
	await PartyCaterpillar.step_sequence(0, 1)
	GameRegistry.set_switch(112, true)
	# TELEPORT (opcode 0x01)

func run_event_004_id_004_p1() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(138, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_004_id_004_p2() -> void:
	GameRegistry.set_switch(293, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_004_id_004_p3() -> void:
	GameRegistry.set_switch(294, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_004_id_004_p4() -> void:
	GameRegistry.set_switch(293, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_004_id_004_p5() -> void:
	AudioDirector.play_sfx(63, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_005_id_005_p0() -> void:
	await MenuStack.show_message("I hope this isn't ...\nJames'blood.", 0)

func run_event_006_id_006_p0() -> void:
	pass

func run_event_006_id_006_p1() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("NSKer:\n  Would you like to rest\na while on this locker room\nbench?\n   Cost: 10 Change", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.change_currency(-10)
	AudioDirector.play_bgm(21)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await ScreenFX.wait_psx_frames(40)
	# SET_HERO_FACING (opcode 0x49)
	AudioDirector.play_sfx(77, 10)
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
	await ScreenFX.flash_screen()
	# END_BRANCH (opcode 0x39)
	await ScreenFX.flash_screen()

func run_event_006_id_006_p2() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("NSKer:\n  Would you like to rest\na while on this locker room\nbench?\n   Cost: 10 Change", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.change_currency(-10)
	AudioDirector.play_bgm(21)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await ScreenFX.wait_psx_frames(40)
	# SET_HERO_FACING (opcode 0x49)
	AudioDirector.play_sfx(77, 10)
	# CURE_STATUS (opcode 0x2A)
	# CHANGE_HP (opcode 0x24)
	# CHANGE_MP (opcode 0x25)
	# SET_HERO_GFX (opcode 0x43)
	await ScreenFX.fade_screen_tint(7, 128, 128, 128)
	await ScreenFX.flash_screen()
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	await ScreenFX.flash_screen()

func run_event_006_id_006_p3() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("NSKer:\n  Would you like to rest\na while on this locker room\nbench?\n   Cost: 10 Change", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("NSKer:\n  Sorry, come back when you\nhave more Change.", 0)
	await ScreenFX.flash_screen()
	# END_BRANCH (opcode 0x39)
	await ScreenFX.flash_screen()

func run_event_007_id_007_p0() -> void:
	pass

func run_event_007_id_007_p1() -> void:
	AudioDirector.play_sfx(18, 7)
	# BOSS_BATTLE (opcode 0x31)
	AudioDirector.play_sfx(8, 7)
	# TELEPORT (opcode 0x01)

func run_event_008_id_008_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_008_id_008_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("Door is locked.", 0)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_009_id_009_p1() -> void:
	AudioDirector.play_sfx(63, 8)
	await ScreenFX.wait_psx_frames(2)
	AudioDirector.play_sfx(63, 9)
	await MenuStack.show_message("This door is blocked.", 0)

func run_event_010_id_010_p0() -> void:
	pass

func run_event_010_id_010_p1() -> void:
	AudioDirector.play_bgm(15)
	GameRegistry.set_switch(80, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_011_id_011_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_012_id_012_p0() -> void:
	pass

func run_event_012_id_012_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(73, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_013_id_013_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_013_id_013_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_013_id_013_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_013_id_013_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_013_id_013_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_014_id_014_p0() -> void:
	await MenuStack.show_message("Duane:\n   I'll see you in the next\nbreakroom!", 0)
	AudioDirector.play_bgm(4)

func run_event_014_id_014_p1() -> void:
	# SHOP (opcode 0x2D)
	AudioDirector.play_bgm(4)

func run_event_014_id_014_p2() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n  Hi Tim! How can I\nhelp ya?", 0)
	await MenuStack.show_choices(["Shop", "My Hook broke", "Exit"])
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Duane:\n  Ah yes, those Hooks have\nbeen known to break about\n30% of the time.\nYou haven't been using it\nto pry open locked doors or\nanything like that, have\nyou?", 0)
	await MenuStack.show_message("umm...", 1)
	await MenuStack.show_message("Duane:\n Well I don't do refunds...\n\n...but I suppose I could\nexchange that broken hook\nfor another Rusty Hook...\n\n...Just this once.\n\nWhaddaya say?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("Duane:\n  There ya be.", 0)
	GameRegistry.add_item(1, -1)
	GameRegistry.add_item(1, 1)
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_bgm(4)
	# ELSE_BRANCH (opcode 0x3A)
	# CALL_EVENT (opcode 0x0F)

func run_event_014_id_014_p3() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n  Hi Tim! How can I\nhelp ya?", 0)
	await MenuStack.show_choices(["Shop", "Exit"])
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_014_id_014_p4() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	AudioDirector.play_bgm(25)
	await MenuStack.show_choices(["Shop", "Talk to Duane", "Exit"])
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Duane:\n   Got anything for me yet?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Duane:\n   That's all he wanted?!\nIt is a strange article,\nbut I was hoping for more.\n\n\nWell, here's your payment-", 0)
	GameRegistry.add_item(58, -1)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You got a -", 0)
	AudioDirector.play_sfx(74, 7)
	await MenuStack.show_message("\n        RUSTY Hook?\n\nTim:\n   Hey! You said I'd get a\nKEEN Hook!\nDuane:\n   No. I said 'how does a\nKeen Hook sound\".\nThey sound pretty good, but\nthey ain't cheap, son.\n   Enjoy!", 0)
	GameRegistry.add_item(1, 1)
	AudioDirector.play_bgm(4)
	GameRegistry.set_switch(205, true)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_bgm(4)

func run_event_014_id_014_p5() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	AudioDirector.play_bgm(25)
	await MenuStack.show_choices(["Shop", "Talk to Duane", "Exit"])
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Duane:\n   Got anything for me yet?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Duane:\n  That's old news!", 0)
	AudioDirector.play_bgm(4)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_bgm(4)

func run_event_014_id_014_p6() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	AudioDirector.play_bgm(25)
	await MenuStack.show_message("Duane:\n  Hi Tim! How can I\nhelp ya?", 0)
	await MenuStack.show_choices(["Shop", "Learn about 'Saving Steps\"", "Exit"])
	# SHOP (opcode 0x2D)
	await MenuStack.show_message("Duane:\n   Kinda pricey huh?\nWell that's cuz I'm greedy.\n   I'll tell ya what. I'd\nbe willin'to work somethin'\nout with ya though.\n   What I need is money.\nThat's how I run this\nbusiness, see? But it also\nruns on something else\nequally important.", 0)
	await ScreenFX.wait_psx_frames(5)
	await MenuStack.show_message("\n      'Information.\"", 0)
	await ScreenFX.wait_psx_frames(5)
	await MenuStack.show_message("Duane:\n   Right?\n\nTim:\n   Yeah, so?\n\nDuane:\n   If you could gather some\n'info\" for me, maybe I\ncould return the favor.\n   How does a Keen Hook\nsound?", 0)
	await MenuStack.show_choices(["I'm interested.", "I'm not interested."])
	await MenuStack.show_message("Duane:\n   OK, listen up.\n\nThere's a guy in the cafe-\nteria who's been snooping\naround, asking questions.\nI want you to find out what\nhe's lookin' for, and bring\nthat info back to me.\n   Your 'payment\" will be\nwaiting.", 0)
	AudioDirector.play_bgm(4)
	GameRegistry.set_switch(200, true)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Duane:\n   Then I'll see you in the\nnext breakroom...\nIf you survive.", 0)
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Duane:\n  It's frustrating when you\nhave to retrace your steps.\nTo avoid wasting time and\nbecoming aggravated, Save\nyour Steps!  It's easy -\n  Just pick up a phone and\n  push the 'x\" button.", 0)
	AudioDirector.play_bgm(4)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_bgm(4)

func run_event_015_id_015_p0() -> void:
	await MenuStack.show_message("Escape for a while?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(11, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.wait_psx_frames(5)
	await PartyCaterpillar.step_sequence(2, 1)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_016_id_016_p0() -> void:
	AudioDirector.play_sfx(36, 9)
	GameRegistry.set_switch(170, false)
	# TELEPORT (opcode 0x01)

func run_event_017_id_017_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_017_id_017_p1() -> void:
	await ScreenFX.wait_psx_frames(10)
	# SCREEN_EFFECT (opcode 0x32)
	# SHOW_HERO (opcode 0x41)
	# CALL_EVENT (opcode 0x0F)

func run_event_017_id_017_p2() -> void:
	pass

func run_event_017_id_017_p3() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	AudioDirector.play_sfx(53, 10)
	GameRegistry.set_switch(99, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_017_id_017_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_017_id_017_p5() -> void:
	# SET_EVENT_DIR (opcode 0x4E)
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Hey!!\nMy cart has returned!!", 0)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	# REMOVE_PARTY (opcode 0x46)
	GameRegistry.set_switch(266, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_017_id_017_p6() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_017_id_017_p7() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n  You've done well Tim,\nhowever, my Cart is still\nat large.", 0)
	AudioDirector.play_bgm(4)

func run_event_017_id_017_p8() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Good job! As payment, I\nwill give you some advice -\n  Don't eat yellow snow!", 0)
	await MenuStack.show_message("Ummm", 1)
	await ScreenFX.wait_psx_frames(6)
	await MenuStack.show_message("Thanks?", 1)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("Jim:\n  Also too, take this -", 0)
	AudioDirector.play_sfx(9, 11)
	await MenuStack.show_message("You got -\n    Jim's Snickers Bar!", 0)
	await MenuStack.show_message("Jim:\n  Use it in battle for a\npower boost!", 0)
	GameRegistry.add_item(90, 1)
	GameRegistry.set_switch(9, true)
	AudioDirector.play_bgm(4)

func run_event_017_id_017_p9() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n  If you clean up that dirt\nin the GRIND break room,\nI will teach you something.", 0)
	AudioDirector.play_bgm(4)

func run_event_017_id_017_p10() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   You found my DUST PAN!\n\n\n      Good boy, Roy!!\n\nNow you can finish cleaning\nup that dirt in the Grind\nbreak room.", 0)
	AudioDirector.play_bgm(4)
	GameRegistry.set_switch(244, true)

func run_event_017_id_017_p11() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n To enter HEAT-TREAT you'll\nneed to don the armor of a\nwarrior...\n\n\n  ...Try checking in the\nCrib.", 0)
	AudioDirector.play_bgm(4)

func run_event_017_id_017_p12() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Wowwy-zowwy!\nYou found my DUST-MOP!\nTim:\n   We took it from Steve\nHuddle in one of the Filter\nRooms.\n   It appeared that he was\nusing it to guard a portal\nthat led to the main Filter\nRoom.\n\nJim:\n   Those supervisors think\nthey own everything. How do\nthey expect us to fight the\nwar against dirt without\nour weapons?\n   Thinking in terms of\nfighting the war against\ndirt -\n Here, this will help -", 0)
	# SCREEN_EFFECT (opcode 0x32)
	# LEARN_MAGIC (opcode 0x2B)
	# LEARN_MAGIC (opcode 0x2B)
	# LEARN_MAGIC (opcode 0x2B)
	await MenuStack.show_message("You learned:\n       'LIME-AWAY\"!", 0)
	await MenuStack.show_message("Jim:\n   Be careful, this product\ncan be 'harmful or fatal if\nswallowed -\"\n\n\nTim:\n  '- By our foes!\"\n\nEveryone:\n HA-HA-HA-HA-HA-HA-HA-HA...\n                  ...ahhhh.", 0)
	AudioDirector.play_bgm(4)
	GameRegistry.set_switch(243, true)

func run_event_017_id_017_p13() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Have you found any more\nof my weapons yet?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Jim:\n  Have you searched GRIND?", 0)
	AudioDirector.play_bgm(4)

func run_event_017_id_017_p14() -> void:
	AudioDirector.play_bgm(16)
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("Jim:\n  MY BROOM!!! You found it!\nMucho appeciato, Tim.\nYou have done well, but\nthere is still much work to\nbe done.\nMy DUST PAN, DUST-MOP and\nCART are still at large.\nTo help you complete the\ntask of finding these, I\ngive you -", 0)
	# SCREEN_EFFECT (opcode 0x32)
	# LEARN_MAGIC (opcode 0x2B)
	# LEARN_MAGIC (opcode 0x2B)
	await MenuStack.show_message("You learned:\n       'LAVA SOAP\"!", 0)
	await MenuStack.show_message("Jim:\n   Use this when you are\nfeeling ill.", 0)
	AudioDirector.play_bgm(4)
	GameRegistry.set_switch(150, true)

func run_event_017_id_017_p15() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Have you found any more\nof my weapons yet?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Jim:\n  The SCREW-MACHINE would\nbe a good place to look.", 0)
	AudioDirector.play_bgm(4)

func run_event_017_id_017_p16() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Thanks-a-rot Timothy!\n\nAs a reward I will teach\nyou a new Move -", 0)
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("You learned:\n      'SIMPLE GREEN\"!", 0)
	await MenuStack.show_message("Tim:\n   Thanks, Jim!", 0)
	# LEARN_MAGIC (opcode 0x2B)
	# LEARN_MAGIC (opcode 0x2B)
	await MenuStack.show_message("Jim:\n  You're welcome, but there\nis much more to learn.\n  I will be here to help\ntrain you the Janitorial\nSkills needed.", 0)
	await MenuStack.show_message("  Return when you need\ntraining.\n\n  You may keep my mop for\nnow. It is a trusty mop and\nit will serve you well. In\ntime, you'll learn the full\npotential of this weapon.\n\n\n           Ta-ta!", 0)
	GameRegistry.set_switch(76, true)
	GameRegistry.set_switch(176, true)
	AudioDirector.play_bgm(4)

func run_event_017_id_017_p17() -> void:
	await MenuStack.show_message("Jim:\n   You missed a spot.", 0)

func run_event_017_id_017_p18() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Have you found my wet\nmop yet?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("Jim:\n   And there it is!\n\nAnd you found James too!\nMucho appreciato, Tim.\n\nNow just go use the mop to\nclean up those grease spots\nin the cafeteria, and when\nyou're finished I'll teach\nyou something.", 0)
	GameRegistry.set_switch(75, true)
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_017_id_017_p19() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Have you found my wet\nmop yet?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("Jim:\n   And there it is!\nMucho appreciato, Tim.\nNow just go use the mop to\nclean up those grease spots\nin the cafeteria, and when\nyou're finished I'll teach\nyou something.", 0)
	GameRegistry.set_switch(75, true)
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_017_id_017_p20() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Have you found my wet\nmop yet?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Jim:\n   If you really want to be\nan NSK Warrior, then you\nmust find my stolen janitor\nweapons.\n\n   Have you checked in the\nOFFICE?", 0)
	AudioDirector.play_bgm(4)

func run_event_017_id_017_p21() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n   Oh--Hello young Timothy!", 0)
	# INN_RESTORE (opcode 0x5B)
	await MenuStack.show_message("Tim:\n   Hi Jim.\n\n   I couldn't help over-\nhearing what you were\nsaying.\nI think I can help since I\nam an NSK WARRIOR.", 0)
	await MenuStack.show_message("Jim:\n   An NSK Warrior huh?\nHeh Heh.\n   No. You aren't an\nNSK Warrior yet. You still\nhave much to learn, young\npadawan. You're still a\nlevel 1 Janitor.", 0)
	await MenuStack.show_message("Tim:\n   How can I become an\nNSK Warrior like you?", 0)
	await MenuStack.show_message("Jim:\n   You must prove yourself\nworthy of that title, Tim.\n   If you take it as your\nquest to become a True\nJanitor, and earn the title\nof 'NSK WARRIOR\"...\n\n...You must go retrieve my\nstolen janitor weapons and\nuse them to fight our war\nagainst dirt, to finish\ncleaning NSK.\nOnly then can you be a True\nJanitor.\nAnd don't forget, Tim, that\nyou have your Wit to help\nyou out. It's one of your\nMoves.\n  Also too, I've lost touch\nwith James and Craig.\nPlease find them as soon as\npossible.", 0)
	await MenuStack.show_message("   Now, go find my WET MOP\nplease. And while you're at\nit, could you mop up those\ngrease spots in the\ncafeteria?\n\n\n      Thanks-a-rot!", 0)
	GameRegistry.set_switch(1, true)
	AudioDirector.play_bgm(4)

func run_event_018_id_018_p0() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message("Supervisor:\n   I see you found Jim's\nWet mop. Don't you think\nyou should return it to\nhim?", 0)
	GameRegistry.set_switch(294, false)

func run_event_018_id_018_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Supervisor:\n  You must be equipped with\nprotective eyewear to enter\nthe Hallways.\n      'SAFETY FIRST!\"", 0)
	GameRegistry.set_switch(293, false)

func run_event_018_id_018_p2() -> void:
	await MenuStack.show_message("Supervisor:\n  Have you found Jim yet?\nSomeone needs to clean this\nplace up!", 0)

func run_event_018_id_018_p3() -> void:
	await MenuStack.show_message("Supervisor:\n   If to the HALLWAYS you\nseek to go, one thousand\nnightmares you're sure to\nknow.", 0)

func run_event_018_id_018_p4() -> void:
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.flash_screen()
	# MOVE_EVENT_TO (opcode 0x50)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("Supervisor:\n  TIM! Boy am I glad to see\nyou. We are in dire need of\nan NSK WARRIOR.\nThe factory is a mess, and\nour Janitor-in-Chief Jim\nis nowhere to be seen.\n\n\nTim:\n  That's strange.\n\nI mean, it's strange that\nJim isn't here. Not that\nthe factory is a mess.\nThat's not strange at all.\nThat's normal...", 0)
	AudioDirector.play_bgm(4)

func run_event_019_id_019_p0() -> void:
	AudioDirector.play_sfx(26, 10)
	await MenuStack.show_message("Tim:\n   Anyone in here?", 0)
	await MenuStack.show_message("Enter Women's locker-room?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_020_id_020_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_021_id_021_p0() -> void:
	await MenuStack.show_message("Enter Men's locker-room?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_022_id_022_p0() -> void:
	AudioDirector.play_sfx(27, 10)
	# SET_HERO_FACING (opcode 0x49)

func run_event_022_id_022_p1() -> void:
	AudioDirector.play_sfx(17, 8)
	# TELEPORT (opcode 0x01)

func run_event_022_id_022_p2() -> void:
	await MenuStack.show_message("There is a hole in the wall\nhere.\nWill you step into it?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.set_switch(170, true)
	GameRegistry.set_switch(101, false)
	AudioDirector.play_sfx(17, 8)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_023_id_023_p0() -> void:
	AudioDirector.play_bgm(4)
	await MenuStack.show_message("You found 25 loose change.", 0)
	AudioDirector.play_sfx(28, 13)
	GameRegistry.change_currency(25)

func run_event_024_id_024_p0() -> void:
	await MenuStack.show_message("Wash 1 Greasy Rag?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(43, 10)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(46, 10)
	await MenuStack.show_message("Whimsy +10", 0)
	# GIVE_EXP (opcode 0x26)
	GameRegistry.add_item(140, -1)
	GameRegistry.add_item(139, 1)
	# END_BRANCH (opcode 0x39)

func run_event_024_id_024_p1() -> void:
	await MenuStack.show_message("\n      Washing Machine", 0)

func run_event_025_id_025_p0() -> void:
	pass

func run_event_025_id_025_p1() -> void:
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found Greasy Rags.\n\n\n Put them in the washing\n machine to the left and\n restore their usefulness!", 0)
	GameRegistry.add_item(140, 1)
	GameRegistry.add_item(140, 1)
	GameRegistry.add_item(140, 1)
	GameRegistry.set_switch(88, true)

func run_event_026_id_026_p0() -> void:
	pass

func run_event_026_id_026_p1() -> void:
	await MenuStack.show_message("Jim:\n  Doggonit! Where'd she go?", 0)
	await MenuStack.show_choices(["Lead the way, Jim", "Follow us, Jim"])
	GameRegistry.set_switch(101, false)
	# END_BRANCH (opcode 0x39)
	GameRegistry.set_switch(101, true)

func run_event_026_id_026_p2() -> void:
	await MenuStack.show_message("You received a stern look\nfrom Jim. It's best not to\ndistract him.", 0)

func run_event_026_id_026_p3() -> void:
	await MenuStack.show_message("!", 2)

func run_event_026_id_026_p4() -> void:
	pass

func run_event_027_id_027_p0() -> void:
	pass

func run_event_027_id_027_p1() -> void:
	pass

func run_event_027_id_027_p2() -> void:
	await MenuStack.show_message("There's nothing of interest\nin here except for a\ncrumpled up piece of paper.\nIt says:  'SHINBUN\".\nWill you take it and read\nit?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_bgm(27)
	await ScreenFX.fade_screen_tint(7, 48, 48, 48)
	await MenuStack.show_message("\n          SHINBUN\n\n   An Invitation From the\n       Plant Manager:\n\n 'Here at NSK our goal is\nto manufacture the finest\nproducts available to meet\nthe needs of our most dis-\ntinguished customers who\nrightly demand the best in\nquality and precision.  We\nhave consistently met that\nlofty goal and have im-\nproved our product greatly.\n  I am inviting all to at-\ntend a special meeting to-\nmorrow as I have an impor-\ntant announcement to make\nthat will profoundly affect\nus all here at NSK: The\nplace where your dreams\ncome true.\"\n            - Plant Manager", 3)
	await ScreenFX.fade_screen_tint(7, 128, 128, 128)
	AudioDirector.play_bgm(4)
	GameRegistry.set_switch(55, false)
	GameRegistry.add_item(58, 1)
	# END_BRANCH (opcode 0x39)

func run_event_028_id_028_p0() -> void:
	pass

func run_event_028_id_028_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(168, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_029_id_029_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_030_id_032_p0() -> void:
	pass

func run_event_030_id_032_p1() -> void:
	await MenuStack.show_message("NSKer:\n You will need safety glas-\nses to enter the Hallways.\n The Nurse might have some\nyou could use.", 0)

func run_event_030_id_032_p2() -> void:
	await MenuStack.show_message("NSKer:\n  Have you read 'SHINBUN\"?", 0)

func run_event_031_id_033_p0() -> void:
	pass

func run_event_031_id_033_p1() -> void:
	await MenuStack.show_message("NSKer:\n   There's an interesting\narticle in 'SHINBUN\" that\nI read today.", 0)

func run_event_032_id_034_p0() -> void:
	pass

func run_event_032_id_034_p1() -> void:
	await MenuStack.show_message("Molder:\n  Scurvy is in the women's\nlocker-room looking for a\nsafe route to Quality\nControl. I'm just gonna\nwait out here...", 0)

func run_event_032_id_034_p2() -> void:
	pass

func run_event_032_id_034_p3() -> void:
	await MenuStack.show_message("Man:\n  His office is locked?\nThere must be a way in...", 0)

func run_event_032_id_034_p4() -> void:
	await MenuStack.show_message("Man:\n  We need to find the Plant\nManager's Office...", 0)
	AudioDirector.play_bgm(4)

func run_event_032_id_034_p5() -> void:
	await MenuStack.show_message("Man:\n   So you found one.  May I\nread it?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Man:\n Thanks! Now I can find out\nwhat's so interesting about\nthis  article.", 0)
	AudioDirector.play_bgm(12)
	AudioDirector.set_bgm_tempo_index(14)
	await ScreenFX.wait_psx_frames(20)
	await MenuStack.show_message("Man:\n Hmmm...   What is he plan-\nning? I need more details.", 0)
	GameRegistry.set_switch(56, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_032_id_034_p6() -> void:
	await MenuStack.show_message("Man:\n   I could use your help.\nI'm looking for the latest\nissue of 'SHINBUN\". I heard\nthere was a good article in\nit. If you see one lying\naround let me know, OK?", 0)
	GameRegistry.set_switch(5, true)

func run_event_033_id_035_p0() -> void:
	pass

func run_event_033_id_035_p1() -> void:
	await MenuStack.show_message("NSKer:\n   If you're looking for an\nissue of 'SHINBUN\", go ask\nthe man standing alone over\nthere.", 0)
	GameRegistry.set_switch(55, true)

func run_event_034_id_036_p0() -> void:
	pass

func run_event_034_id_036_p1() -> void:
	await MenuStack.show_message("Stan Doffish:\n  What?\n\n  You say you want to read\n'SHINBUN\"?\n\n   I was just reading my\ncopy a few minutes ago.\n\n  When I finished it I\nthrew it away though.\nSorry.", 0)

func run_event_034_id_036_p2() -> void:
	await MenuStack.show_message("Man standing alone:\n  Hi. My name is Stan\nDoffish.", 0)

func run_event_035_id_037_p0() -> void:
	await MenuStack.show_message("zzz", 2)

func run_event_036_id_038_p0() -> void:
	pass

func run_event_036_id_038_p1() -> void:
	await MenuStack.show_message("NSKer:\n  You missed a spot.", 0)

func run_event_036_id_038_p2() -> void:
	await MenuStack.show_message("NSKer:\n  Hey Janitor, can you mop\nup these spots?", 0)

func run_event_037_id_042_p0() -> void:
	await MenuStack.show_message("\n        CAFETERIA", 4)
	GameRegistry.set_switch(110, false)

func run_event_038_id_043_p0() -> void:
	GameRegistry.set_switch(170, false)
	# TELEPORT (opcode 0x01)

func run_event_039_id_044_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_040_id_045_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_040_id_045_p1() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_041_id_046_p0() -> void:
	AudioDirector.play_sfx(35, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_041_id_046_p1() -> void:
	AudioDirector.play_sfx(58, 8)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(65, 10)
	GameRegistry.set_switch(42, true)

func run_event_042_id_047_p0() -> void:
	pass

func run_event_042_id_047_p1() -> void:
	GameRegistry.set_switch(101, true)

func run_event_043_id_048_p0() -> void:
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	AudioDirector.play_sfx(16, 10)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(15)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(10)
	GameRegistry.set_switch(169, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_044_id_049_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(111, true)
	# TELEPORT (opcode 0x01)

func run_event_045_id_050_p0() -> void:
	AudioDirector.play_bgm(16)
	await MenuStack.show_message("Jim:\n  What would you like to\nlearn?", 0)
	await MenuStack.show_choices(["Skills", "More details...", "Nevermind"])
	# EQUIP_SHOP (opcode 0x2E)
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("   SKILL         ABILITY\nDegreaser     2 x Moves Dmg\nFloorSweeper  Counter Atk\nBox Crusher   1/2 MP Cost\nFloor Duster  First Attack\nCustodian     Battle Heal\nNSK Warrior   Random", 0)
	await MenuStack.show_message("Jim:\n Each Skill requires a cor-\nresponding Janitor Weapon,\nand will grant a Special\nAttack once mastered.", 0)
	AudioDirector.play_bgm(4)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_bgm(4)
	GameRegistry.set_switch(176, false)

func run_event_045_id_050_p1() -> void:
	AudioDirector.play_bgm(4)
	await MenuStack.show_message("Colby:\n   Where did she go?\n\nJim:\n  So that's how she did it!\n\nCraig:\n   What?\n\nJim:\n  Marty Crabs used that\nhole in the wall to sneak\nin here when I wasn't\nlooking.\n\nTim:\n   What hole?\n\nJames:\n  There's a hole back there\nin the corner. I've always\nwondered where it led to.\n\n\nTim:\n   Then what are we waiting\naround here for?\nJim:\n Let's put an end to this!", 0)
	# CALL_EVENT (opcode 0x0F)

func run_event_045_id_050_p2() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	AudioDirector.play_sfx(53, 10)
	await MenuStack.show_message("Tim:\n   Uhhuhhuhhhh... It's that\ncreepy little girl.\nCreepy little girl:\n   I'm not a creepy little\ngirl. My name is MARTY\nCRABS.\n\n  And I'll be taking those-", 0)
	await MenuStack.show_message("   I've toiled for too long\nto have you stupid janitors\nruin my plans!\n   Without your weapons you\nwill be powerless to stop\nmy conquest of NSK!!", 0)
	AudioDirector.play_sfx(32, 8)
	await MenuStack.show_message("\n     HA HA HA HA HA!!!", 0)
	AudioDirector.play_sfx(17, 10)
	# BOSS_BATTLE (opcode 0x31)
	await MenuStack.show_message("Marty:\n  On second thought...", 0)
	# CALL_EVENT (opcode 0x0F)

func run_event_045_id_050_p3() -> void:
	# RAND_BRANCH_2 (opcode 0x37)
	await MenuStack.show_message("Jim:\n  Any other janitorial\nweapons you may find sadly\nwon't do the trick.", 0)
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Jim:\n   You know what happens to\nliars don't you, Tim?", 0)
	AudioDirector.play_bgm(4)

func run_event_046_id_051_p0() -> void:
	await MenuStack.show_choices(["Talk to Jim", "Learn Skills", "Leave"])
	GameRegistry.set_switch(333, true)
	GameRegistry.set_switch(264, false)
	AudioDirector.play_sfx(63, 10)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	# MOVE_PARTY_TO (opcode 0x4B)
	# REMOVE_PARTY (opcode 0x46)
	# ADD_PARTY (opcode 0x45)
	# SET_LEADER (opcode 0x48)
	# ADD_PARTY (opcode 0x45)
	# ADD_PARTY (opcode 0x45)
	# ADD_PARTY (opcode 0x45)
	# SET_PARTY (opcode 0x47)
	GameRegistry.add_item(33, -1)
	GameRegistry.add_item(24, -1)
	# SET_SCREEN_TINT (opcode 0x0C)
	# END_BRANCH (opcode 0x39)
	GameRegistry.set_switch(333, true)
	GameRegistry.set_switch(264, false)
	GameRegistry.set_switch(176, true)
	AudioDirector.play_sfx(63, 10)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	# MOVE_PARTY_TO (opcode 0x4B)
	# REMOVE_PARTY (opcode 0x46)
	# ADD_PARTY (opcode 0x45)
	# SET_LEADER (opcode 0x48)
	# ADD_PARTY (opcode 0x45)
	# ADD_PARTY (opcode 0x45)
	# ADD_PARTY (opcode 0x45)
	# SET_PARTY (opcode 0x47)
	GameRegistry.add_item(33, -1)
	GameRegistry.add_item(24, -1)
	# SET_SCREEN_TINT (opcode 0x0C)
	# ELSE_BRANCH (opcode 0x3A)

func run_event_046_id_051_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_046_id_051_p2() -> void:
	await MenuStack.show_choices(["Talk to Jim", "Learn Skills", "Leave"])
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)
	GameRegistry.set_switch(176, true)
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)
	# ELSE_BRANCH (opcode 0x3A)

func run_event_046_id_051_p3() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_046_id_051_p4() -> void:
	AudioDirector.play_bgm(16)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("?", 1)
	await MenuStack.show_message("Jim:\n   Those Turkeys!\n   They took it all!\n   My wet mop.  My broom\nand dust pan.  My dust mop.\nAnd my cart...\n   How can I fight the war\nagainst dirt today if I\ndon't have my weapons?", 0)
	await ScreenFX.flash_screen()
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_047_id_052_p0() -> void:
	GameRegistry.set_switch(176, false)
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_047_id_052_p1() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_047_id_052_p2() -> void:
	await MenuStack.show_message("Jim:\n  My broom will serve you\nwell, James.\n  To unlock its full poten-\ntial, return to learn its\nrelated Skill.", 0)
	AudioDirector.play_sfx(63, 10)
	GameRegistry.set_switch(383, true)
	# TELEPORT (opcode 0x01)

func run_event_047_id_052_p3() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_048_id_053_p0() -> void:
	pass

func run_event_048_id_053_p1() -> void:
	AudioDirector.play_sfx(10, 9)
	# MOVE_EVENT_TO (opcode 0x50)
	await MenuStack.show_message("Jim:\n   Huh?", 0)
	# CALL_EVENT (opcode 0x0F)

func run_event_048_id_053_p2() -> void:
	pass

func run_event_049_id_054_p0() -> void:
	pass

func run_event_049_id_054_p1() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	# SET_EVENT_DIR (opcode 0x4E)
	await MenuStack.show_message("DANG!", 1)
	AudioDirector.play_sfx(43, 10)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(1)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(1)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(1)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(1)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(1)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(1)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(1)
	# SET_HERO_FACING (opcode 0x49)
	AudioDirector.play_sfx(7, 10)
	# HIDE_HERO (opcode 0x40)
	await MenuStack.show_message("You have been sucked into\nthe VORTEX of DESPAIR.", 0)
	# TELEPORT (opcode 0x01)

func run_event_049_id_054_p2() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_049_id_054_p3() -> void:
	pass

func run_event_049_id_054_p4() -> void:
	AudioDirector.play_sfx(26, 7)
	# CALL_EVENT (opcode 0x0F)

func run_event_050_id_055_p0() -> void:
	pass

func run_event_050_id_055_p1() -> void:
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(181, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_051_id_056_p0() -> void:
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_051_id_056_p1() -> void:
	AudioDirector.play_sfx(26, 14)
	# MOVE_EVENT_TO (opcode 0x50)
	# CALL_EVENT (opcode 0x0F)

func run_event_052_id_057_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_052_id_057_p1() -> void:
	await MenuStack.show_message("Marty Crabs:\n Thanks! You've fallen into\nmy clever trap. Now I can\nreclaim NSK, but this time\nthere will be no one to\nstop me! HA HA HA!!\n   You may have escaped my\nnest of Steve Huddle clones\nbut there is NO escape from\nthe:\n    VORTEX OF DESPAIR!!", 0)
	AudioDirector.play_sfx(32, 8)
	# FLASH_BRIEF (opcode 0x09)
	await MenuStack.show_message("\n      HA HA HA HA HA!!", 0)
	# SET_EVENT_DIR (opcode 0x4E)
	# CALL_EVENT (opcode 0x0F)

func run_event_053_id_058_p0() -> void:
	pass

func run_event_053_id_058_p1() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	# RESET_CAMERA (opcode 0x4C)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_053_id_058_p2() -> void:
	pass

func run_event_054_id_059_p0() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(11, 10)

func run_event_054_id_059_p1() -> void:
	AudioDirector.play_sfx(11, 10)
	# SET_EVENT_GFX (opcode 0x54)
	await ScreenFX.flash_screen()
	# SET_HERO_FACING (opcode 0x49)
	# CALL_EVENT (opcode 0x0F)

func run_event_054_id_059_p2() -> void:
	AudioDirector.set_bgm_volume_level(4)
	AudioDirector.play_bgm(1)
	AudioDirector.set_bgm_tempo_index(3)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(11, 10)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(34, true)
	GameRegistry.set_switch(170, false)
	# CALL_EVENT (opcode 0x0F)

func run_event_055_id_060_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_055_id_060_p1() -> void:
	AudioDirector.play_sfx(12, 7)
	# MOVE_EVENT_TO (opcode 0x50)
	await ScreenFX.wait_psx_frames(20)
	# CALL_EVENT (opcode 0x0F)

func run_event_055_id_060_p2() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(17, 10)
	await ScreenFX.wait_psx_frames(5)
	GameRegistry.set_switch(263, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_056_id_061_p0() -> void:
	pass

func run_event_056_id_061_p1() -> void:
	await MenuStack.show_message("Jim:\n   If you really want to be\nan NSK Warrior, then you\nmust find my stolen janitor\nweapons.", 0)
	AudioDirector.play_bgm(4)

func run_event_057_id_062_p0() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	await ScreenFX.fade_screen_tint(7, 88, 88, 88)
	await MenuStack.show_message("   After seeing the Nurse,\nTim and his fellow NSK War-\nriors returned to Jim and\nrelated the news of the\nRing's fate.\n  Now that things were back\nto 'normal\" Jim could\nresume fighting the war on\ndirt with his reclaimed\njanitor weapons...", 3)
	AudioDirector.set_bgm_tempo_index(5)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.set_bgm_tempo_index(7)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.set_bgm_tempo_index(10)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await MenuStack.show_message("...Then, 'Tim of the Nine\nFingers\" said he was tired\nand went home, James stayed\nto help his dad clean some\nbathrooms, and Colby was\nextremely hungry so he went\nback to HY-VEE and feasted\non deli goods. Craig bobbed\nback to his car, drove to\nthe nearest bionics lab and\nhad new legs attatched.\n\n     He is now called:\n      'Cybo-Craig\"...", 3)
	await MenuStack.show_message("...And, thanks to the ef-\nforts of these janitors,\nwhen OSHA came the next day\nthey found that  most of\nthe saftey violations were\ncorrected. So they decided\nnot to shut down the Plant\nafter all...", 3)
	AudioDirector.set_bgm_volume_level(4)
	# HIDE_HERO (opcode 0x40)
	# SET_HERO_FACING (opcode 0x49)
	# REMOVE_PARTY (opcode 0x46)
	# REMOVE_PARTY (opcode 0x46)
	# REMOVE_PARTY (opcode 0x46)
	# TELEPORT (opcode 0x01)

func run_event_057_id_062_p1() -> void:
	pass

func run_event_057_id_062_p2() -> void:
	await MenuStack.show_choices(["Hop in.", "Don't hop."])
	GameRegistry.add_item(33, 1)
	GameRegistry.add_item(24, 1)
	GameRegistry.set_switch(333, false)
	GameRegistry.set_switch(264, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_057_id_062_p3() -> void:
	# REMOVE_PARTY (opcode 0x46)
	AudioDirector.play_sfx(17, 10)
	# ADD_PARTY (opcode 0x45)
	# SET_LEADER (opcode 0x48)
	# REMOVE_PARTY (opcode 0x46)
	AudioDirector.play_sfx(17, 10)
	# REMOVE_PARTY (opcode 0x46)
	AudioDirector.play_sfx(17, 10)
	# REMOVE_PARTY (opcode 0x46)
	AudioDirector.play_sfx(17, 10)
	# SLOW_DOWN (opcode 0x19)

func run_event_057_id_062_p4() -> void:
	await MenuStack.show_message("Cart:\n  I might be able to bust\nthrough the FILTER ROOM\ndoors for ya.", 0)
	await MenuStack.show_choices(["Hop in.", "Don't hop."])
	GameRegistry.add_item(33, 1)
	GameRegistry.add_item(24, 1)
	GameRegistry.set_switch(266, true)
	# CALL_EVENT (opcode 0x0F)
	# END_BRANCH (opcode 0x39)

func run_event_057_id_062_p5() -> void:
	await MenuStack.show_message("Cart:\n  I wish I could come with\nyou guys, but I'm too big\nfor that opening.", 0)

func run_event_057_id_062_p6() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	AudioDirector.play_sfx(65, 8)
	GameRegistry.add_item(33, -1)
	GameRegistry.add_item(24, -1)
	# SET_EVENT_DIR (opcode 0x4E)
	# SET_PARTY (opcode 0x47)
	# ADD_PARTY (opcode 0x45)
	# SET_HERO_GFX (opcode 0x43)
	# SET_LEADER (opcode 0x48)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(65, 9)
	# SET_HERO_GFX (opcode 0x43)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(65, 10)
	# SET_HERO_GFX (opcode 0x43)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(65, 11)
	# SET_HERO_GFX (opcode 0x43)
	await MenuStack.show_message("Tim:\n   We did it!\nWe found all your janitor\nweapons!\n\n\nJames:\n   Your Wet Mop!\n\n Colby:\n    Broom!\n\nCraig:\n   Dust Mop!\n\nTim:\n   Dust Pan!\n\nCart:\n   And ME!!", 0)
	await MenuStack.show_message("Jim:\n   Yes, you have done well,\nyoung Timothy. You have ALL\ndone well.\n   I can now return to my\njanitorial duties. The war\nagaist dirt is not yet\ncomplete.\n\nNow, I will have to ask you\nto relinquish my weapons.\n\nI trust they have served\nyou well?\n\nTim:\n Yes, of course, but aren't\nyou forgetting something?\nJim:\n   Ummmm...\n\nTim:\n   You know, about 'proving\nworthy\" of a certain title?\nJim:\n   Oh, you mean an NSK\nWARRIOR?\nTim:\n   Yeah, isn't that what\nthis has all been about?\nJim:\n   Well, you have returned\nall of my weapons, so, I\nsuppose that would make\nyou-", 0)
	AudioDirector.play_bgm(9)
	# FORGET_MAGIC (opcode 0x2C)
	await MenuStack.show_message("\n    an NSK WARRIOR!!!\n\n\n   Congatulations, Tim!\n\nJames:\n   What about us?\n\nCraig:\n   Yeah! Aren't we NSK\nWARRIORS too?\nJim:\n   I reckon so. I hereby-", 0)
	AudioDirector.play_bgm(1)
	AudioDirector.set_bgm_tempo_index(3)
	# SET_EVENT_DIR (opcode 0x4E)
	# SET_HERO_FACING (opcode 0x49)
	GameRegistry.set_switch(326, true)
	# SPEED_UP (opcode 0x18)
	# CALL_EVENT (opcode 0x0F)

func run_event_057_id_062_p7() -> void:
	pass

func run_event_058_id_063_p0() -> void:
	pass

func run_event_058_id_063_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_058_id_063_p2() -> void:
	await MenuStack.show_message("Jim:\n  Where's Tim?\n\nJames:\n  You haven't seen him?\n\nJim:\n  No. Have you defeated\nMarty Crabs yet?\nJames:\n Yes, but when Tim took the\nKeen-Fine Ball-Bearing of\nUltimate Precision, he\nstopped it from spinning\nand disappeared.\nJim:\n  Maybe he's already gone\nto the HEAT-TREAT to de-\nstroy it.", 0)
	AudioDirector.play_sfx(33, 8)
	await ScreenFX.fade_to_black()
	await MenuStack.show_message("HURRY!", 2)

func run_event_058_id_063_p3() -> void:
	await MenuStack.show_message("Jim:\n  You'll need to get back\ninto the FILTER ROOM\nsomehow in order to find\nthe portal that leads to\nthe NETHER NSK. Perhaps my\nCart would be of some as-\nsistance to you.", 0)

func run_event_058_id_063_p4() -> void:
	await PartyCaterpillar.step_sequence(0, 3)
	# SET_HERO_FACING (opcode 0x49)
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_DIR (opcode 0x4E)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Jim:\n   Well boys, I think I've\nhad enough excitement for\none day.\n   I'll let you carry on\nwithout me.", 0)
	GameRegistry.set_switch(287, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_058_id_063_p5() -> void:
	pass

func run_event_059_id_064_p0() -> void:
	pass

func run_event_059_id_064_p1() -> void:
	GameRegistry.set_switch(32, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_060_id_065_p0() -> void:
	pass

func run_event_060_id_065_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(72, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_061_id_066_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	# RAND_BRANCH_3 (opcode 0x38)
	# RAND_BRANCH_3 (opcode 0x38)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Skittles!", 0)
	GameRegistry.add_item(35, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Trash", 0)
	GameRegistry.add_item(134, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(30, 13)
	await MenuStack.show_message("Funyuns!\n\n\nThey look stale, but no big\ndeal.", 0)
	GameRegistry.add_item(6, 1)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_sfx(76, 7)
	await MenuStack.show_message("something that resembles a\ndecroded pair of red gloves", 0)
	GameRegistry.add_item(45, 1)
	# ELSE_BRANCH (opcode 0x3A)
	AudioDirector.play_sfx(28, 13)
	await MenuStack.show_message("5 loose change", 0)
	GameRegistry.change_currency(5)

func run_event_062_id_069_p0() -> void:
	AudioDirector.play_bgm(25)
	# SHOP (opcode 0x2D)
	# RAND_BRANCH_2 (opcode 0x37)
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_063_id_070_p0() -> void:
	AudioDirector.play_bgm(25)
	# SHOP (opcode 0x2D)
	# RAND_BRANCH_2 (opcode 0x37)
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_064_id_071_p0() -> void:
	await MenuStack.show_message("Save steps?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# OPEN_SAVE_MENU (opcode 0x3F)
	# END_BRANCH (opcode 0x39)

func run_event_065_id_072_p0() -> void:
	await MenuStack.show_message("Enter Men's locker-room?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_066_id_073_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_067_id_074_p0() -> void:
	AudioDirector.play_sfx(54, 10)
	# SET_EVENT_GFX (opcode 0x54)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(2, 1)
	AudioDirector.play_sfx(55, 10)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, false)

func run_event_067_id_074_p1() -> void:
	await MenuStack.show_message("Enter the NETHER NSK?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(0, 1)
	# HIDE_HERO (opcode 0x40)
	AudioDirector.play_sfx(55, 8)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, true)
	GameRegistry.set_switch(165, true)
	AudioDirector.play_sfx(12, 7)
	# TELEPORT (opcode 0x01)
	# END_BRANCH (opcode 0x39)

func run_event_067_id_074_p2() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	# MOVE_PARTY_TO (opcode 0x4B)
	await ScreenFX.flash_screen()
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Tim:\n That door must be the gate\nto the NETHER NSK. But,\nwhere exactly are we?\n\n\nJim:\n  I think we're below the\nFILTER ROOM.", 0)
	await ScreenFX.flash_screen()

func run_event_068_id_075_p0() -> void:
	pass

func run_event_068_id_075_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(71, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_069_id_076_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	GameRegistry.set_switch(126, false)
	GameRegistry.set_switch(170, false)
	# TELEPORT (opcode 0x01)

func run_event_070_id_023_p0() -> void:
	pass

func run_event_070_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_071_id_023_p0() -> void:
	pass

func run_event_071_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_072_id_023_p0() -> void:
	pass

func run_event_072_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_073_id_023_p0() -> void:
	pass

func run_event_073_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_074_id_023_p0() -> void:
	pass

func run_event_074_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_075_id_023_p0() -> void:
	pass

func run_event_075_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_076_id_023_p0() -> void:
	pass

func run_event_076_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_077_id_023_p0() -> void:
	pass

func run_event_077_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_078_id_023_p0() -> void:
	pass

func run_event_078_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_079_id_023_p0() -> void:
	pass

func run_event_079_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_080_id_023_p0() -> void:
	pass

func run_event_080_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_081_id_023_p0() -> void:
	pass

func run_event_081_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(74, true)

func run_event_082_id_006_p0() -> void:
	pass

func run_event_082_id_006_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_083_id_006_p0() -> void:
	pass

func run_event_083_id_006_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_084_id_023_p0() -> void:
	pass

func run_event_084_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(70, true)

func run_event_085_id_023_p0() -> void:
	pass

func run_event_085_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_086_id_023_p0() -> void:
	pass

func run_event_086_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_087_id_046_p0() -> void:
	pass

func run_event_087_id_046_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_088_id_026_p0() -> void:
	pass

func run_event_088_id_026_p1() -> void:
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found:\n     a Skeleton Key", 0)
	GameRegistry.add_item(142, 1)

func run_event_089_id_006_p0() -> void:
	pass

func run_event_089_id_006_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_090_id_026_p0() -> void:
	pass

func run_event_090_id_026_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_091_id_046_p0() -> void:
	pass

func run_event_091_id_046_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_092_id_046_p0() -> void:
	pass

func run_event_092_id_046_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_093_id_046_p0() -> void:
	pass

func run_event_093_id_046_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_094_id_023_p0() -> void:
	pass

func run_event_094_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)

func run_event_095_id_039_p0() -> void:
	pass

func run_event_095_id_039_p1() -> void:
	await MenuStack.show_message("Imaginary monkey:\n   Let me give you a hint:\nTo check the contents of\ntrash cans in the cafe-\nteria, approach them from\nthe side.", 0)
	AudioDirector.play_sfx(77, 10)

func run_event_096_id_029_p0() -> void:
	pass

func run_event_096_id_029_p1() -> void:
	AudioDirector.play_sfx(51, 6)

func run_event_097_id_012_p0() -> void:
	pass

func run_event_097_id_012_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(73, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_098_id_012_p0() -> void:
	pass

func run_event_098_id_012_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(73, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_099_id_023_p0() -> void:
	pass

func run_event_099_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(72, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_100_id_023_p0() -> void:
	pass

func run_event_100_id_023_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(72, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_101_id_075_p0() -> void:
	pass

func run_event_101_id_075_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(71, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_102_id_068_p0() -> void:
	AudioDirector.play_bgm(25)
	# SHOP (opcode 0x2D)
	# RAND_BRANCH_2 (opcode 0x37)
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_103_id_068_p0() -> void:
	AudioDirector.play_bgm(25)
	# SHOP (opcode 0x2D)
	# RAND_BRANCH_2 (opcode 0x37)
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	# CALL_EVENT (opcode 0x0F)

func run_event_104_id_013_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_104_id_013_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_104_id_013_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_104_id_013_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_104_id_013_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_105_id_013_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_105_id_013_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_105_id_013_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_105_id_013_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_105_id_013_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_106_id_013_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_106_id_013_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_106_id_013_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_106_id_013_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_106_id_013_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_107_id_013_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_107_id_013_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_107_id_013_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_107_id_013_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_107_id_013_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_108_id_013_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_108_id_013_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_108_id_013_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_108_id_013_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_108_id_013_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_109_id_013_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_109_id_013_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_109_id_013_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_109_id_013_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_109_id_013_p4() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_110_id_010_p0() -> void:
	pass

func run_event_110_id_010_p1() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("NSKer:\n  Would you like to rest\na while on this locker room\nbench?\n   Cost: 10 Change", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.change_currency(-10)
	AudioDirector.play_bgm(21)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await ScreenFX.wait_psx_frames(40)
	# SET_HERO_FACING (opcode 0x49)
	AudioDirector.play_sfx(77, 10)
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
	await ScreenFX.flash_screen()
	# END_BRANCH (opcode 0x39)
	await ScreenFX.flash_screen()

func run_event_110_id_010_p2() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("NSKer:\n  Would you like to rest\na while on this locker room\nbench?\n   Cost: 10 Change", 0)
	await MenuStack.show_choices(["Yes", "No"])
	GameRegistry.change_currency(-10)
	AudioDirector.play_bgm(21)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await ScreenFX.wait_psx_frames(40)
	# SET_HERO_FACING (opcode 0x49)
	AudioDirector.play_sfx(77, 10)
	# CURE_STATUS (opcode 0x2A)
	# CHANGE_HP (opcode 0x24)
	# CHANGE_MP (opcode 0x25)
	# SET_HERO_GFX (opcode 0x43)
	await ScreenFX.fade_screen_tint(7, 128, 128, 128)
	await ScreenFX.flash_screen()
	AudioDirector.play_bgm(4)
	# END_BRANCH (opcode 0x39)
	await ScreenFX.flash_screen()

func run_event_110_id_010_p3() -> void:
	await ScreenFX.flash_screen()
	await MenuStack.show_message("NSKer:\n  Would you like to rest\na while on this locker room\nbench?\n   Cost: 10 Change", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("NSKer:\n  Sorry, come back when you\nhave more Change.", 0)
	await ScreenFX.flash_screen()
	# END_BRANCH (opcode 0x39)
	await ScreenFX.flash_screen()

func run_event_111_id_010_p0() -> void:
	pass

func run_event_111_id_010_p1() -> void:
	AudioDirector.play_bgm(15)
	GameRegistry.set_switch(80, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_112_id_028_p0() -> void:
	pass

func run_event_112_id_028_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(168, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_113_id_028_p0() -> void:
	pass

func run_event_113_id_028_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(168, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_114_id_028_p0() -> void:
	pass

func run_event_114_id_028_p1() -> void:
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	await ScreenFX.wait_psx_frames(1)
	AudioDirector.play_sfx(65, 4)
	GameRegistry.set_switch(168, true)
	# CALL_EVENT (opcode 0x0F)
