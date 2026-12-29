extends Node2D
## PS1 RPG Maker PartyCaterpillar autoload.
## Manages 24x24 tile movement, configurable step timings, and an unrestricted
## breadcrumb follower queue supporting arbitrary party sizes with native Sprite2D nodes.

signal step_started(tile_pos: Vector2i, facing: int)
signal step_completed(tile_pos: Vector2i, facing: int)
signal _step_anim_finished()

const PS1_DIRS: Array[Vector2i] = [
	Vector2i(0, -1),  # 0: Up
	Vector2i(1, 0),   # 1: Right
	Vector2i(0, 1),   # 2: Down
	Vector2i(-1, 0),  # 3: Left
]
# RPG3.EXE 0x80094314: 4-step ping-pong walk animation cycle across 3 sprite columns (1-based: 2,1,2,3,2,1...).
const WALK_FRAME_CYCLE: Array[int] = [1, 0, 1, 2]

@export_group("Grid & Movement Timing")
@export var tile_size: int = 24
@export var hero_step_duration_sec: float = 0.200
@export var fast_step_duration_sec: float = 0.125
@export var move_party_step_duration_sec: float = 0.200
@export var hero_repeat_interval_ms: int = 125

@export_group("Status Visuals")
@export var poison_flash_color: Color = Color(1.5, 0.22, 0.22, 1.0)
@export var poison_flash_duration_sec: float = 0.14

var leader_tile: Vector2i = Vector2i.ZERO
var leader_facing: int = 2
var walk_phase: int = 0
var walk_frame: int = 1
var is_stepping: bool = false
var hero_visible: bool = true
var hero_ghost: bool = false
var hero_gfx_override: Dictionary = {}

var breadcrumb_tiles: Array[Vector2i] = []
var breadcrumb_facings: Array[int] = []

var leader_node: Node2D = null
var followers_container: Node2D = null
var follower_nodes: Array[Sprite2D] = []

var _step_active: bool = false
var _step_elapsed: float = 0.0
var _step_duration: float = 0.2
var _step_carry_sec: float = 0.0
var _step_actor: Node2D = null
var _step_from: Vector2 = Vector2.ZERO
var _step_to: Vector2 = Vector2.ZERO
var _step_followers: Array[Dictionary] = []
var _poison_flash_tints: Dictionary = {}
var _poison_flash_tweens: Dictionary = {}
var poison_flash_count: int = 0
var _debug_noclip_visual: bool = false


func _ready() -> void:
	if not GameRegistry.party_changed.is_connected(_on_party_changed):
		GameRegistry.party_changed.connect(_on_party_changed)


func _exit_tree() -> void:
	_clear_poison_flashes()


func _process(delta: float) -> void:
	if not _step_active:
		return
	_step_elapsed += delta
	var t := clampf(_step_elapsed / maxf(0.001, _step_duration), 0.0, 1.0)
	if _step_actor != null and is_instance_valid(_step_actor):
		_step_actor.position = _step_from.lerp(_step_to, t).round()
	for fd in _step_followers:
		var fn := fd.get("node") as Node2D
		if fn != null and is_instance_valid(fn):
			fn.position = (fd["from"] as Vector2).lerp(fd["to"] as Vector2, t).round()
	if _step_elapsed >= _step_duration:
		_step_carry_sec = minf(_step_elapsed - _step_duration, _step_duration * 0.5)
		_step_active = false
		if _step_actor != null and is_instance_valid(_step_actor):
			_step_actor.position = _step_to
		for fd in _step_followers:
			var fn2 := fd.get("node") as Node2D
			if fn2 != null and is_instance_valid(fn2):
				fn2.position = fd["to"] as Vector2
		_step_followers.clear()
		_step_actor = null
		_step_anim_finished.emit()


func _on_party_changed(_party: Array[Dictionary]) -> void:
	sync_party_sprites()


