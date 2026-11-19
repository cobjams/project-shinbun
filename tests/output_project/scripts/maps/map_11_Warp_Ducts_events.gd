extends Node2D
## Generated PS1 RPG Maker map script for Map 11: Warp Ducts

@export var map_id: int = 11
@export var map_name: String = "Warp Ducts"
@export var bgm_id: int = 35
@export var tileset_atlas: String = "tileset_rec_000.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	# SET_BGM_REVERB (opcode 0x15)
	pass

func run_event_000_id_000_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_001_id_001_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_002_id_002_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_004_id_004_p0() -> void:
	await MenuStack.show_message("Play Duane's 'sick\" piano?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.set_bgm_volume_level(3)
	AudioDirector.play_sfx(44, 7)
	AudioDirector.play_sfx(44, 14)
	AudioDirector.play_sfx(44, 14)
	AudioDirector.play_sfx(44, 14)
	AudioDirector.play_sfx(44, 14)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 11)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 12)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 11)
	AudioDirector.play_sfx(44, 13)
	AudioDirector.play_sfx(44, 13)
	AudioDirector.play_sfx(44, 13)
	AudioDirector.play_sfx(44, 13)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 12)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 11)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 8)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 10)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 12)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 14)
	AudioDirector.play_sfx(44, 14)
	AudioDirector.play_sfx(44, 14)
	AudioDirector.play_sfx(44, 14)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 13)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 12)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 9)
	AudioDirector.play_sfx(44, 11)
	AudioDirector.play_sfx(44, 11)
	AudioDirector.play_sfx(44, 11)
	AudioDirector.play_sfx(44, 11)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 12)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 13)
	AudioDirector.play_sfx(44, 13)
	AudioDirector.play_sfx(44, 13)
	AudioDirector.play_sfx(44, 13)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 14)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 9)
	AudioDirector.play_sfx(44, 12)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 10)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(44, 7)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.set_bgm_volume_level(9)
	# END_BRANCH (opcode 0x39)

