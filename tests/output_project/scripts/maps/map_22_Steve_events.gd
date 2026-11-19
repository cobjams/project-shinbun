extends Node2D
## Generated PS1 RPG Maker map script for Map 22: Steve

@export var map_id: int = 22
@export var map_name: String = "Steve"
@export var bgm_id: int = 15
@export var tileset_atlas: String = "tileset_rec_012.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	pass

func run_event_000_id_000_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_001_id_001_p0() -> void:
	# MOVE_SELF (opcode 0x4F)
	pass

func run_event_001_id_001_p1() -> void:
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_EVENT_TO (opcode 0x50)
	await MenuStack.show_message("Steve Huddle:\n Please, help...   ...Some-\nthing's happening to me...", 0)
	AudioDirector.play_sfx(74, 0)
	GameRegistry.set_switch(330, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_002_id_002_p0() -> void:
	AudioDirector.play_sfx(65, 0)
	await ScreenFX.wait_psx_frames(10)
	# CALL_EVENT (opcode 0x0F)

func run_event_002_id_002_p1() -> void:
	pass

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(65, 0)
	await MenuStack.show_message("James:\n  Oh, gross!!\n\nColby:\n  Can we help him somehow?\n\nCraig:\n  Try the Antidote.", 0)
	# CALL_EVENT (opcode 0x0F)

func run_event_003_id_003_p1() -> void:
	pass

func run_event_004_id_004_p0() -> void:
	pass

func run_event_004_id_004_p1() -> void:
	await MenuStack.show_message("HELP ME", 2)
	await MenuStack.show_message("James:\n  Try the Antidote.", 0)

func run_event_004_id_004_p2() -> void:
	await MenuStack.show_message("HELP ME", 2)
	await MenuStack.show_message("Tim:\nWe need some Antidote.", 0)

func run_event_004_id_004_p3() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_005_id_005_p0() -> void:
	AudioDirector.play_sfx(65, 9)
	await ScreenFX.wait_psx_frames(20)
	await MenuStack.show_message("Craig:\n  Is it working?\n\nTim:\n  I don't know.\n\nColby:\n  Maybe we should give him\nmore.\nTim:\n  OK-", 0)
	AudioDirector.play_sfx(6, 8)
	AudioDirector.play_sfx(10, 4)
	AudioDirector.play_sfx(18, 7)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(19, 3)
	# INN_RESTORE (opcode 0x5B)
	# BATTLE (opcode 0x30)
	GameRegistry.set_switch(332, true)

func run_event_006_id_001_p0() -> void:
	pass

func run_event_006_id_001_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You got the Nether Key!", 0)
	GameRegistry.add_item(50, 1)