func _clear_poison_flashes() -> void:
	for k in _poison_flash_tweens.keys():
		var tw: Variant = _poison_flash_tweens[k]
		if tw is Tween and (tw as Tween).is_valid():
			(tw as Tween).kill()
	_poison_flash_tweens.clear()
	_poison_flash_tints.clear()


func _get_member_sprite(member_idx: int) -> Sprite2D:
	if member_idx == 0:
		if leader_node != null and is_instance_valid(leader_node):
			return leader_node.get_node_or_null("LeaderSprite") as Sprite2D
		return null
	var fidx := member_idx - 1
	if fidx >= 0 and fidx < follower_nodes.size():
		var fspr := follower_nodes[fidx]
		if fspr != null and is_instance_valid(fspr):
			return fspr
	return null


func _apply_member_modulate(member_idx: int, spr: Sprite2D) -> void:
	if spr == null or not is_instance_valid(spr):
		return
	var base := Color(1.0, 1.0, 1.0, 1.0)
	if _debug_noclip_visual:
		base = Color(0.80, 0.95, 1.0, 0.50)
	elif hero_ghost:
		base = Color(1.0, 1.0, 1.0, 0.55)
	var tint: Color = _poison_flash_tints.get(member_idx, Color.WHITE)
	spr.modulate = Color(base.r * tint.r, base.g * tint.g, base.b * tint.b, base.a * tint.a)


func set_debug_noclip_visual(active: bool) -> void:
	if _debug_noclip_visual == active:
		return
	_debug_noclip_visual = active
	sync_party_sprites()


func is_debug_noclip_visual() -> bool:
	return _debug_noclip_visual


func flash_poisoned_members() -> void:
	for i in range(GameRegistry.party.size()):
		var member: Dictionary = GameRegistry.party[i]
		if int(member.get("hp", 0)) <= 0 or (int(member.get("status_flags", 0)) & GameRegistry.STATUS_POISON) == 0:
			continue
		poison_flash_count += 1
		var spr := _get_member_sprite(i)
		if spr == null:
			continue
		var old_tw: Variant = _poison_flash_tweens.get(i, null)
		if old_tw is Tween and (old_tw as Tween).is_valid():
			(old_tw as Tween).kill()
		_poison_flash_tweens.erase(i)
		_poison_flash_tints[i] = poison_flash_color
		_apply_member_modulate(i, spr)
		if DisplayServer.get_name() != "headless" and is_inside_tree() and poison_flash_duration_sec > 0.01:
			var idx := i
			var tw := create_tween()
			_poison_flash_tweens[idx] = tw
			tw.tween_interval(0.03)
			tw.tween_method(func(col: Color) -> void:
				_poison_flash_tints[idx] = col
				_apply_member_modulate(idx, _get_member_sprite(idx)), poison_flash_color, Color.WHITE, poison_flash_duration_sec)
			tw.finished.connect(func() -> void:
				_poison_flash_tints.erase(idx)
				_poison_flash_tweens.erase(idx)
				_apply_member_modulate(idx, _get_member_sprite(idx)), CONNECT_ONE_SHOT)
		else:
			_poison_flash_tints.erase(i)
			_apply_member_modulate(i, spr)


func bind_actors(leader: Node2D, followers_parent: Node2D) -> void:
	_clear_poison_flashes()
	leader_node = leader
	followers_container = followers_parent
	for fn in follower_nodes:
		if is_instance_valid(fn):
			fn.queue_free()
	follower_nodes.clear()
	sync_party_sprites()


