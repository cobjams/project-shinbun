extends Node2D
## Generated PS1 RPG Maker map script for Map 21: Nether NSK 5

@export var map_id: int = 21
@export var map_name: String = "Nether NSK 5"
@export var bgm_id: int = 24
@export var tileset_atlas: String = "tileset_rec_154.png"

func _ready() -> void:
	GameRegistry.current_map_id = map_id

func run_intro() -> void:
	# Intro Page 0
	# SET_SCREEN_TINT (opcode 0x0C)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_000_id_000_p0() -> void:
	# SET_EVENT_GFX (opcode 0x54)
	await MenuStack.show_message("Marty Crabs:\n   Well, well, well...\nI can't seem to get rid of\nyou pesky little janitors.\n  Aren't there some toilets\nto clean or floors to mop?\nTim:\n   We've come to take some-\nthing back that you stole.\nMarty:\n   Oh, you have, have you?\n\nTim:\n   Don't you think you've\ntaken this a bit too far,\nCrabs.\n\n\nColby:\n   What are you trying to\nprove?\nMarty:\n   Isn't it obvious? I'M in\ncharge of NSK now. With the\npower that I wield, all NSK\nemployees will answer to\nME!!", 0)
	AudioDirector.play_sfx(32, 6)
	AudioDirector.play_sfx(32, 5)
	AudioDirector.play_sfx(32, 4)
	await MenuStack.show_message("\nHA HA HA HA HA HA HA HA HA!\n\nJames:\n   Marty, part of working\nat NSK is learning to\naccept the role that we\nplay, no matter how small.\n\nTim:\n   It's no use trying to\nreason with her, James, the\nRing has consumed her now.\n\n\nMarty:\n  I have become more power-\nful than you can imagine!\nPrepare to experience pain\nunlike any horrific mala-\ndiction that you could pos-\nsibly ever fathom.\n   I'm going to tear your\nface off and set it aside\nwhile I simultaneously pre-\nheat the oven to 375 deg-\nrees. I will then grind up\nyour bones into a fine\nflour which I'll mix with\nan oil composed principally\nof your stomach contents.\nI will then bake this in\nthe oven for 24 to 26 min-\nutes after which I will use\nyour face as a tortilla and\nenjoy a 'Janitor Taco\".", 0)
	await ScreenFX.wait_psx_frames(10)
	await MenuStack.show_message("Then I will floss my teeth\nwith your entrails.\n\nTim:\n   No... I'll...   eat...\nyou...      ...for...er-", 0)
	AudioDirector.play_sfx(32, 6)
	AudioDirector.play_sfx(32, 5)
	AudioDirector.play_sfx(32, 4)
	# FLASH_BRIEF (opcode 0x09)
	GameRegistry.set_switch(284, true)
	# SET_EVENT_GFX (opcode 0x54)
	await MenuStack.show_message("Colby:\n   Where did she go?\n\nTim:\n   I have no idea-\n\nJames:\n   Look! Up there!", 0)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(5)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(5)
	# SET_HERO_FACING (opcode 0x49)
	await ScreenFX.wait_psx_frames(8)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Tim:\n   She's turned into some\nfreakish thing!", 0)
	AudioDirector.play_sfx(32, 6)
	AudioDirector.play_sfx(32, 5)
	AudioDirector.play_sfx(32, 4)
	# BATTLE (opcode 0x30)
	AudioDirector.play_bgm(9)
	# SCREEN_EFFECT (opcode 0x32)
	await MenuStack.show_message("You defeated Marty Crabs\nand took the\n KEEN-FINE BALL-BEARING OF\nULTIMATE PRECISION!!!", 0)
	GameRegistry.add_item(54, 1)
	# SET_HERO_FACING (opcode 0x49)
	# SCREEN_EFFECT (opcode 0x32)
	# CURE_STATUS (opcode 0x2A)
	# CHANGE_HP (opcode 0x24)
	# CHANGE_MP (opcode 0x25)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_HERO_FACING (opcode 0x49)
	await MenuStack.show_message("Tim:\n   Yeah!", 0)
	await ScreenFX.wait_psx_frames(20)
	await MenuStack.show_message("Craig:\n   Now what?\n\nTim:\n  We're supposed to destroy\nit somehow.\nJames:\n   We've got to get back to\n'normal\" NSK.", 0)
	await MenuStack.show_message("Colby:\n   Hey, check out the ring.\nIt's still spinning.\nTim:\n I wonder what would happen\nif I stopped it?", 0)
	await ScreenFX.wait_psx_frames(5)
	await MenuStack.show_message("James:\n  No, Tim WAIT-", 0)
	AudioDirector.play_sfx(66, 10)
	# SET_HERO_GFX (opcode 0x43)
	AudioDirector.play_bgm(24)
	AudioDirector.set_bgm_tempo_index(7)
	# CALL_EVENT (opcode 0x0F)

func run_event_000_id_000_p1() -> void:
	# INN_RESTORE (opcode 0x5B)
	# CALL_EVENT (opcode 0x0F)
	pass

func run_event_001_id_001_p0() -> void:
	await ScreenFX.flash_screen()
	# CALL_EVENT (opcode 0x0F)

func run_event_001_id_001_p1() -> void:
	await ScreenFX.flash_screen()
	# FLASH_BRIEF (opcode 0x09)
	await ScreenFX.wait_psx_frames(5)
	# SCREEN_EFFECT (opcode 0x32)
	# SET_EVENT_GFX (opcode 0x54)
	# CALL_EVENT (opcode 0x0F)

func run_event_001_id_001_p2() -> void:
	AudioDirector.play_sfx(54, 10)
	# SET_EVENT_GFX (opcode 0x54)
	# SHOW_HERO (opcode 0x41)
	await PartyCaterpillar.step_sequence(2, 1)
	AudioDirector.play_sfx(55, 10)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, false)

func run_event_001_id_001_p3() -> void:
	AudioDirector.play_sfx(54, 10)
	# SET_EVENT_GFX (opcode 0x54)
	await PartyCaterpillar.step_sequence(0, 1)
	# RESET_CAMERA (opcode 0x4C)
	# HIDE_HERO (opcode 0x40)
	AudioDirector.play_sfx(55, 10)
	# SET_EVENT_GFX (opcode 0x54)
	GameRegistry.set_switch(126, true)
	GameRegistry.set_switch(335, true)
	# TELEPORT (opcode 0x01)

func run_event_002_id_002_p0() -> void:
	pass

func run_event_003_id_003_p0() -> void:
	AudioDirector.play_sfx(6, 10)
	# RESET_CAMERA (opcode 0x4C)
	# TELEPORT (opcode 0x01)

func run_event_003_id_003_p1() -> void:
	await MenuStack.show_message("Colby:\n  Crap! Where'd he go?\n\nJames:\n  He must have gone back to\nnormal space...\nC'mon! Follow me!", 0)
	# REMOVE_PARTY (opcode 0x46)
	# MOVE_PARTY_TO (opcode 0x4B)
	# MOVE_PARTY_TO (opcode 0x4B)
	# SET_LEADER (opcode 0x48)
	# SET_HERO_FACING (opcode 0x49)

func run_event_003_id_003_p2() -> void:
	pass
