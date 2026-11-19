extends Node2D
## Generated PS1 RPG Maker map script for Map 20: ASM Trenches

@export var map_id: int = 20
@export var map_name: String = "ASM Trenches"
@export var bgm_id: int = 7
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	GameRegistry.set_switch(88, false)
	GameRegistry.set_switch(274, false)
	GameRegistry.set_switch(331, false)

func run_event_000_id_000_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	# TELEPORT (opcode 0x01)

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	# TELEPORT (opcode 0x01)

func run_event_002_id_002_p0() -> void:
	GameRegistry.set_switch(110, true)
	# TELEPORT (opcode 0x01)

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(73, 9)
	GameRegistry.set_switch(452, true)
	# TELEPORT (opcode 0x01)

func run_event_003_id_003_p1() -> void:
	AudioDirector.play_sfx(73, 9)
	# CHANGE_HP (opcode 0x24)
	await MenuStack.show_message("You have been bitten by the\n'RED STINGING PLANT OF\nFRUSTRATION\".", 0)
	# HIDE_HERO (opcode 0x40)
	# MOVE_PARTY_TO (opcode 0x4B)
	AudioDirector.play_sfx(73, 10)
	# SHOW_HERO (opcode 0x41)

func run_event_004_id_004_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	GameRegistry.set_switch(88, false)
	# TELEPORT (opcode 0x01)

func run_event_005_id_006_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	# TELEPORT (opcode 0x01)

func run_event_006_id_007_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	# TELEPORT (opcode 0x01)

func run_event_007_id_008_p0() -> void:
	pass

func run_event_007_id_008_p1() -> void:
	pass

func run_event_007_id_008_p2() -> void:
	pass

func run_event_007_id_008_p3() -> void:
	await MenuStack.show_message("Scurvy:\n   Found a way out yet?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Scurvy:\n   Great!", 0)
	GameRegistry.set_switch(125, true)
	# ADD_PARTY (opcode 0x45)
	# END_BRANCH (opcode 0x39)

func run_event_007_id_008_p4() -> void:
	await MenuStack.show_message("Scurvy:\n   Found a way out yet?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Scurvy:\n  Is it safe?", 0)
	# END_BRANCH (opcode 0x39)

func run_event_007_id_008_p5() -> void:
	await MenuStack.show_message("Woman:\n  Molder, is that you?\n\nTim:\n   Uh, no.  My name is Tim.\n\nWoman:\n   Oh, I'm sorry. I thought\nyou were my partner. I've\nlost contact with him.\n\n\nTim:\n   I'm sorry to hear that.\nWho are you?", 0)
	AudioDirector.play_bgm(12)
	AudioDirector.set_bgm_tempo_index(14)
	await MenuStack.show_message("Woman:\n  I'm Special Agent Scurvy.\nI was assigned here along\nwith my partner to investi-\ngate some strange phenomena\noccurring here at NSK.\nTim:\n   What kind of phenomema?", 0)
	await MenuStack.show_message("Scurvy:\n  Well, my partner claims\nhe's seen holes in space-\ntime or something, but I'm\nskeptical.\nThere does appear to be\nsome sort of contaminant\nthat's causing mutations in\norganic lifeforms, but also\naffecting some inorganic\nthings.\nI've been down here in the\nASM Trenches looking for a\npossible source of the con-\ntamination, but I haven't\nhad much luck.\n  I need to get back to the\nsurface to confer with my\npartner, but I can't seem\nto find a way out of these\ncursed trenches.\n If you find a safe way out\nof here come back and let\nme know, OK?", 0)
	await MenuStack.show_message("Scurvy:\n  Thanks.  By the way, why\nare YOU down here?\nTim:\n   Oh, I'm on a quest to\nfind stolen janitorial\nequipment.\n\n\nScurvy:\n  Are you looking for a\nbroom?", 0)
	GameRegistry.set_switch(141, true)
	await MenuStack.show_choices(["Yes", "No"])
	await MenuStack.show_message("Scurvy:\n  I saw a broom down here\nsomewhere, but when I went\nto pick it up a big hairy\nspider frightened me away.\n\n  I'm sorry, but I can't\nremember where I saw it.\n\nTim:\n  Well, at least I know I'm\non the right trail.\nScurvy:\n  Be careful. I'm afraid\nsome strange creatures are\nlurking around down here.\nI must have been down here\ntoo long. I thought I saw a\nlittle girl wandering\naround through the tunnels.\n\nTim:\n   Oooh...  Creepy.", 0)
	AudioDirector.play_bgm(7)
	# END_BRANCH (opcode 0x39)
	AudioDirector.play_bgm(7)

func run_event_008_id_009_p0() -> void:
	await MenuStack.show_message("You found:", 0)
	AudioDirector.play_sfx(30, 13)
	# RAND_BRANCH_3 (opcode 0x38)
	await MenuStack.show_message("Scrap Metal", 0)
	GameRegistry.add_item(138, 1)
	# END_BRANCH (opcode 0x39)
	await MenuStack.show_message("Nutrients", 0)
	GameRegistry.add_item(8, 1)
	# ELSE_BRANCH (opcode 0x3A)
	await MenuStack.show_message("Old Shoes!", 0)
	GameRegistry.add_item(22, 1)

func run_event_009_id_010_p0() -> void:
	GameRegistry.set_switch(343, true)

func run_event_010_id_011_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	# TELEPORT (opcode 0x01)

func run_event_011_id_012_p0() -> void:
	AudioDirector.play_sfx(26, 6)
	# TELEPORT (opcode 0x01)

func run_event_012_id_013_p0() -> void:
	AudioDirector.play_sfx(10, 10)
	# MOVE_EVENT_TO (opcode 0x50)

func run_event_013_id_001_p0() -> void:
	pass

func run_event_013_id_001_p1() -> void:
	AudioDirector.play_sfx(16, 10)

func run_event_014_id_001_p0() -> void:
	pass

func run_event_014_id_001_p1() -> void:
	AudioDirector.play_sfx(16, 10)

func run_event_015_id_001_p0() -> void:
	pass

func run_event_015_id_001_p1() -> void:
	AudioDirector.play_sfx(16, 10)

func run_event_016_id_072_p0() -> void:
	pass

func run_event_016_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_017_id_072_p0() -> void:
	pass

func run_event_017_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_018_id_072_p0() -> void:
	pass

func run_event_018_id_072_p1() -> void:
	await MenuStack.show_message("You found:  Cherry Soda!", 0)
	AudioDirector.play_sfx(30, 13)
	GameRegistry.add_item(49, 1)

func run_event_019_id_042_p0() -> void:
	pass

func run_event_019_id_042_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found 'Crib Key #1\"!", 0)
	GameRegistry.add_item(65, 1)

func run_event_020_id_072_p0() -> void:
	pass

func run_event_020_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_021_id_072_p0() -> void:
	pass

func run_event_021_id_072_p1() -> void:
	# CALL_EVENT (opcode 0x0F)
	pass