func reset_trail(start_tile: Vector2i, facing: int = 2, follower_count: int = -1) -> void:
	_clear_poison_flashes()
	is_stepping = false
	_step_active = false
	_step_carry_sec = 0.0
	_step_followers.clear()
	_step_actor = null
	leader_tile = start_tile
	leader_facing = facing & 3
	walk_phase = 0
	walk_frame = WALK_FRAME_CYCLE[0]
	breadcrumb_tiles.clear()
	breadcrumb_facings.clear()
	var count := follower_count if follower_count >= 0 else maxi(16, GameRegistry.party.size() + 4)
	var total := maxi(1, count + 1)
	for _i in range(total):
		breadcrumb_tiles.append(start_tile)
		breadcrumb_facings.append(leader_facing)
	if leader_node != null:
		leader_node.position = Vector2(leader_tile * tile_size)
	sync_party_sprites()


func sync_external_leader_tile(
	tile_pos: Vector2i,
	facing: int = -1,
	emit_step: bool = false,
	sync_leader_node_pos: bool = false
) -> bool:
	if facing >= 0 and facing <= 3:
		leader_facing = facing & 3
		if not breadcrumb_facings.is_empty():
			breadcrumb_facings[0] = leader_facing
	var tile_changed := (tile_pos != leader_tile)
	if tile_changed:
		leader_tile = tile_pos
		if breadcrumb_tiles.is_empty():
			var total := maxi(1, maxi(16, GameRegistry.party.size() + 4) + 1)
			for _i in range(total):
				breadcrumb_tiles.append(tile_pos)
				breadcrumb_facings.append(leader_facing)
		else:
			var max_len := breadcrumb_tiles.size()
			breadcrumb_tiles.push_front(tile_pos)
			while breadcrumb_tiles.size() > max_len:
				breadcrumb_tiles.pop_back()
			if breadcrumb_facings.is_empty():
				breadcrumb_facings.append(leader_facing)
			else:
				var f_len := breadcrumb_facings.size()
				breadcrumb_facings.push_front(leader_facing)
				while breadcrumb_facings.size() > f_len:
					breadcrumb_facings.pop_back()
	if sync_leader_node_pos and leader_node != null and is_instance_valid(leader_node):
		leader_node.position = Vector2(leader_tile * tile_size)
	if tile_changed and emit_step:
		step_completed.emit(leader_tile, leader_facing)
	return tile_changed


func get_leader_screen_pos() -> Vector2:
	if leader_node == null or not is_instance_valid(leader_node) or not leader_node.is_inside_tree():
		return Vector2(-1.0, -1.0)
	return leader_node.get_global_transform_with_canvas() * Vector2(12.0, -8.0)


func get_follower_tile(follower_index: int) -> Vector2i:
	if follower_index < 0:
		return leader_tile
	if follower_index < breadcrumb_tiles.size():
		return breadcrumb_tiles[follower_index]
	return breadcrumb_tiles[breadcrumb_tiles.size() - 1] if not breadcrumb_tiles.is_empty() else leader_tile


func get_follower_facing(follower_index: int) -> int:
	if follower_index >= 0 and follower_index < breadcrumb_facings.size():
		return breadcrumb_facings[follower_index]
	return leader_facing


func get_occupied_party_tiles() -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	if not hero_visible or hero_ghost or GameRegistry.party.is_empty():
		return tiles
	tiles.append(leader_tile)
	for i in range(1, GameRegistry.party.size()):
		var ft := get_follower_tile(i)
		if not tiles.has(ft):
			tiles.append(ft)
	return tiles


func is_tile_occupied_by_party(tile_pos: Vector2i) -> bool:
	return tile_pos in get_occupied_party_tiles()


func set_party_display_mode(mode: int) -> void:
	match mode:
		1:
			hero_visible = false
			hero_ghost = false
		2:
			hero_visible = true
			hero_ghost = true
		_:
			hero_visible = true
			hero_ghost = false
	sync_party_sprites()


func set_hero_visible(visible_flag: bool) -> void:
	set_party_display_mode(0 if visible_flag else 1)


func toggle_hero_visible() -> void:
	set_party_display_mode(1 if hero_visible else 0)


