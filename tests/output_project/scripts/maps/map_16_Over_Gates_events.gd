extends Node2D
## Generated PS1 RPG Maker map script for Map 16: Over Gates

@export var map_id: int = 16
@export var map_name: String = "Over Gates"
@export var bgm_id: int = 5
@export var tileset_atlas: String = "tileset_rec_241.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	pass

func run_event_000_id_000_p0() -> void:
	# MOVE_PARTY_TO (opcode 0x4B)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_PARTY (opcode 0x47)
	# SET_LEADER (opcode 0x48)
	# SET_HERO_GFX (opcode 0x43)
	await ScreenFX.wait_psx_frames(2)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_HERO_GFX (opcode 0x43)
	await ScreenFX.wait_psx_frames(2)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_HERO_GFX (opcode 0x43)
	await ScreenFX.wait_psx_frames(2)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_HERO_GFX (opcode 0x43)
	await ScreenFX.wait_psx_frames(2)
	# MOVE_PARTY_TO (opcode 0x4B)
	# CALL_EVENT (opcode 0x0F)

func run_event_001_id_001_p0() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_002_id_002_p0() -> void:
	AudioDirector.play_sfx(63, 7)
	GameRegistry.set_switch(164, true)
	GameRegistry.set_switch_range(28, 29, false)
	await ScreenFX.fade_screen_tint(7, 0, 0, 0)
	# TELEPORT (opcode 0x01)

func run_event_003_id_003_p0() -> void:
	pass

func run_event_004_id_004_p0() -> void:
	pass

func run_event_005_id_005_p0() -> void:
	pass

func run_event_005_id_005_p1() -> void:
	# SCREEN_EFFECT (opcode 0x32)
	GameRegistry.set_switch(28, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_006_id_006_p0() -> void:
	pass

func run_event_006_id_006_p1() -> void:
	pass
