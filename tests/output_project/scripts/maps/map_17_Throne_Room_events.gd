extends Node2D
## Generated PS1 RPG Maker map script for Map 17: Throne Room

@export var map_id: int = 17
@export var map_name: String = "Throne Room"
@export var bgm_id: int = 5
@export var tileset_atlas: String = "tileset_rec_163.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	await PartyCaterpillar.step_sequence(0, 3)
	# CALL_EVENT (opcode 0x0F)

func run_event_000_id_000_p0() -> void:
	pass

func run_event_001_id_001_p0() -> void:
	pass

func run_event_002_id_002_p0() -> void:
	pass

func run_event_003_id_003_p0() -> void:
	pass

func run_event_004_id_004_p0() -> void:
	pass

func run_event_005_id_005_p0() -> void:
	pass

func run_event_006_id_006_p0() -> void:
	GameRegistry.set_switch(29, true)
	# TELEPORT (opcode 0x01)

func run_event_007_id_007_p0() -> void:
	pass

func run_event_008_id_008_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_008_id_008_p1() -> void:
	await ScreenFX.wait_psx_frames(10)
	# CALL_EVENT (opcode 0x0F)

func run_event_008_id_008_p2() -> void:
	await ScreenFX.wait_psx_frames(10)
	# FLASH_BRIEF (opcode 0x09)
	AudioDirector.play_sfx(52, 5)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(25, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(76, 10)
	AudioDirector.play_sfx(43, 10)
	# HIDE_HERO (opcode 0x40)
	# TELEPORT (opcode 0x01)

func run_event_009_id_009_p1() -> void:
	await ScreenFX.wait_psx_frames(10)
	# SET_HERO_FACING (opcode 0x49)
	# CALL_EVENT (opcode 0x0F)

func run_event_009_id_009_p2() -> void:
	# FLASH_BRIEF (opcode 0x09)
	AudioDirector.play_sfx(52, 5)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(7)
	AudioDirector.play_sfx(25, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_010_id_010_p0() -> void:
	await MenuStack.show_message("Grimbaldi:\n   Hurry! You must decend\ninto the stinking bowels of\nNSK and destroy the 'Keen-\nFine Ball-Bearing of Ulti-\nmate Precision\"!", 0)

func run_event_010_id_010_p1() -> void:
	await MenuStack.show_message("King:\n   Welcome!\nWelcome, my friends! I bid\nyou welcome!\n\nI've been waiting for you.\nTim:\n   You knew we were coming?\n\nKing:\n Indeed! Whom did you think\nit was that saved you from\nthe Vortex of Dispair?\n   I have brought you here\nfor a purpose, Tim.\nTim:\n   I don't understand.\n\nKing:\n   Don't worry! I will\nexplain:\n My name is Milo Grimbaldi.\nMany years ago I lived in\nItaly, where I had a small\nworkshop.\n   There I spent nearly\nfifty years working on a\ndevice that would be\nultimately precise.\n   Then, one day I did it!\nI created THIS-", 0)
	# INN_RESTORE (opcode 0x5B)
	AudioDirector.play_sfx(57, 10)
	# FLASH_BRIEF (opcode 0x09)
	# INN_RESTORE (opcode 0x5B)
	await MenuStack.show_message("\n    The BALL-BEARING OF\n    ULTIMATE PRECISION!!\n  But, you see, Tim, the\nuniverse could not contain\nsuch precision.\n So, when the Ring began to\nspin, a new universe came\ninto existance -\n\nThe Realm of Anti-friction!\n\nThe sole purpose of this\nuniverse is to contain the\nBall-Bearing of Ultimate\nPrecision and it's bearer.\n\n\nTim:\n   So that explains why it\nwas assumed that you never\ncompleted the device.\n   From our point of view\nit would have appeared that\nyou just vanished along\nwith your ring.\n\nGrimbaldi:\n   Correct!\n\nTim:\n  But, what's the deal with\nthe talking horses?\nGrimbaldi:\nAn interesting side effect.", 0)
	await ScreenFX.wait_psx_frames(10)
	# CALL_EVENT (opcode 0x0F)

func run_event_010_id_010_p2() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(76, 7)
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(165, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_010_id_010_p3() -> void:
	await MenuStack.show_message("COME IN!", 2)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("DO COME IN!", 2)
	await ScreenFX.flash_screen()
	# MOVE_PARTY_TO (opcode 0x4B)
	GameRegistry.set_switch(28, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_011_id_011_p0() -> void:
	pass

func run_event_011_id_011_p1() -> void:
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_012_id_012_p0() -> void:
	pass

func run_event_012_id_012_p1() -> void:
	await MenuStack.show_message("Grimbaldi:\n   This is my only link to\nthe world I left behind.\nThrough these 'windows\" I\nhave witnessed unspeakable\natrocities. But I can only\nwatch. I am unable to\nintervene.\n  That's where you come in,\nTim, do you know what is\nhappening at NSK as we\nspeak?\nAn attempt was made to im-\nprove upon my original\nspecifications for the\nBall-Bearing of Ultimate\nPrecision. But this so-\ncalled 'Keen-Fine Ball-\nBearing\" is far from being\nultimately precise.\n   And it has fallen into\nthe hands of someone who\nwants to use its power for\nevil means.\nJim:\n   MARTY CRABS!\n\nGrimbaldi:\nThat Ring must be destroyed\nbefore it is too late.\nTim:\n   How do I destroy it?\n\nGrimbaldi:\n It must be cast into the\nfires whence it was forged.", 0)
	await MenuStack.show_message("Tim:\n        HEAT-TREAT!\n\nGrimbaldi:\n   Yes, but this is no easy\ntask. To retrieve the Ring,\nyou will have to confront\nMarty Crabs, and I'm afraid\nshe's taken refuge in the\nAnti-realm of Antifriction.\n\n\nTim:\n   Where?\n\nGrimbaldi:\n   The realm created by the\nspinning of that Ring.\nTim:\n   Ahh, the Nether NSK.\nAnd how do I get there?\nGrimbaldi:\n   Remember the red door?\n\nTim:\n  Right! Now, how do we get\nback?\nGrimbaldi:\nJust step into one of these\nportals to return to NSK.", 0)

func run_event_012_id_012_p2() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_012_id_012_p3() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_012_id_012_p4() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_012_id_012_p5() -> void:
	# MOVE_SELF (opcode 0x4F)
	await ScreenFX.restore_screen()