func flash_party(duration_tenths: int = 10) -> void:
	var total_sec := maxf(0.1, float(duration_tenths) * 0.1)
	var steps := maxi(2, int(round(total_sec / 0.1)))
	var prev_vis := hero_visible
	var prev_ghost := hero_ghost
	for i in range(steps):
		var show_tick := (i % 2) == 0
		hero_visible = show_tick
		sync_party_sprites()
		if is_inside_tree():
			await get_tree().create_timer(0.1).timeout
	hero_visible = prev_vis
	hero_ghost = prev_ghost
	sync_party_sprites()


func reset_walk_idle() -> void:
	_step_carry_sec = 0.0
	if is_stepping:
		return
	walk_phase = 0
	walk_frame = WALK_FRAME_CYCLE[0]
	sync_party_sprites()


func gather_party() -> void:
	if ScreenFX.is_pre_fade_intro() or DisplayServer.get_name() == "headless" or not is_inside_tree() or follower_nodes.is_empty():
		reset_trail(leader_tile, leader_facing)
		return
	var target_px := Vector2(leader_tile * tile_size)
	var moved_any := false
	for fspr in follower_nodes:
		if is_instance_valid(fspr) and fspr.position.distance_squared_to(target_px) > 1.0:
			moved_any = true
			break
	if not moved_any:
		reset_trail(leader_tile, leader_facing)
		return
	var dur := move_party_step_duration_sec
	if EventDirector.ps1_command_pacing_enabled:
		dur *= maxf(0.0, EventDirector.event_timing_scale)
	if dur > 0.01:
		var tw := create_tween().set_parallel(true)
		for fspr in follower_nodes:
			if is_instance_valid(fspr) and fspr.position.distance_squared_to(target_px) > 1.0:
				tw.tween_property(fspr, "position", target_px, dur)
		await tw.finished
	reset_trail(leader_tile, leader_facing)


func set_leader_facing(facing: int) -> void:
	if facing >= 0 and facing <= 3:
		leader_facing = facing & 3
		if not breadcrumb_facings.is_empty():
			breadcrumb_facings[0] = leader_facing
	sync_party_sprites()


func _get_member_sprite_file(member: Dictionary, hero_id: int) -> String:
	if hero_gfx_override.has(hero_id):
		return String(hero_gfx_override[hero_id])
	return String(member.get("sprite_file", ""))


func resolve_hero_gfx_file(gfx_id: int, pal_var: int = 0) -> String:
	# RPG3.EXE 0x8002227C: gfx_id == 0 (or empty/missing custom slot) hides the sprite.
	if gfx_id <= 0:
		return ""
	if gfx_id <= 0x44:
		var pvar := pal_var & 3
		var candidates: Array[String] = []
		if pvar > 0:
			candidates.append("char_builtin_%02X_p%d.png" % [gfx_id, pvar])
		candidates.append("char_builtin_%02X.png" % gfx_id)
		if pvar > 0:
			candidates.append("char_%02d_p%d.png" % [gfx_id, pvar])
		candidates.append("char_%02d.png" % gfx_id)
		for cand in candidates:
			var path := "res://assets/sprites/" + cand
			if ResourceLoader.exists(path) or FileAccess.file_exists(path):
				return cand
		for h in GameRegistry.heroes_by_id.values():
			if int(h.get("sprite_id", -1)) == gfx_id:
				return String(h.get("sprite_file", ""))
		return ""

	var custom_entry: Variant = GameRegistry.custom_characters.get(str(gfx_id), GameRegistry.custom_characters.get(gfx_id, null))
	if typeof(custom_entry) == TYPE_DICTIONARY:
		var cfile := String((custom_entry as Dictionary).get("file", ""))
		if not cfile.is_empty():
			return cfile
	for h in GameRegistry.heroes_by_id.values():
		if int(h.get("sprite_id", -1)) == gfx_id:
			return String(h.get("sprite_file", ""))
	# Backwards compatibility for pre-existing generated projects missing custom_characters in database.
	var prefix := ("char_custom_%02X_" % gfx_id).to_lower()
	var dir := DirAccess.open("res://assets/sprites")
	if dir != null:
		dir.list_dir_begin()
		var fname := dir.get_next()
		while not fname.is_empty():
			if not dir.current_is_dir() and fname.to_lower().begins_with(prefix) and fname.to_lower().ends_with(".png"):
				dir.list_dir_end()
				return fname
			fname = dir.get_next()
		dir.list_dir_end()
	return ""


