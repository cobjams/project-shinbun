extends Node2D
## Generated PS1 RPG Maker map script for Map 15: Ship.& Rec.2

@export var map_id: int = 15
@export var map_name: String = "Ship.& Rec.2"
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
	GameRegistry.set_switch(163, true)
	# TELEPORT (opcode 0x01)

func run_event_001_id_001_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_001_id_001_p1() -> void:
	await ScreenFX.wait_psx_frames(5)
	# CALL_EVENT (opcode 0x0F)

func run_event_001_id_001_p2() -> void:
	AudioDirector.play_sfx(33, 4)
	# MOVE_EVENT_TO (opcode 0x50)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(33, 4)
	# MOVE_EVENT_TO (opcode 0x50)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(33, 4)
	# MOVE_EVENT_TO (opcode 0x50)
	await ScreenFX.wait_psx_frames(5)
	AudioDirector.play_sfx(33, 4)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(157, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_001_id_001_p3() -> void:
	pass

func run_event_002_id_002_p0() -> void:
	# INN_RESTORE (opcode 0x5B)
	# MOVE_SELF (opcode 0x4F)
	await ScreenFX.flash_screen()

func run_event_002_id_002_p1() -> void:
	AudioDirector.play_sfx(36, 10)
	# MOVE_SELF (opcode 0x4F)
	AudioDirector.play_sfx(69, 10)
	# CALL_EVENT (opcode 0x0F)

func run_event_002_id_002_p2() -> void:
	pass

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(74, 13)
	await ScreenFX.wait_psx_frames(3)
	AudioDirector.play_sfx(49, 9)
	AudioDirector.play_sfx(61, 10)
	GameRegistry.set_switch(158, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_003_id_003_p1() -> void:
	pass

func run_event_004_id_008_p0() -> void:
	AudioDirector.play_sfx(63, 10)
	# TELEPORT (opcode 0x01)

func run_event_005_id_010_p0() -> void:
	await MenuStack.show_message("\n   SHIPPING & RECEIVING", 4)
	GameRegistry.set_switch(162, false)

func run_event_006_id_011_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_006_id_011_p1() -> void:
	AudioDirector.play_sfx(29, 10)
	await MenuStack.show_message("\n     ACCESS GRANTED!", 0)
	AudioDirector.play_sfx(30, 10)
	AudioDirector.play_sfx(30, 12)
	AudioDirector.play_sfx(30, 11)
	AudioDirector.play_sfx(30, 9)
	GameRegistry.set_switch(195, true)
	GameRegistry.add_item(47, -1)
	AudioDirector.play_sfx(34, 10)
	# SET_EVENT_GFX (opcode 0x54)

func run_event_006_id_011_p2() -> void:
	AudioDirector.play_sfx(40, 9)
	await MenuStack.show_message("\n     ACCESS DENIED.\n\n\n       ...sorry.", 0)
	AudioDirector.play_sfx(67, 7)

func run_event_007_id_013_p0() -> void:
	# TELEPORT (opcode 0x01)
	pass

func run_event_007_id_013_p1() -> void:
	pass

func run_event_008_id_014_p0() -> void:
	pass

func run_event_008_id_014_p1() -> void:
	pass

func run_event_009_id_001_p0() -> void:
	pass

func run_event_009_id_001_p1() -> void:
	AudioDirector.play_sfx(66, 10)
	await ScreenFX.flash_screen()
	GameRegistry.set_switch(156, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_010_id_006_p0() -> void:
	GameRegistry.set_switch(163, true)
	# TELEPORT (opcode 0x01)

func run_event_011_id_006_p0() -> void:
	GameRegistry.set_switch(163, true)
	# TELEPORT (opcode 0x01)
