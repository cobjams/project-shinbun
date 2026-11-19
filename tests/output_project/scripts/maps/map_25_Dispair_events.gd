extends Node2D
## Generated PS1 RPG Maker map script for Map 25: Dispair

@export var map_id: int = 25
@export var map_name: String = "Dispair"
@export var bgm_id: int = 15
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p0() -> void:
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("Colby:\n   This sucks.\n\nJim:\n   Hmmm... It's not as bad\nas I thought it would be.", 0)
	# SET_HERO_FACING (opcode 0x49)
	# INN_RESTORE (opcode 0x5B)
	await MenuStack.show_message("Tim:\n   Well, at least we're\nstill alive.\nCraig:\n   Can we get out of here\nsomehow?\nTim:\n I think that Marty Crabs\nwas right. I don't think\nthere is any escape from\nthe...\n                 ...ummm...\n...What did she call it?\n\n\nJames:\n   VORTEX of DESPAIR.\n\nCraig:\n   Yeah.", 0)
	await ScreenFX.wait_psx_frames(20)
	await MenuStack.show_message("Colby:\n   Now what do we do?", 0)
	await ScreenFX.wait_psx_frames(20)
	# SET_EVENT_DIR (opcode 0x4E)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Jim:\n '20 Questions\"!\n\nTim, James, Colby, Craig:\n  NOOOOOOOOOOOOOOOOOOOOO!!!\n\nJim:\n   OK... I spy with my\nlittle eye something-\nBlack.", 0)
	AudioDirector.play_sfx(33, 8)
	await ScreenFX.fade_to_black()
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Tim:\n   Did you guys hear that?", 0)
	await ScreenFX.wait_psx_frames(10)
	# SET_HERO_GFX (opcode 0x43)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_EVENT_DIR (opcode 0x4E)
	# SET_LEADER (opcode 0x48)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_GFX (opcode 0x43)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_LEADER (opcode 0x48)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_GFX (opcode 0x43)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_LEADER (opcode 0x48)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_GFX (opcode 0x43)
	# SCREEN_EFFECT (opcode 0x32)
	await ScreenFX.wait_psx_frames(7)
	# SET_EVENT_DIR (opcode 0x4E)
	await ScreenFX.wait_psx_frames(7)
	# SET_EVENT_GFX (opcode 0x54)
	# SCREEN_EFFECT (opcode 0x32)
	AudioDirector.play_bgm(5)
	AudioDirector.play_sfx(76, 10)
	# TELEPORT (opcode 0x01)

func run_event_000_id_000_p1() -> void:
	AudioDirector.set_bgm_tempo_index(1)
	# SET_BGM_REVERB (opcode 0x15)
	await ScreenFX.wait_psx_frames(20)
	await PartyCaterpillar.step_sequence(3, 1)
	await PartyCaterpillar.step_sequence(2, 1)
	await PartyCaterpillar.step_sequence(1, 1)
	# SHOW_HERO (opcode 0x41)
	AudioDirector.play_sfx(45, 10)
	AudioDirector.play_sfx(6, 10)
	GameRegistry.set_switch(291, true)
	# CALL_EVENT (opcode 0x0F)