func set_hero_gfx(hero_id: int, gfx_id: int, pal_var: int = 0) -> void:
	var chosen := resolve_hero_gfx_file(gfx_id, pal_var)
	hero_gfx_override[hero_id] = chosen
	for member in GameRegistry.party:
		if int(member.get("id", -1)) == hero_id:
			member["sprite_file"] = chosen
	if GameRegistry.hero_roster.has(hero_id):
		(GameRegistry.hero_roster[hero_id] as Dictionary)["sprite_file"] = chosen
	sync_party_sprites()


func get_persisted_gfx_overrides() -> Dictionary:
	var out: Dictionary = {}
	for k in hero_gfx_override.keys():
		out[str(int(k))] = String(hero_gfx_override[k])
	return out


func restore_persisted_state(vis: bool, ghost: bool, gfx_overrides: Dictionary) -> void:
	hero_visible = vis
	hero_ghost = ghost
	hero_gfx_override.clear()
	for k in gfx_overrides.keys():
		hero_gfx_override[int(k)] = String(gfx_overrides[k])
	sync_party_sprites()


func apply_hero_effect(arg: int) -> void:
	if arg == 10:
		hero_ghost = not hero_ghost
		sync_party_sprites()
	elif (arg == 5 or arg == 7) and leader_node != null and is_inside_tree():
		var spr := leader_node.get_node_or_null("LeaderSprite") as Sprite2D
		if spr != null:
			var tw := create_tween()
			for _i in range(4):
				tw.tween_property(spr, "modulate:a", 0.25, 0.1)
				tw.tween_property(spr, "modulate:a", 1.0, 0.1)


func sync_party_sprites() -> void:
	var z_val := 11 if (hero_ghost or _debug_noclip_visual) else 2
	if leader_node != null:
		leader_node.z_index = z_val
		var lspr := leader_node.get_node_or_null("LeaderSprite") as Sprite2D
		if lspr != null:
			_apply_member_modulate(0, lspr)
			if not GameRegistry.party.is_empty():
				var lead := GameRegistry.party[0]
				var lid := int(lead.get("id", 1))
				var sfile := _get_member_sprite_file(lead, lid)
				var tex := _load_sprite_tex(sfile)
				lspr.visible = hero_visible and not sfile.is_empty()
				apply_char_sprite_frame(lspr, tex, walk_frame, leader_facing)
			else:
				lspr.visible = false
				apply_char_sprite_frame(lspr, null, walk_frame, leader_facing)

	if followers_container == null:
		return
	followers_container.z_index = z_val
	var needed := maxi(0, GameRegistry.party.size() - 1)
	while follower_nodes.size() < needed:
		var fspr := Sprite2D.new()
		fspr.name = "FollowerSprite_%d" % follower_nodes.size()
		fspr.centered = false
		fspr.offset = Vector2(0.0, -8.0)
		followers_container.add_child(fspr)
		follower_nodes.append(fspr)
	while follower_nodes.size() > needed:
		var extra: Sprite2D = follower_nodes.pop_back()
		if is_instance_valid(extra):
			extra.queue_free()

	for i in range(needed):
		var fspr := follower_nodes[i]
		var member := GameRegistry.party[i + 1]
		var mid := int(member.get("id", i + 2))
		var mfile := _get_member_sprite_file(member, mid)
		var tex := _load_sprite_tex(mfile)
		var b_idx := i + 1
		var ftile := get_follower_tile(b_idx)
		var ffacing := get_follower_facing(b_idx)
		fspr.visible = hero_visible and not mfile.is_empty()
		fspr.z_index = 0
		_apply_member_modulate(i + 1, fspr)
		fspr.position = Vector2(ftile * tile_size)
		apply_char_sprite_frame(fspr, tex, walk_frame, ffacing)