func run_event_004_id_004_p1() -> void:
	await MenuStack.show_message("Play Duane's 'sick\" piano?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.set_bgm_volume_level(3)
	AudioDirector.play_sfx(44, 7)
	AudioDirector.play_sfx(44, 14)
	AudioDirector.play_sfx(44, 14)
	AudioDirector.play_sfx(44, 14)
	AudioDirector.play_sfx(44, 14)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 11)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 12)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 11)
	AudioDirector.play_sfx(44, 13)
	AudioDirector.play_sfx(44, 13)
	AudioDirector.play_sfx(44, 13)
	AudioDirector.play_sfx(44, 13)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 12)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 11)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 8)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 10)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 12)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 14)
	AudioDirector.play_sfx(44, 14)
	AudioDirector.play_sfx(44, 14)
	AudioDirector.play_sfx(44, 14)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 13)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 12)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 9)
	AudioDirector.play_sfx(44, 11)
	AudioDirector.play_sfx(44, 11)
	AudioDirector.play_sfx(44, 11)
	AudioDirector.play_sfx(44, 11)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 12)
	await ScreenFX.wait_psx_frames(6)
	AudioDirector.play_sfx(44, 13)
	AudioDirector.play_sfx(44, 13)
	AudioDirector.play_sfx(44, 13)
	AudioDirector.play_sfx(44, 13)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 14)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 9)
	AudioDirector.play_sfx(44, 12)
	await ScreenFX.wait_psx_frames(8)
	AudioDirector.play_sfx(44, 10)
	await ScreenFX.wait_psx_frames(10)
	AudioDirector.play_sfx(44, 7)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	AudioDirector.play_sfx(44, 10)
	await ScreenFX.wait_psx_frames(15)
	AudioDirector.play_sfx(49, 10)
	await MenuStack.show_message("A piano key has fallen to\nthe floor.  Will you take\nit?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(46, 10)
	GameRegistry.add_item(84, 1)
	await MenuStack.show_message("You took the:  Piano Key!", 0)
	GameRegistry.set_switch(378, true)
	AudioDirector.set_bgm_volume_level(9)
	# END_BRANCH (opcode 0x39)
	# END_BRANCH (opcode 0x39)

func run_event_005_id_005_p0() -> void:
	AudioDirector.play_sfx(26, 7)

func run_event_006_id_006_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_007_id_007_p0() -> void:
	pass

func run_event_007_id_007_p1() -> void:
	await MenuStack.show_message("Tim:\n   Who are you?\n\nGirl:\n   I'm with the CIA. We're\nlooking for something\ncalled: The 'DEVICE\".\n\n\nTim:\n   Oh, I read something\nabout that somewhere. I\nthink they're building it\nhere.\n\nGirl:\n   Have you seen it?\n\nTim:\n   No. We've been too busy\nsearching for janitorial\nsupplies.\n   Hey, why don't you join\nus in our quest?\nGirl:\n   No thanks- I mean, I'm\nsure being a janitor is\ncool and all, but c'mon, I\nwork for the CIA.", 0)
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	# MOVE_EVENT_TO (opcode 0x50)
	GameRegistry.set_switch(245, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_008_id_008_p0() -> void:
	AudioDirector.play_sfx(26, 7)

func run_event_009_id_009_p0() -> void:
	AudioDirector.play_sfx(71, 10)
	AudioDirector.play_sfx(36, 8)
	# TELEPORT (opcode 0x01)

func run_event_009_id_009_p1() -> void:
	GameRegistry.set_switch(202, true)
	# CALL_EVENT (opcode 0x0F)

func run_event_010_id_010_p0() -> void:
	AudioDirector.play_sfx(26, 7)
	# TELEPORT (opcode 0x01)

func run_event_011_id_011_p0() -> void:
	AudioDirector.play_sfx(36, 7)
	# TELEPORT (opcode 0x01)

func run_event_012_id_012_p0() -> void:
	pass

func run_event_012_id_012_p1() -> void:
	pass

func run_event_012_id_012_p2() -> void:
	AudioDirector.play_sfx(43, 7)
	await PartyCaterpillar.step_sequence(1, 1)
	await MenuStack.show_message("A 'stiff rushing breeze\" is\nhindering passage.\n\nIf only you had a heavier\npair of boots...", 0)

func run_event_013_id_013_p0() -> void:
	pass

func run_event_013_id_013_p1() -> void:
	pass

func run_event_013_id_013_p2() -> void:
	AudioDirector.play_sfx(43, 7)
	await PartyCaterpillar.step_sequence(0, 1)
	await MenuStack.show_message("A 'stiff rushing breeze\" is\nhindering passage.\n\nIf only you had a heavier\npair of boots...", 0)

func run_event_014_id_014_p0() -> void:
	await MenuStack.show_message("You found Duane's journal.\nWill you read it?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_bgm(34)
	await MenuStack.show_message("   The trash was especially\nintense today.\n   I was 'scooping the\nloop\" in GRIND, towing the\nlast load back to the\ndumpster with my trusty\nhook when I slipped in a\npuddle of grease.\n   My hook and the trash it\nwas dragging were flung\nhigh overhead. Many employ-\nees laughed at me.\n   Hanging my huge head in\nshame, I slowly retreated.\nIn the embarassment I neg-\nlected to pick up my hook.\nOnly much later did I\nreturn to search for it.\nHowever, my beloved hook\nwas nowhere to be found.\nIt must have shattered to\npieces. All that was left\nof that once magnificent\ntool is a memory.\n   Now I feel an emptiness\nin my soul. A void that can\nnever be filled.\n   One thing is for sure:\nIf that hook still exists\nanywhere in any form, he\nwho wields it will smite\nhis foes with unparalleled\nmenace...", 4)
	AudioDirector.play_bgm(14)
	# SET_BGM_REVERB (opcode 0x15)
	# END_BRANCH (opcode 0x39)

func run_event_015_id_015_p0() -> void:
	await MenuStack.show_message("\n'How to Make a Killing off\n  Medieval Weapon Sales\"", 4)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("\n      'Weapon-Forging\n       for Dummies\"", 4)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("\n'Competive Glove Marketing\n  for the 21st Century\"", 4)

func run_event_016_id_017_p0() -> void:
	pass

func run_event_016_id_017_p1() -> void:
	await MenuStack.show_message("You have cracked open an\nEagle's Egg.\n\nWill you ingest its\ncontents?", 0)
	await MenuStack.show_choices(["Yes", "No"])
	AudioDirector.play_sfx(75, 10)
	await MenuStack.show_message("CONGRATULATIONS!!!\n  You gained EAGLE POWERS!!", 0)
	# LEARN_MAGIC (opcode 0x2B)
	GameRegistry.set_switch(400, true)
	# END_BRANCH (opcode 0x39)

func run_event_016_id_017_p2() -> void:
	AudioDirector.play_sfx(15, 8)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(399, true)

func run_event_017_id_018_p0() -> void:
	AudioDirector.play_sfx(26, 7)

func run_event_018_id_019_p0() -> void:
	AudioDirector.play_sfx(10, 16)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(0, 5)
	AudioDirector.play_sfx(17, 7)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(401, false)
	AudioDirector.play_bgm(35)
	# SET_BGM_REVERB (opcode 0x15)

func run_event_018_id_019_p1() -> void:
	AudioDirector.play_sfx(10, 16)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(2, 5)
	AudioDirector.play_sfx(17, 7)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(401, true)
	AudioDirector.play_bgm(14)
	# SET_BGM_REVERB (opcode 0x15)
	await MenuStack.show_message("\n       DUANE'S LAIR", 4)

func run_event_019_id_020_p0() -> void:
	AudioDirector.play_sfx(58, 10)
	AudioDirector.play_sfx(11, 10)
	await PartyCaterpillar.step_sequence(2, 1)
	# TELEPORT (opcode 0x01)

func run_event_020_id_012_p0() -> void:
	pass

func run_event_020_id_012_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found a:\n     LAVA SOAP RING!!!", 0)
	GameRegistry.add_item(30, 1)

func run_event_021_id_012_p0() -> void:
	pass

func run_event_021_id_012_p1() -> void:
	AudioDirector.play_sfx(62, 10)
	# SET_EVENT_GFX (opcode 0x54)
	AudioDirector.play_sfx(76, 10)
	await MenuStack.show_message("You found a:\n     FROST-B HOOK!!!", 0)
	GameRegistry.add_item(4, 1)
