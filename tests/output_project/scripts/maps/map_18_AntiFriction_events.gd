extends Node2D
## Generated PS1 RPG Maker map script for Map 18: AntiFriction

@export var map_id: int = 18
@export var map_name: String = "AntiFriction"
@export var bgm_id: int = 5
@export var tileset_atlas: String = "tileset_rec_001.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("HALT!", 2)
	# CALL_EVENT (opcode 0x0F)

func run_event_001_id_001_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_001_id_001_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("HALT!", 2)
	# CALL_EVENT (opcode 0x0F)

func run_event_002_id_002_p0() -> void:
	await ScreenFX.wait_psx_frames(90)
	AudioDirector.set_bgm_tempo_index(8)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.set_bgm_tempo_index(6)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.set_bgm_tempo_index(4)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.set_bgm_tempo_index(2)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.set_bgm_tempo_index(0)
	await MenuStack.show_message("Grimbaldi:\n  Well done,\n      NSK WARRIORS.", 0)
	AudioDirector.set_bgm_volume_level(4)
	await ScreenFX.wait_psx_frames(20)
	AudioDirector.play_bgm(0)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("\n...and the following day...", 4)
	# TELEPORT (opcode 0x01)

func run_event_002_id_002_p1() -> void:
	# SET_SCREEN_TINT (opcode 0x0C)
	await ScreenFX.wait_psx_frames(10)
	# HIDE_HERO (opcode 0x40)
	await PartyCaterpillar.step_sequence(0, 3)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_HERO_GFX (opcode 0x43)
	# SET_HERO_GFX (opcode 0x43)
	# SET_HERO_GFX (opcode 0x43)
	# SET_HERO_GFX (opcode 0x43)
	# SET_PARTY (opcode 0x47)
	# SHOW_HERO (opcode 0x41)
	GameRegistry.set_switch(29, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_003_id_003_p0() -> void:
	# SET_HERO_GFX (opcode 0x43)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_LEADER (opcode 0x48)
	# MOVE_PARTY_TO (opcode 0x4B)
	await ScreenFX.wait_psx_frames(2)
	# SET_HERO_GFX (opcode 0x43)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_LEADER (opcode 0x48)
	# MOVE_PARTY_TO (opcode 0x4B)
	await ScreenFX.wait_psx_frames(2)
	# SET_HERO_GFX (opcode 0x43)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_LEADER (opcode 0x48)
	# MOVE_PARTY_TO (opcode 0x4B)
	await ScreenFX.wait_psx_frames(2)
	# SET_HERO_GFX (opcode 0x43)
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(476, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_004_id_004_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_004_id_004_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("HALT!", 2)
	# CALL_EVENT (opcode 0x0F)

func run_event_005_id_005_p0() -> void:
	await MenuStack.show_message("Horse:\n      HAIL the King of\n      Antifriction!!!", 0)

func run_event_005_id_005_p1() -> void:
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.flash_screen()
	await MenuStack.show_message("HALT!", 2)
	await MenuStack.show_message("Horse:\n   Whence hast thou cometh?\n\nColby:\n   Did that horse just ask\nus a question?\nTim:\n   If you're asking where\nwe came from, you know, I'm\nnot really sure. One minute\nwe were at NSK, the next we\nwere trapped in some\nvortex, now we're here.\n\n\nHorse:\n   What thou hast sayeth\nmaketh but little sense to\nmy simple mind, but thou\nseemeth of true motive. If\nthou wisheth, thou may\nstayeth.\n\n\nTim:\n   Thank you.\nBy the way, what is this\nplace?\n\n\nHorse:\n   Why, it beeth the Realm\nof Antifriction!\nTim:\n The Realm of Antifriction?", 0)
	await MenuStack.show_message("Horse:\n   Yes.", 0)
	await MenuStack.show_message("\n   Realm of Antifriction", 4)
	await MenuStack.show_message("Horse:\n   Now, goeth and reporteth\nto the MASTER!\n  He will answereth thouest\nquestions.\n\nTim:\n   Who is the Master?\n\nHorse:\n   Why, 'tis he who hath\ncreated this realm. He is\nthe King of Antifriction.\n\n\n\n      HAIL the King of\n      Antifriction!!!", 0)
	GameRegistry.set_switch(265, true)

func run_event_006_id_006_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_007_id_007_p0() -> void:
	await MenuStack.show_message("Horse:\n      HAIL the King of\n      Antifriction!!!", 0)
	# INN_RESTORE (opcode 0x5B)

func run_event_008_id_008_p0() -> void:
	pass

func run_event_009_id_009_p0() -> void:
	pass

func run_event_010_id_010_p0() -> void:
	AudioDirector.play_bgm(16)
	AudioDirector.set_bgm_tempo_index(12)
	# MOVE_EVENT_TO (opcode 0x50)
	# SET_EVENT_GFX (opcode 0x54)
	# SCREEN_EFFECT (opcode 0x32)
	AudioDirector.play_bgm(5)
	await ScreenFX.wait_psx_frames(2)
	await PartyCaterpillar.step_sequence(0, 8)
	GameRegistry.set_switch_range(28, 29, false)
	# TELEPORT (opcode 0x01)

func run_event_010_id_010_p1() -> void:
	await MenuStack.show_message("Jim:\n  My knee is feeling mucho\nbetter. Thanks for asking!", 0)

func run_event_010_id_010_p2() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("\n         ????????", 4)
	await ScreenFX.flash_screen()
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Tim:\n   OK, NOW where are we?!\n\nColby:\n        NARNIA!!", 0)
	await MenuStack.show_message("\n          Narnia", 4)
	await ScreenFX.wait_psx_frames(10)
	# CALL_EVENT (opcode 0x0F)

func run_event_010_id_010_p3() -> void:
	pass

func run_event_011_id_011_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)