func step_direction(move_dir: int, fast_mode: bool = false, target_node: Node2D = null, custom_duration_sec: float = -1.0, allow_out_of_bounds: bool = false) -> void:
	var dir_idx := move_dir & 3
	leader_facing = dir_idx
	if is_stepping:
		return
	var next_tile := leader_tile + PS1_DIRS[dir_idx]
	var scripted := allow_out_of_bounds or EventDirector.is_busy() or ScreenFX.is_pre_fade_intro()
	if scripted:
		next_tile = Vector2i(maxi(0, next_tile.x), maxi(0, next_tile.y))
	else:
		var map_bounds := EventDirector.get_map_size()
		if map_bounds.x > 0 and map_bounds.y > 0:
			next_tile = Vector2i(
				clampi(next_tile.x, 0, map_bounds.x - 1),
				clampi(next_tile.y, 0, map_bounds.y - 1)
			)
	if next_tile == leader_tile:
		_step_carry_sec = 0.0
		sync_party_sprites()
		return

	is_stepping = true
	walk_phase = (walk_phase + 1) & 3
	walk_frame = WALK_FRAME_CYCLE[walk_phase]
	step_started.emit(next_tile, dir_idx)

	breadcrumb_tiles.push_front(next_tile)
	breadcrumb_facings.push_front(dir_idx)
	var max_len := maxi(16, GameRegistry.party.size() + 6)
	while breadcrumb_tiles.size() > max_len:
		breadcrumb_tiles.pop_back()
		breadcrumb_facings.pop_back()

	leader_tile = next_tile
	var dur := 0.0
	if not ScreenFX.is_pre_fade_intro():
		if custom_duration_sec > 0.0:
			dur = custom_duration_sec
		elif fast_mode:
			dur = fast_step_duration_sec
		else:
			dur = hero_step_duration_sec
		if target_node == null and not EventDirector.is_busy() and GameRegistry.is_playtest_debug_available() and GameRegistry.debug_walk_speed_mult > 1.0:
			dur = dur / GameRegistry.debug_walk_speed_mult
	var actor := target_node if target_node != null else leader_node

	if actor != null and dur > 0.0 and DisplayServer.get_name() != "headless" and is_inside_tree():
		_step_followers.clear()
		for i in range(follower_nodes.size()):
			var fspr := follower_nodes[i]
			var ftile := get_follower_tile(i + 1)
			var ffacing := get_follower_facing(i + 1)
			var member := GameRegistry.party[i + 1]
			var mid := int(member.get("id", i + 2))
			var mfile := _get_member_sprite_file(member, mid)
			var tex := _load_sprite_tex(mfile)
			fspr.visible = hero_visible and not mfile.is_empty()
			apply_char_sprite_frame(fspr, tex, walk_frame, ffacing)
			_step_followers.append({
				"node": fspr,
				"from": fspr.position,
				"to": Vector2(ftile * tile_size),
			})
		if actor == leader_node:
			var lspr := leader_node.get_node_or_null("LeaderSprite") as Sprite2D
			if lspr != null and not GameRegistry.party.is_empty():
				var lead := GameRegistry.party[0]
				var lid := int(lead.get("id", 1))
				var sfile := _get_member_sprite_file(lead, lid)
				var tex := _load_sprite_tex(sfile)
				lspr.visible = hero_visible and not sfile.is_empty()
				apply_char_sprite_frame(lspr, tex, walk_frame, leader_facing)
		_step_from = actor.position
		_step_to = Vector2(next_tile * tile_size)
		_step_actor = actor
		_step_duration = dur
		_step_elapsed = clampf(_step_carry_sec, 0.0, dur * 0.45)
		_step_carry_sec = 0.0
		_step_active = true
		var t0 := clampf(_step_elapsed / maxf(0.001, dur), 0.0, 1.0)
		actor.position = _step_from.lerp(_step_to, t0).round()
		for fd in _step_followers:
			var fn0 := fd["node"] as Node2D
			if fn0 != null:
				fn0.position = (fd["from"] as Vector2).lerp(fd["to"] as Vector2, t0).round()
		await _step_anim_finished
	else:
		_step_carry_sec = 0.0
		if actor != null:
			actor.position = Vector2(next_tile * tile_size)
		if dur > 0.0 and is_inside_tree():
			await get_tree().create_timer(dur).timeout

	is_stepping = false
	sync_party_sprites()
	step_completed.emit(leader_tile, leader_facing)


func step_sequence(move_dir: int, steps: int, fast_mode: bool = false, target_node: Node2D = null) -> void:
	for _i in range(maxi(0, steps)):
		await step_direction(move_dir, fast_mode, target_node, -1.0, true)


func move_party_to(target_tile: Vector2i, fast_mode: bool = false, step_duration_sec: float = -1.0) -> void:
	var tx := maxi(0, target_tile.x)
	var ty := maxi(0, target_tile.y)
	if ScreenFX.is_pre_fade_intro():
		reset_trail(Vector2i(tx, ty), leader_facing)
		return
	var step_dur := step_duration_sec if step_duration_sec > 0.0 else (fast_step_duration_sec if fast_mode else move_party_step_duration_sec)
	var dx_abs := absi(tx - leader_tile.x)
	var dy_abs := absi(ty - leader_tile.y)
	# PSX RPG3.EXE 0x80042BCC moves along the shorter non-zero axis first, then the remaining axis.
	var x_first := (dx_abs > 0 and (dy_abs == 0 or dx_abs <= dy_abs))
	if x_first:
		while leader_tile.x != tx:
			var prev_x := leader_tile.x
			var dx_dir := 1 if tx > leader_tile.x else 3
			await step_direction(dx_dir, fast_mode, null, step_dur, true)
			if leader_tile.x == prev_x:
				break
		while leader_tile.y != ty:
			var prev_y := leader_tile.y
			var dy_dir := 2 if ty > leader_tile.y else 0
			await step_direction(dy_dir, fast_mode, null, step_dur, true)
			if leader_tile.y == prev_y:
				break
	else:
		while leader_tile.y != ty:
			var prev_y := leader_tile.y
			var dy_dir := 2 if ty > leader_tile.y else 0
			await step_direction(dy_dir, fast_mode, null, step_dur, true)
			if leader_tile.y == prev_y:
				break
		while leader_tile.x != tx:
			var prev_x := leader_tile.x
			var dx_dir := 1 if tx > leader_tile.x else 3
			await step_direction(dx_dir, fast_mode, null, step_dur, true)
			if leader_tile.x == prev_x:
				break


func apply_char_sprite_frame(spr: Sprite2D, tex: Texture2D, frame_col: int, facing: int) -> void:
	if spr == null:
		return
	spr.texture = tex
	if tex == null:
		return
	var fc := posmod(frame_col, 3)
	var fdir := facing & 3
	var sy := 0
	var flip := false
	match fdir:
		0:
			sy = 64
		1:
			sy = 32
			flip = true
		2:
			sy = 0
		3:
			sy = 32
	spr.region_enabled = true
	spr.region_rect = Rect2(float(fc * 24), float(sy), 24.0, 32.0)
	spr.flip_h = flip
	spr.offset = Vector2(0.0, -8.0)


func _load_sprite_tex(sprite_file: String) -> Texture2D:
	if sprite_file.is_empty():
		return null
	return GameRegistry.load_texture("res://assets/sprites/" + sprite_file)
