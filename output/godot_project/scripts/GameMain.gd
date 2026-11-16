extends Node2D
## Godot 4 Playable RPG & Live Map/Tile/Event Editor for Project Shinbun ("- W A R R I O R -")
## Supports:
##   - Play Mode: Title Screen, SYS["startup"], automatic per-map intro_event execution,
##     strict P0..P(N-1) page evaluation (switches, items, heroes, gold), async script_stack VM,
##     sub_mode==1 backdrops, Global L2 (<200) + Primary L2 (>=200) rendering & passability,
##     PS1 directional hero/NPC sprites, Shop, Save, Battle, and Credits.
##   - Edit Mode (F5 / Toolbar toggle): Visual Tile Picker (Primary Tileset + Global L2),
##     L1/L2 painting & live passability recomputation, Map Intro Event & Map Events Page
##     reordering, Condition Editor, Bytecode Command Editor, and Save Map JSON back to res://data/maps/.

const PS1_DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const VIEW_W := 576
const VIEW_H := 408
const VIEW_COLS := 24
const VIEW_ROWS := 17

# --- GAME DATA & ASSETS ---
var system_data: Dictionary = {}
var maps_cache: Dictionary = {}
var map_file_by_id: Dictionary = {}
var tex_cache: Dictionary = {}

# --- RUNTIME STATE ---
var editor_mode: bool = false
var screen_mode: String = "title" # title | map | battle | shop | save | credits | gameover
var current_map: Dictionary = {}
var current_map_id: int = 1
var player_pos: Vector2i = Vector2i(18, 2)
var player_facing: int = 2
var hero_visible: bool = true
var hero_gfx_override: Dictionary = {}
var anim_frame: int = 0
var party: Array = []
var gold: int = 0
var switches: Dictionary = {}
var inventory: Dictionary = {}
var ev_runtime: Dictionary = {}
var script_stack: Array = []
var dialogue_queue: Array = []
var choice_cursor: int = 0
var wait_timer: float = 0.0
var screen_tint: Color = Color(0.5, 0.5, 0.5, 1.0)
var flash_timer: float = 0.0
var battle_state: Dictionary = {}
var shop_state: Dictionary = {}
var step_count: int = 0
var noclip: bool = false

# --- EDITOR STATE ---
var edit_cam: Vector2i = Vector2i(0, 0)
var edit_tool: String = "paint_l1" # paint_l1 | paint_l2 | erase_l2 | pick | select_ev
var edit_picker_source: String = "primary" # primary | global_l2
var edit_selected_tid: int = 214
var edit_hover_tid: int = -1
var edit_show_collision: bool = true
var edit_is_dragging: bool = false
var edit_target_mode: String = "intro" # intro | event
var edit_event_idx: int = -1
var edit_page_idx: int = 0
var edit_cmd_idx: int = -1

# --- UI NODES ---
var ui_layer: CanvasLayer
var top_bar: PanelContainer
var btn_mode_toggle: Button
var opt_map_select: OptionButton
var opt_tool_select: OptionButton
var chk_collision: CheckBox
var btn_save_map: Button
var lbl_status: Label

var right_dock: PanelContainer
var dock_tabs: TabContainer
var opt_picker_src: OptionButton
var lbl_tile_info: Label
var picker_scroll: ScrollContainer
var picker_ctrl: Control

var opt_ev_target: OptionButton
var btn_new_ev: Button
var btn_del_ev: Button
var spin_ev_x: SpinBox
var spin_ev_y: SpinBox
var page_list: ItemList
var btn_pg_up: Button
var btn_pg_dn: Button
var btn_pg_add: Button
var btn_pg_del: Button
var opt_spr_type: OptionButton
var spin_spr_id: SpinBox
var opt_trig: OptionButton
var cond_list: ItemList
var opt_cond_type: OptionButton
var spin_cond_val: SpinBox
var cmd_list: ItemList
var opt_cmd_op: OptionButton
var txt_cmd_msg: TextEdit
var spin_arg1: SpinBox
var spin_arg2: SpinBox
var spin_arg3: SpinBox

func _ready() -> void:
    _load_system()
    _build_ui()
    _reset_to_title()
    _sync_editor_ui_visibility()
    queue_redraw()

func _load_system() -> void:
    var f := FileAccess.open("res://data/system.json", FileAccess.READ)
    if f:
        var parsed: Variant = JSON.parse_string(f.get_as_text())
        if typeof(parsed) == TYPE_DICTIONARY:
            system_data = parsed
    for m in system_data.get("map_directory", []):
        map_file_by_id[int(m["map_id"])] = String(m["json_file"])

func _get_tex(rel_path: String) -> Texture2D:
    if rel_path == "":
        return null
    if not tex_cache.has(rel_path):
        var full := "res://assets/" + rel_path
        if ResourceLoader.exists(full):
            tex_cache[rel_path] = load(full)
        else:
            tex_cache[rel_path] = null
    return tex_cache[rel_path]

func _get_map_dict(map_id: int) -> Dictionary:
    if maps_cache.has(map_id):
        return maps_cache[map_id]
    if not map_file_by_id.has(map_id):
        return {}
    var mf := FileAccess.open("res://data/maps/" + map_file_by_id[map_id], FileAccess.READ)
    if not mf:
        return {}
    var parsed: Variant = JSON.parse_string(mf.get_as_text())
    if typeof(parsed) == TYPE_DICTIONARY:
        maps_cache[map_id] = parsed
        return parsed
    return {}

func _create_hero(hero_id: int) -> Dictionary:
    for h in system_data.get("heroes", []):
        if int(h["id"]) == hero_id:
            var bs: Dictionary = h["base_stats"]
            return {
                "id": int(h["id"]), "name": String(h["name"]), "class_name": String(h["class_name"]),
                "level": int(h.get("initial_level", 1)), "sprite_file": String(h["sprite_file"]),
                "hp": int(bs["hp"]), "maxHp": int(bs["hp"]), "mp": int(bs["mp"]), "maxMp": int(bs["mp"]),
                "str": int(bs["str"]), "def": int(bs["def"]), "agi": int(bs["agi"]), "exp": 0, "magics": []
            }
    return {"id": 1, "name": "Tim", "class_name": "Hero", "level": 1, "sprite_file": "char_custom_45_Tim.png", "hp": 30, "maxHp": 30, "mp": 10, "maxMp": 10, "str": 10, "def": 10, "agi": 10, "exp": 0, "magics": []}

func _reset_to_title() -> void:
    screen_mode = "title"
    dialogue_queue.clear()
    script_stack.clear()
    wait_timer = 0.0
    screen_tint = Color(0.5, 0.5, 0.5, 1.0)
    queue_redraw()

func start_new_game() -> void:
    var su: Dictionary = system_data.get("startup", {})
    switches.clear()
    inventory.clear()
    hero_visible = true
    hero_gfx_override.clear()
    gold = int(su.get("initial_gold", 0))
    step_count = 0
    screen_tint = Color(0.5, 0.5, 0.5, 1.0)
    flash_timer = 0.0
    dialogue_queue.clear()
    script_stack.clear()
    party.clear()
    for hid in su.get("initial_party_hero_ids", [1]):
        party.append(_create_hero(int(hid)))
    load_map(int(su.get("map_id", 1)), Vector2i(int(su.get("x", 18)), int(su.get("y", 2))), int(su.get("facing", 2)), true)

func load_map(map_id: int, spawn: Vector2i, facing: int = -1, run_intro: bool = true) -> void:
    var md := _get_map_dict(map_id)
    if md.is_empty():
        return
    current_map = md
    current_map_id = map_id
    screen_mode = "map"
    script_stack.clear()
    dialogue_queue.clear()
    wait_timer = 0.0
    ev_runtime.clear()
    var map_evs: Array = current_map.get("events", [])
    for idx in range(map_evs.size()):
        var ev: Dictionary = map_evs[idx]
        ev_runtime[idx] = {
            "x": int(ev["x"]), "y": int(ev["y"]), "facing": 2,
            "gfx_file": "", "sprite_type": "", "hidden": false
        }
    var w := int(current_map.get("width", 24))
    var h := int(current_map.get("height", 20))
    player_pos = Vector2i(clampi(spawn.x, 0, w - 1), clampi(spawn.y, 0, h - 1))
    if facing >= 0 and facing <= 3:
        player_facing = facing
    if opt_map_select:
        for i in range(opt_map_select.item_count):
            if opt_map_select.get_item_id(i) == map_id:
                opt_map_select.select(i)
                break
    _refresh_editor_for_map()
    if run_intro and not editor_mode:
        var intro_pg := _get_first_intro_page(current_map)
        if not intro_pg.is_empty():
            var cmds: Array = intro_pg.get("commands", [])
            if not cmds.is_empty():
                script_stack.append({"cmds": cmds, "pc": 0, "event": {}, "page": intro_pg, "is_intro": true})
                _pump_script()
    queue_redraw()

# --- STRICT P0..P(N-1) CONDITION EVALUATOR ---
func _eval_page_conditions(pg: Dictionary) -> bool:
    for c in pg.get("conditions", []):
        var ct := String(c.get("type", ""))
        if ct == "switch_on":
            if not bool(switches.get(int(c["switch_id"]), false)): return false
        elif ct == "switch_off":
            if bool(switches.get(int(c["switch_id"]), false)): return false
        elif ct == "has_item":
            if int(inventory.get(int(c["item_id"]), 0)) <= 0: return false
        elif ct == "not_has_item":
            if int(inventory.get(int(c["item_id"]), 0)) > 0: return false
        elif ct == "hero_in_party":
            var found := false
            for p in party:
                if int(p["id"]) == int(c["hero_id"]): found = true
            if not found: return false
        elif ct == "hero_not_in_party":
            for p in party:
                if int(p["id"]) == int(c["hero_id"]): return false
        elif ct == "gold_gte":
            if gold < int(c.get("amount", 0)): return false
        elif ct == "gold_lt":
            if gold >= int(c.get("amount", 0)): return false
    return true

func _get_active_page(ev: Dictionary) -> Dictionary:
    for pg in ev.get("pages", []):
        if _eval_page_conditions(pg):
            return pg
    return {}

func _get_first_intro_page(m: Dictionary) -> Dictionary:
    for pg in m.get("intro_event", []):
        if _eval_page_conditions(pg):
            return pg
    return {}

func _get_ev_idx(ev: Dictionary) -> int:
    return current_map.get("events", []).find(ev)

func _get_ev_pos(ev: Dictionary, idx: int = -1) -> Vector2i:
    var ev_idx := idx if idx >= 0 else _get_ev_idx(ev)
    if ev_runtime.has(ev_idx):
        return Vector2i(int(ev_runtime[ev_idx]["x"]), int(ev_runtime[ev_idx]["y"]))
    return Vector2i(int(ev["x"]), int(ev["y"]))

func _is_ev_blocking(ev: Dictionary, idx: int = -1) -> bool:
    var ev_idx := idx if idx >= 0 else _get_ev_idx(ev)
    if ev_runtime.has(ev_idx) and bool(ev_runtime[ev_idx]["hidden"]):
        return false
    var pg := _get_active_page(ev)
    if pg.is_empty(): return false
    if (int(pg.get("trigger_byte", 0)) & 7) == 4: return false
    var st := String(ev_runtime.get(ev_idx, {}).get("sprite_type", ""))
    if st == "": st = String(pg.get("sprite_type", "none"))
    return st == "builtin_char" or st == "custom_char" or st == "map_object"

func _find_ev_at(pos: Vector2i) -> Dictionary:
    var evs: Array = current_map.get("events", [])
    var fallback: Dictionary = {}
    for idx in range(evs.size()):
        var ev: Dictionary = evs[idx]
        if _get_ev_pos(ev, idx) == pos:
            var pg := _get_active_page(ev)
            if not pg.is_empty():
                if (int(pg.get("trigger_byte", 0)) & 7) > 0 or not pg.get("commands", []).is_empty():
                    return ev
                if fallback.is_empty():
                    fallback = ev
    return fallback

func _is_tile_passable(pos: Vector2i) -> bool:
    var w := int(current_map.get("width", 24))
    var h := int(current_map.get("height", 20))
    if pos.x < 0 or pos.y < 0 or pos.x >= w or pos.y >= h:
        return false
    if noclip:
        return true
    var pass_grid: Array = current_map.get("passable", [])
    if pos.y < pass_grid.size() and pos.x < pass_grid[pos.y].size():
        if int(pass_grid[pos.y][pos.x]) == 0:
            return false
    var evs: Array = current_map.get("events", [])
    for idx in range(evs.size()):
        var ev: Dictionary = evs[idx]
        if _get_ev_pos(ev, idx) == pos and _is_ev_blocking(ev, idx):
            return false
    return true

func _process(delta: float) -> void:
    if flash_timer > 0.0:
        flash_timer = maxf(0.0, flash_timer - delta)
        queue_redraw()
    if not editor_mode and screen_mode == "map" and wait_timer > 0.0:
        wait_timer -= delta
        if wait_timer <= 0.0:
            wait_timer = 0.0
            _pump_script()
            queue_redraw()

# --- INPUT HANDLING (PLAY & EDIT MODES) ---
func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F5:
        _toggle_editor_mode()
        get_viewport().set_input_as_handled()
        return

    if editor_mode:
        _handle_editor_input(event)
        return

    if screen_mode == "title":
        if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.position.y > 44):
            start_new_game()
            get_viewport().set_input_as_handled()
        return

    if screen_mode == "credits" or screen_mode == "gameover":
        if event.is_action_pressed("ui_accept"):
            _reset_to_title()
        return

    if screen_mode == "save":
        if event.is_action_pressed("ui_accept"):
            _perform_save()
        elif event.is_action_pressed("ui_cancel"):
            screen_mode = "map"
            _pump_script()
            queue_redraw()
        return

    if screen_mode == "shop":
        if event.is_action_pressed("ui_cancel"):
            screen_mode = "map"
            _pump_script()
            queue_redraw()
        elif event.is_action_pressed("ui_up"):
            shop_state["cursor"] = maxi(0, int(shop_state.get("cursor", 0)) - 1)
            queue_redraw()
        elif event.is_action_pressed("ui_down"):
            var sz: int = shop_state.get("item_ids", []).size()
            if sz > 0: shop_state["cursor"] = mini(sz - 1, int(shop_state.get("cursor", 0)) + 1)
            queue_redraw()
        elif event.is_action_pressed("ui_accept"):
            _buy_selected_shop_item()
        return

    if screen_mode == "battle":
        if event is InputEventKey and event.pressed:
            if bool(battle_state.get("victory", false)):
                if event.keycode in [KEY_ENTER, KEY_SPACE, KEY_Z, KEY_1]:
                    _battle_action("done")
            elif event.keycode == KEY_1 or event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
                _battle_action("attack")
            elif event.keycode == KEY_2: _battle_action("juke")
            elif event.keycode == KEY_3: _battle_action("heal")
            elif event.keycode == KEY_4 or event.keycode == KEY_ESCAPE: _battle_action("flee")
        return

    if not dialogue_queue.is_empty():
        var cur: Dictionary = dialogue_queue[0]
        if cur.has("choices"):
            var chs: Array = cur["choices"]
            if event.is_action_pressed("ui_up"):
                choice_cursor = (choice_cursor - 1 + chs.size()) % chs.size()
                queue_redraw()
                return
            elif event.is_action_pressed("ui_down"):
                choice_cursor = (choice_cursor + 1) % chs.size()
                queue_redraw()
                return
        if event.is_action_pressed("ui_accept"):
            _advance_dialogue(choice_cursor)
            get_viewport().set_input_as_handled()
        return

    if event.is_action_pressed("ui_accept"):
        if wait_timer > 0.0:
            wait_timer = 0.0
            _pump_script()
            queue_redraw()
            return
        if script_stack.is_empty():
            _interact()
        return

    if not script_stack.is_empty():
        return

    var move_dir := Vector2i.ZERO
    var next_facing := -1
    if event.is_action_pressed("ui_up"): move_dir = Vector2i(0, -1); next_facing = 0
    elif event.is_action_pressed("ui_right"): move_dir = Vector2i(1, 0); next_facing = 1
    elif event.is_action_pressed("ui_down"): move_dir = Vector2i(0, 1); next_facing = 2
    elif event.is_action_pressed("ui_left"): move_dir = Vector2i(-1, 0); next_facing = 3

    if move_dir != Vector2i.ZERO:
        player_facing = next_facing
        anim_frame = (anim_frame + 1) % 3
        var np := player_pos + move_dir
        var touch_ev := _find_ev_at(np)
        if not touch_ev.is_empty() and not noclip:
            var tpg := _get_active_page(touch_ev)
            if (int(tpg.get("trigger_byte", 0)) & 7) == 2 and (not _is_tile_passable(np) or _is_ev_blocking(touch_ev)):
                _execute_event(touch_ev)
                queue_redraw()
                return
        if _is_tile_passable(np):
            player_pos = np
            step_count += 1
            var step_ev := _find_ev_at(np)
            if not step_ev.is_empty():
                var spg := _get_active_page(step_ev)
                var st := int(spg.get("trigger_byte", 0)) & 7
                if st == 2 or st == 4:
                    _execute_event(step_ev)
                    queue_redraw()
                    return
            if current_map_id >= 3 and step_count % 18 == 0:
                var ez: Variant = current_map.get("encounter_zone", null)
                if typeof(ez) == TYPE_DICTIONARY and not ez.get("monster_ids", []).is_empty():
                    var mids: Array = ez["monster_ids"]
                    var mid := int(mids[randi() % mids.size()])
                    _start_battle([mid], int(ez.get("battle_bg_id", 2)), false)
        queue_redraw()

func _interact() -> void:
    var target := player_pos + PS1_DIRS[player_facing]
    var ev := _find_ev_at(target)
    if not ev.is_empty():
        var t := int(_get_active_page(ev).get("trigger_byte", 0)) & 7
        if t == 1 or t == 2:
            _execute_event(ev)
            return
    var stand_ev := _find_ev_at(player_pos)
    if not stand_ev.is_empty():
        var t2 := int(_get_active_page(stand_ev).get("trigger_byte", 0)) & 7
        if t2 == 1 or t2 == 2:
            _execute_event(stand_ev)

func _execute_event(ev: Dictionary) -> void:
    var pg := _get_active_page(ev)
    if pg.is_empty(): return
    var cmds: Array = pg.get("commands", [])
    if cmds.is_empty(): return
    script_stack.append({"cmds": cmds, "pc": 0, "event": ev, "page": pg, "is_intro": false})
    _pump_script()

# --- ASYNC BYTECODE SCRIPT VM ---
func _pump_script() -> void:
    var guard := 0
    while not script_stack.is_empty() and dialogue_queue.is_empty() and screen_mode == "map" and wait_timer <= 0.0:
        guard += 1
        if guard > 2000:
            break
        var frame: Dictionary = script_stack[script_stack.size() - 1]
        var cmds: Array = frame["cmds"]
        var pc: int = int(frame["pc"])
        if pc >= cmds.size():
            script_stack.pop_back()
            continue
        frame["pc"] = pc + 1
        var cmd: Dictionary = cmds[pc]
        var op := String(cmd.get("op", ""))

        if op == "END_BRANCH" or op == "ELSE_BRANCH" or op == "OP_0x00":
            script_stack.pop_back()
            continue
        elif op == "MESSAGE":
            dialogue_queue.append({"text": String(cmd.get("text", "")), "style": int(cmd.get("style", 0))})
            choice_cursor = 0
            break
        elif op == "CHOICE_YES_NO":
            choice_cursor = 0
            dialogue_queue.append({"choices": ["Yes", "No"], "branch_indices": cmd.get("branch_indices", []), "frame": frame})
            break
        elif op == "CHOICE" or op == "CHOICE_CONT" or op == "CHOICE_KEY":
            choice_cursor = 0
            var chs: Array = cmd.get("choices", ["Option 1", "Option 2"])
            dialogue_queue.append({"choices": chs, "branch_indices": cmd.get("branch_indices", []), "frame": frame})
            break
        elif op == "RAND_BRANCH_2":
            var bi: Array = cmd.get("branch_indices", [])
            if bi.size() >= 2:
                frame["pc"] = int(bi[0]) if (randf() * 100.0 < float(cmd.get("chance", 50))) else int(bi[1])
        elif op == "RAND_BRANCH_3":
            var bi3: Array = cmd.get("branch_indices", [])
            if bi3.size() >= 3:
                var r := randf() * 100.0
                var c1 := float(cmd.get("chance1", 33))
                var c2 := float(cmd.get("chance2", 33))
                frame["pc"] = int(bi3[0]) if r < c1 else (int(bi3[1]) if r < c1 + c2 else int(bi3[2]))
        elif op == "CALL_EVENT":
            var tid := int(cmd.get("event_id", -1))
            var pnum := int(cmd.get("page_num", 1))
            for tev in current_map.get("events", []):
                if int(tev["event_id"]) == tid:
                    var tpages: Array = tev.get("pages", [])
                    if not tpages.is_empty():
                        var idx := clampi(tpages.size() - pnum, 0, tpages.size() - 1)
                        var tpg: Dictionary = tpages[idx]
                        var tcmds: Array = tpg.get("commands", [])
                        if not tcmds.is_empty():
                            script_stack.append({"cmds": tcmds, "pc": 0, "event": tev, "page": tpg, "is_intro": false})
                    break
        elif op == "TELEPORT":
            var dst_map := int(cmd.get("map_id", 0))
            if dst_map > 0 and map_file_by_id.has(dst_map):
                load_map(dst_map, Vector2i(int(cmd.get("x", 0)), int(cmd.get("y", 0))), int(cmd.get("dir", -1)), true)
                return
        elif op == "WAIT":
            var fr := int(cmd.get("frames", 0))
            if fr > 0:
                wait_timer = minf(1.8, float(fr) * 0.032)
                break
        elif op == "SET_SWITCH":
            switches[int(cmd["switch_id"])] = int(cmd.get("value", 1)) > 0
        elif op == "CLEAR_SWITCH":
            switches[int(cmd["switch_id"])] = false
        elif op == "CLEAR_SWITCH_RANGE":
            for sid in range(int(cmd["start_id"]), int(cmd["end_id"]) + 1):
                switches[sid] = false
        elif op == "GIVE_ITEM":
            var iid := int(cmd["item_id"])
            inventory[iid] = int(inventory.get(iid, 0)) + 1
        elif op == "TAKE_ITEM":
            var iid2 := int(cmd["item_id"])
            inventory[iid2] = maxi(0, int(inventory.get(iid2, 0)) - 1)
        elif op == "CHANGE_GOLD":
            gold = maxi(0, gold + int(cmd.get("amount", 0)))
        elif op == "CHANGE_HP":
            for p in party:
                p["hp"] = clampi(int(p["hp"]) + int(cmd.get("amount", 0)), 1, int(p["maxHp"]))
        elif op == "CHANGE_MP":
            for p in party:
                p["mp"] = clampi(int(p["mp"]) + int(cmd.get("amount", 0)), 0, int(p["maxMp"]))
        elif op == "GIVE_EXP":
            for p in party:
                p["exp"] = int(p["exp"]) + int(cmd.get("amount", 0))
        elif op == "REVIVE_ALL" or op == "INN_RESTORE" or op == "CURE_STATUS":
            for p in party:
                p["hp"] = p["maxHp"]; p["mp"] = p["maxMp"]
        elif op == "LEARN_MAGIC":
            var mhid := int(cmd.get("hero_id", 1))
            var mid_learn := int(cmd.get("magic_id", 0))
            for p in party:
                if int(p["id"]) == mhid:
                    var mgs: Array = p["magics"]
                    if not mgs.has(mid_learn): mgs.append(mid_learn)
        elif op == "FORGET_MAGIC":
            var fhid := int(cmd.get("hero_id", 1))
            var mid_fgt := int(cmd.get("magic_id", 0))
            for p in party:
                if int(p["id"]) == fhid:
                    p["magics"].erase(mid_fgt)
        elif op == "ADD_PARTY":
            var hid := int(cmd["hero_id"])
            var exists := false
            for p in party:
                if int(p["id"]) == hid: exists = true
            if not exists: party.append(_create_hero(hid))
        elif op == "REMOVE_PARTY":
            if party.size() > 1:
                var next_p: Array = []
                for p in party:
                    if int(p["id"]) != int(cmd["hero_id"]): next_p.append(p)
                party = next_p
        elif op == "SET_PARTY":
            var new_p: Array = []
            for hid in cmd.get("hero_ids", []):
                if int(hid) > 0: new_p.append(_create_hero(int(hid)))
            if not new_p.is_empty(): party = new_p
        elif op == "SET_LEADER":
            var lid := int(cmd["hero_id"])
            for i in range(party.size()):
                if int(party[i]["id"]) == lid and i > 0:
                    var h: Dictionary = party[i]
                    party.remove_at(i)
                    party.push_front(h)
                    break
        elif op == "SET_HERO_GFX":
            var shid := int(cmd.get("hero_id", 1))
            var spid := int(cmd.get("sprite_id", 0))
            for h in system_data.get("heroes", []):
                if int(h["sprite_id"]) == spid:
                    hero_gfx_override[shid] = String(h["sprite_file"])
                    break
            var sfc := int(cmd.get("facing", 255))
            if sfc <= 3: player_facing = sfc
        elif op == "HIDE_HERO":
            hero_visible = false
        elif op == "SHOW_HERO":
            hero_visible = true
        elif op == "TOGGLE_HERO":
            hero_visible = not hero_visible
        elif op == "SET_HERO_FACING":
            var fc := int(cmd.get("facing", 2))
            if fc <= 3: player_facing = fc
        elif op == "STEP_HERO":
            var sd := int(cmd.get("dir", 2))
            var steps := int(cmd.get("steps", 1))
            if sd >= 0 and sd <= 3:
                player_facing = sd
                player_pos += PS1_DIRS[sd] * steps
        elif op == "MOVE_PARTY_TO":
            player_pos = Vector2i(int(cmd["x"]), int(cmd["y"]))
        elif op == "MOVE_SELF":
            var ev_obj: Dictionary = frame.get("event", {})
            if not ev_obj.is_empty():
                var eidx := _get_ev_idx(ev_obj)
                var d := int(cmd.get("dir", 2))
                var stp := int(cmd.get("steps", 1))
                if ev_runtime.has(eidx) and d >= 0 and d <= 3:
                    ev_runtime[eidx]["x"] = int(ev_runtime[eidx]["x"]) + PS1_DIRS[d].x * stp
                    ev_runtime[eidx]["y"] = int(ev_runtime[eidx]["y"]) + PS1_DIRS[d].y * stp
                    ev_runtime[eidx]["facing"] = d
        elif op == "MOVE_EVENT_TO":
            var ev_obj2: Dictionary = frame.get("event", {})
            if not ev_obj2.is_empty():
                var eidx2 := _get_ev_idx(ev_obj2)
                if ev_runtime.has(eidx2):
                    ev_runtime[eidx2]["x"] = int(cmd["x"])
                    ev_runtime[eidx2]["y"] = int(cmd["y"])
        elif op == "SET_EVENT_GFX":
            var ev_obj3: Dictionary = frame.get("event", {})
            if not ev_obj3.is_empty():
                var eidx3 := _get_ev_idx(ev_obj3)
                if ev_runtime.has(eidx3):
                    ev_runtime[eidx3]["gfx_file"] = String(cmd.get("sprite_file", ""))
                    ev_runtime[eidx3]["sprite_type"] = String(cmd.get("sprite_type", "none"))
                    ev_runtime[eidx3]["facing"] = int(cmd.get("facing", 2))
        elif op == "SET_SCREEN_TINT" or op == "FADE_SCREEN_TINT":
            screen_tint = Color(float(cmd.get("r", 128)) / 255.0, float(cmd.get("g", 128)) / 255.0, float(cmd.get("b", 128)) / 255.0, 1.0)
        elif op == "FADE_OUT":
            screen_tint = Color(0, 0, 0, 1)
        elif op == "RESTORE_SCREEN":
            screen_tint = Color(0.5, 0.5, 0.5, 1)
        elif op == "SCREEN_FLASH" or op == "FLASH_BRIEF":
            flash_timer = 0.18
        elif op == "BATTLE" or op == "BOSS_BATTLE":
            _start_battle(cmd.get("monster_ids", [1]), int(cmd.get("bg_id", 1)), bool(cmd.get("no_flee", false)))
            break
        elif op == "SHOP" or op == "EQUIP_SHOP":
            shop_state = {"item_ids": cmd.get("item_ids", []), "cursor": 0}
            screen_mode = "shop"
            break
        elif op == "OPEN_SAVE_MENU":
            screen_mode = "save"
            break
        elif op == "PLAY_CREDITS":
            screen_mode = "credits"
            break
        elif op == "GAME_OVER":
            screen_mode = "gameover"
            break
    queue_redraw()

func _advance_dialogue(idx: int) -> void:
    if dialogue_queue.is_empty(): return
    var cur: Dictionary = dialogue_queue.pop_front()
    if cur.has("choices") and cur.has("frame"):
        var bi: Array = cur.get("branch_indices", [])
        if idx >= 0 and idx < bi.size():
            cur["frame"]["pc"] = int(bi[idx])
    _pump_script()
    queue_redraw()

func _perform_save() -> void:
    var sf := FileAccess.open("user://save_slot_0.json", FileAccess.WRITE)
    if sf:
        sf.store_string(JSON.stringify({"map_id": current_map_id, "x": player_pos.x, "y": player_pos.y, "facing": player_facing, "gold": gold, "switches": switches, "inventory": inventory}))
    screen_mode = "map"
    _pump_script()
    queue_redraw()

func _buy_selected_shop_item() -> void:
    var ids: Array = shop_state.get("item_ids", [])
    var cur := int(shop_state.get("cursor", 0))
    if cur >= 0 and cur < ids.size():
        var iid := int(ids[cur])
        for it in system_data.get("items", []):
            if int(it["id"]) == iid and gold >= int(it["price"]):
                gold -= int(it["price"])
                inventory[iid] = int(inventory.get(iid, 0)) + 1
                break
    queue_redraw()

func _start_battle(mids: Array, bg_id: int, no_flee: bool) -> void:
    var enemies: Array = []
    for mid in mids:
        for m in system_data.get("monsters", []):
            if int(m["id"]) == int(mid):
                enemies.append({"mon": m, "hp": int(m["hp"]), "maxHp": int(m["hp"])})
                break
    if enemies.is_empty(): return
    battle_state = {"enemies": enemies, "bg_id": bg_id, "no_flee": no_flee, "victory": false, "log": ["Enemy blocks your path!"]}
    screen_mode = "battle"
    queue_redraw()

func _battle_action(kind: String) -> void:
    if bool(battle_state.get("victory", false)) or kind == "done":
        screen_mode = "map"
        _pump_script()
        queue_redraw()
        return
    if kind == "flee" and not bool(battle_state.get("no_flee", false)):
        screen_mode = "map"
        _pump_script()
        queue_redraw()
        return
    var enemies: Array = battle_state.get("enemies", [])
    var target: Dictionary = {}
    for e in enemies:
        if int(e["hp"]) > 0:
            target = e; break
    if not target.is_empty():
        if kind == "attack" or kind == "juke":
            var dmg := 24 if kind == "juke" else 16
            target["hp"] = maxi(0, int(target["hp"]) - dmg)
            battle_state["log"] = ["Dealt %d damage to %s!" % [dmg, target["mon"]["name"]]]
        elif kind == "heal":
            for p in party: p["hp"] = p["maxHp"]
            battle_state["log"] = ["Party HP restored!"]
    var any_alive := false
    for e in enemies:
        if int(e["hp"]) > 0: any_alive = true
    if not any_alive:
        battle_state["victory"] = true
        for e in enemies: gold += int(e["mon"]["gold"])
        battle_state["log"] = ["Victory! Press Enter/Space to continue."]
    queue_redraw()

# --- RENDERING ---
func _draw() -> void:
    var view_off := Vector2(16, 52) if editor_mode else Vector2(20, 56)
    draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(0.05, 0.06, 0.08, 1.0))

    if not editor_mode and screen_mode == "title":
        var tt := _get_tex("backgrounds/background_00_custom_title.png")
        if tt: draw_texture_rect(tt, Rect2(view_off, Vector2(VIEW_W, VIEW_H)), false)
        draw_rect(Rect2(view_off + Vector2(96, 260), Vector2(384, 120)), Color(0, 0, 0, 0.78))
        var font := ThemeDB.fallback_font
        draw_string(font, view_off + Vector2(180, 295), "- W A R R I O R -", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.GOLD)
        draw_string(font, view_off + Vector2(120, 330), "Press ENTER / Click to Start  |  F5 = Map & Event Editor", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.CYAN)
        return

    if not editor_mode and screen_mode == "credits":
        draw_rect(Rect2(view_off, Vector2(VIEW_W, VIEW_H)), Color(0.02, 0.02, 0.04, 1))
        var f := ThemeDB.fallback_font
        draw_string(f, view_off + Vector2(160, 140), "- W A R R I O R -  CREDITS", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.GOLD)
        draw_string(f, view_off + Vector2(110, 190), "molasses prod. • Colby Shenkle • James Coburn • Matt Olsen", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
        draw_string(f, view_off + Vector2(170, 250), "[Press ENTER to Return to Title]", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.CYAN)
        return

    if not editor_mode and screen_mode == "battle":
        var bg_id := int(battle_state.get("bg_id", 1))
        var bgt := _get_tex("backgrounds/background_%02d.png" % clampi(bg_id, 1, 10))
        if bgt: draw_texture_rect(bgt, Rect2(view_off, Vector2(VIEW_W, 280)), false)
        for e in battle_state.get("enemies", []):
            if int(e["hp"]) > 0:
                var mt := _get_tex("monsters/" + String(e["mon"]["sprite_file"]))
                if mt: draw_texture_rect(mt, Rect2(view_off + Vector2(220, 80), mt.get_size() * 1.4), false)
                break
        draw_rect(Rect2(view_off + Vector2(0, 280), Vector2(VIEW_W, 128)), Color(0.06, 0.08, 0.14, 1))
        var f := ThemeDB.fallback_font
        var logs: Array = battle_state.get("log", [])
        if not logs.is_empty():
            draw_string(f, view_off + Vector2(20, 320), String(logs[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
        draw_string(f, view_off + Vector2(20, 370), "[1] Attack   [2] Juke   [3] Heal   [4] Flee", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.GOLD)
        return

    if current_map.is_empty():
        return

    var w := int(current_map["width"])
    var h := int(current_map["height"])
    var l1: Array = current_map["layer1"]
    var l2: Array = current_map["layer2"]
    var pass_grid: Array = current_map.get("passable", [])
    var atlas := _get_tex("tilesets/" + String(current_map["tileset_atlas"]))
    var gl2_atlas := _get_tex("tilesets/" + String(system_data.get("global_l2_atlas", "tileset_global_l2.png")))
    var sub_atlas: Texture2D = null
    if int(current_map.get("sub_mode", 0)) == 1 and current_map.get("sub_tileset_file") != null:
        sub_atlas = _get_tex("tilesets/" + String(current_map["sub_tileset_file"]))
    var sub_map: Variant = current_map.get("sub_tile_map", null)

    var cam := edit_cam if editor_mode else Vector2i(
        clampi(player_pos.x - VIEW_COLS / 2, 0, maxi(0, w - VIEW_COLS)),
        clampi(player_pos.y - VIEW_ROWS / 2, 0, maxi(0, h - VIEW_ROWS))
    )

    for ry in range(VIEW_ROWS):
        var my := cam.y + ry
        if my >= h: continue
        for rx in range(VIEW_COLS):
            var mx := cam.x + rx
            if mx >= w: continue
            var dp := view_off + Vector2(rx * 24, ry * 24)
            if sub_atlas != null and typeof(sub_map) == TYPE_ARRAY:
                var stid := int(sub_map[(mx % 13) + (my % 10) * 13])
                _draw_atlas_tile(sub_atlas, stid, dp)
            var t1 := int(l1[my][mx])
            if int(current_map.get("sub_mode", 0)) != 1 or t1 != 0:
                _draw_atlas_tile(atlas, t1, dp)
            var t2 := int(l2[my][mx])
            if t2 >= 0:
                _draw_atlas_tile(gl2_atlas if t2 < 200 else atlas, t2, dp)
            if editor_mode and edit_show_collision and my < pass_grid.size() and int(pass_grid[my][mx]) == 0:
                draw_rect(Rect2(dp, Vector2(24, 24)), Color(0.9, 0.2, 0.2, 0.35))

    # Draw Events
    var events: Array = current_map.get("events", [])
    for idx in range(events.size()):
        var ev: Dictionary = events[idx]
        var epos := Vector2i(int(ev["x"]), int(ev["y"])) if editor_mode else _get_ev_pos(ev, idx)
        if epos.x < cam.x or epos.x >= cam.x + VIEW_COLS or epos.y < cam.y or epos.y >= cam.y + VIEW_ROWS:
            continue
        var dp := view_off + Vector2((epos.x - cam.x) * 24, (epos.y - cam.y) * 24)
        if not editor_mode and ev_runtime.has(idx) and bool(ev_runtime[idx]["hidden"]):
            continue
        var pg := _get_active_page(ev)
        if pg.is_empty() and editor_mode and not ev.get("pages", []).is_empty():
            pg = ev["pages"][ev["pages"].size() - 1]
        if not pg.is_empty():
            var stype := String(pg.get("sprite_type", "none"))
            var sfile := String(pg.get("sprite_file", "")) if pg.get("sprite_file") != null else ""
            if not editor_mode and ev_runtime.has(idx) and String(ev_runtime[idx]["sprite_type"]) != "":
                stype = String(ev_runtime[idx]["sprite_type"])
                sfile = String(ev_runtime[idx]["gfx_file"])
            if stype != "none" and sfile != "":
                var stex := _get_tex("sprites/" + sfile)
                if stex:
                    if stype == "builtin_char" or stype == "custom_char":
                        _draw_char(stex, 1, int(ev_runtime.get(idx, {}).get("facing", 2)), dp + Vector2(0, -8))
                    else:
                        draw_texture(stex, dp + Vector2(0, -(stex.get_height() - 24)))
        if editor_mode:
            var sel := (edit_target_mode == "event" and idx == edit_event_idx)
            draw_rect(Rect2(dp + Vector2(1, 1), Vector2(22, 22)), Color.CYAN if sel else Color(1, 0.82, 0.25, 0.9), false, 2.0 if sel else 1.0)

    # Draw Player
    if not editor_mode and hero_visible and not party.is_empty():
        var lead_id := int(party[0]["id"])
        var pfile := String(hero_gfx_override.get(lead_id, party[0]["sprite_file"]))
        var ptex := _get_tex("sprites/" + pfile)
        var pp := view_off + Vector2((player_pos.x - cam.x) * 24, (player_pos.y - cam.y) * 24 - 8)
        if ptex:
            _draw_char(ptex, anim_frame % 3, player_facing, pp)

    # Tint & flash
    if not editor_mode:
        if screen_tint.r == 0.0 and screen_tint.g == 0.0 and screen_tint.b == 0.0:
            draw_rect(Rect2(view_off, Vector2(VIEW_W, VIEW_H)), Color.BLACK)
        elif not is_equal_approx(screen_tint.r, 0.5) or not is_equal_approx(screen_tint.g, 0.5) or not is_equal_approx(screen_tint.b, 0.5):
            draw_rect(Rect2(view_off, Vector2(VIEW_W, VIEW_H)), Color(screen_tint.r, screen_tint.g, screen_tint.b, 0.45))
        if flash_timer > 0.0:
            draw_rect(Rect2(view_off, Vector2(VIEW_W, VIEW_H)), Color(1, 1, 1, 0.65))

    # Play mode dialogue / shop / save HUD & Right Status Panel
    var f := ThemeDB.fallback_font
    if not editor_mode:
        # Right-side status HUD (x=612..1260)
        var hud_pos := Vector2(612, 56)
        draw_rect(Rect2(hud_pos, Vector2(648, 408)), Color(0.08, 0.10, 0.15, 0.94))
        draw_rect(Rect2(hud_pos, Vector2(648, 408)), Color(0.24, 0.29, 0.40, 1.0), false, 1.5)
        draw_string(f, hud_pos + Vector2(14, 24), "MAP #%02d: %s   Pos (%d, %d)   Change: %d" % [current_map_id, String(current_map.get("name", "")), player_pos.x, player_pos.y, gold], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.GOLD)
        var py := 54
        for p in party:
            draw_string(f, hud_pos + Vector2(14, py), "%s (%s) Lv.%d   HP %d/%d   MP %d/%d   EXP %d" % [String(p["name"]), String(p["class_name"]), int(p["level"]), int(p["hp"]), int(p["maxHp"]), int(p["mp"]), int(p["maxMp"]), int(p["exp"])], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
            py += 20
        var inv_items: Array[String] = []
        for k in inventory.keys():
            if int(inventory[k]) > 0:
                inv_items.append("#%d x%d" % [int(k), int(inventory[k])])
        draw_string(f, hud_pos + Vector2(14, 160), "Stuff: %s" % (", ".join(inv_items.slice(0, 8)) if not inv_items.is_empty() else "Empty"), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.75, 0.85, 0.98))
        var active_sw: Array[String] = []
        for sk in switches.keys():
            if bool(switches[sk]): active_sw.append(str(sk))
        draw_string(f, hud_pos + Vector2(14, 186), "Active Switches: %s" % (", ".join(active_sw.slice(0, 16)) if not active_sw.is_empty() else "None"), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.55, 0.88, 0.72))
        draw_string(f, hud_pos + Vector2(14, 224), "Controls: Arrows/WASD = Move  |  Enter/Space = Action  |  F5 = Map & Event Editor", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.65, 0.72, 0.84))

        if screen_mode == "shop":
            draw_rect(Rect2(view_off + Vector2(36, 36), Vector2(VIEW_W - 72, 330)), Color(0.05, 0.07, 0.14, 0.95))
            draw_string(f, view_off + Vector2(54, 64), "SHOP (Change: %d) — Up/Down + Enter, Esc Exit:" % gold, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.GOLD)
            var ids: Array = shop_state.get("item_ids", [])
            for i in range(mini(8, ids.size())):
                var iid := int(ids[i])
                var iname := "Item #%d" % iid
                var iprice := 0
                for it in system_data.get("items", []):
                    if int(it["id"]) == iid: iname = String(it["name"]); iprice = int(it["price"]); break
                var ccol := Color.CYAN if i == int(shop_state.get("cursor", 0)) else Color.WHITE
                draw_string(f, view_off + Vector2(64, 94 + i * 28), "%s%s (%d)" % [("▶ " if i == int(shop_state.get("cursor", 0)) else "  "), iname, iprice], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ccol)
        elif screen_mode == "save":
            draw_rect(Rect2(view_off + Vector2(96, 120), Vector2(384, 140)), Color(0.05, 0.08, 0.16, 0.95))
            draw_string(f, view_off + Vector2(130, 175), "Save Progress? [Enter = Save, Esc = Cancel]", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.GOLD)
        elif not dialogue_queue.is_empty():
            var cur: Dictionary = dialogue_queue[0]
            var by := 140 if (int(cur.get("style", 0)) == 4 and screen_tint.r == 0.0) else 252
            draw_rect(Rect2(view_off + Vector2(18, by), Vector2(VIEW_W - 36, 146)), Color(0.04, 0.06, 0.12, 0.94))
            draw_rect(Rect2(view_off + Vector2(18, by), Vector2(VIEW_W - 36, 146)), Color(0.82, 0.85, 0.92), false, 2.0)
            if cur.has("text"):
                var lines := String(cur["text"]).split("\n")
                for i in range(mini(6, lines.size())):
                    draw_string(f, view_off + Vector2(32, by + 26 + i * 19), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
            elif cur.has("choices"):
                var chs: Array = cur["choices"]
                for i in range(chs.size()):
                    var col := Color.GOLD if i == choice_cursor else Color.WHITE
                    draw_string(f, view_off + Vector2(40, by + 34 + i * 24), "%s%d. %s" % [("▶ " if i == choice_cursor else "  "), i + 1, String(chs[i])], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, col)
    else:
        draw_string(f, view_off + Vector2(8, VIEW_H + 22), "Map #%d %s (%dx%d) • Camera (%d,%d) • Arrows/WASD = Pan Viewport • Left-Click = Apply Tool" % [current_map_id, String(current_map.get("name", "")), w, h, cam.x, cam.y], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.7, 0.85, 1.0))

func _draw_atlas_tile(tex: Texture2D, tid: int, pos: Vector2) -> void:
    if tex == null or tid < 0: return
    var sx := (tid % 10) * 24
    var sy := (tid / 10) * 24
    if sy + 24 <= int(tex.get_height()):
        draw_texture_rect_region(tex, Rect2(pos, Vector2(24, 24)), Rect2(sx, sy, 24, 24))

func _draw_char(tex: Texture2D, fcol: int, facing: int, pos: Vector2) -> void:
    var sx := (fcol % 3) * 24
    if facing == 1:
        draw_set_transform(pos + Vector2(24, 0), 0.0, Vector2(-1.0, 1.0))
        draw_texture_rect_region(tex, Rect2(Vector2.ZERO, Vector2(24, 32)), Rect2(sx, 32, 24, 32))
        draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    else:
        var sy := 64 if facing == 0 else (32 if facing == 3 else 0)
        draw_texture_rect_region(tex, Rect2(pos, Vector2(24, 32)), Rect2(sx, sy, 24, 32))

# ==============================================================================
# VISUAL EDITOR UI & HANDLERS (TILE PICKER, MAP PAINTER, EVENT & INTRO EDITOR)
# ==============================================================================
func _build_ui() -> void:
    ui_layer = CanvasLayer.new()
    add_child(ui_layer)

    top_bar = PanelContainer.new()
    top_bar.position = Vector2(8, 6)
    top_bar.size = Vector2(1264, 40)
    ui_layer.add_child(top_bar)
    var hbox := HBoxContainer.new()
    hbox.add_theme_constant_override("separation", 8)
    top_bar.add_child(hbox)

    btn_mode_toggle = Button.new()
    btn_mode_toggle.text = "Edit Mode (F5)"
    btn_mode_toggle.pressed.connect(_toggle_editor_mode)
    hbox.add_child(btn_mode_toggle)

    opt_map_select = OptionButton.new()
    for m in system_data.get("map_directory", []):
        opt_map_select.add_item("#%02d %s" % [int(m["map_id"]), String(m["name"])], int(m["map_id"]))
    opt_map_select.item_selected.connect(_on_map_selected)
    hbox.add_child(opt_map_select)

    opt_tool_select = OptionButton.new()
    opt_tool_select.add_item("Paint L1", 0)
    opt_tool_select.add_item("Paint L2", 1)
    opt_tool_select.add_item("Erase L2", 2)
    opt_tool_select.add_item("Pick Tile", 3)
    opt_tool_select.add_item("Select Event", 4)
    opt_tool_select.item_selected.connect(func(i): edit_tool = ["paint_l1", "paint_l2", "erase_l2", "pick", "select_ev"][i])
    hbox.add_child(opt_tool_select)

    chk_collision = CheckBox.new()
    chk_collision.text = "Show Collision"
    chk_collision.button_pressed = true
    chk_collision.toggled.connect(func(v): edit_show_collision = v; queue_redraw())
    hbox.add_child(chk_collision)

    btn_save_map = Button.new()
    btn_save_map.text = "Save Map JSON"
    btn_save_map.pressed.connect(_save_current_map_json)
    hbox.add_child(btn_save_map)

    lbl_status = Label.new()
    lbl_status.text = "Play Mode • F5 switches between Play & Editor"
    hbox.add_child(lbl_status)

    # Right Dock for Editor
    right_dock = PanelContainer.new()
    right_dock.position = Vector2(604, 52)
    right_dock.size = Vector2(668, 696)
    ui_layer.add_child(right_dock)

    dock_tabs = TabContainer.new()
    right_dock.add_child(dock_tabs)

    # TAB 1: TILE PICKER
    var tp_box := VBoxContainer.new()
    tp_box.name = "Tile Picker"
    dock_tabs.add_child(tp_box)

    var tp_top := HBoxContainer.new()
    tp_box.add_child(tp_top)
    opt_picker_src = OptionButton.new()
    opt_picker_src.add_item("Primary Tileset (L1 & L2 >= 200)", 0)
    opt_picker_src.add_item("Global L2 Objects (1..193)", 1)
    opt_picker_src.item_selected.connect(func(i):
        edit_picker_source = "primary" if i == 0 else "global_l2"
        if edit_picker_source == "global_l2":
            edit_tool = "paint_l2"; opt_tool_select.select(1)
        _update_picker_size()
        picker_ctrl.queue_redraw()
    )
    tp_top.add_child(opt_picker_src)
    lbl_tile_info = Label.new()
    lbl_tile_info.text = "Selected Tile: 214"
    tp_top.add_child(lbl_tile_info)

    picker_scroll = ScrollContainer.new()
    picker_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    picker_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    tp_box.add_child(picker_scroll)
    picker_ctrl = Control.new()
    picker_ctrl.custom_minimum_size = Vector2(480, 1440)
    picker_ctrl.draw.connect(_on_picker_draw)
    picker_ctrl.gui_input.connect(_on_picker_gui_input)
    picker_scroll.add_child(picker_ctrl)

    # TAB 2: EVENTS & INTRO EDITOR
    var ev_scroll := ScrollContainer.new()
    ev_scroll.name = "Events & Intro"
    dock_tabs.add_child(ev_scroll)
    var ev_box := VBoxContainer.new()
    ev_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    ev_box.add_theme_constant_override("separation", 6)
    ev_scroll.add_child(ev_box)

    var row_tgt := HBoxContainer.new()
    ev_box.add_child(row_tgt)
    opt_ev_target = OptionButton.new()
    opt_ev_target.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    opt_ev_target.item_selected.connect(_on_target_selected)
    row_tgt.add_child(opt_ev_target)
    spin_ev_x = SpinBox.new(); spin_ev_x.max_value = 255; spin_ev_x.prefix = "X:"; row_tgt.add_child(spin_ev_x)
    spin_ev_y = SpinBox.new(); spin_ev_y.max_value = 255; spin_ev_y.prefix = "Y:"; row_tgt.add_child(spin_ev_y)
    btn_new_ev = Button.new(); btn_new_ev.text = "+Event"
    btn_new_ev.pressed.connect(_add_new_event)
    row_tgt.add_child(btn_new_ev)
    btn_del_ev = Button.new(); btn_del_ev.text = "Del Event"
    btn_del_ev.pressed.connect(_delete_selected_event)
    row_tgt.add_child(btn_del_ev)

    var lbl_p := Label.new(); lbl_p.text = "Pages (Checked TOP P0 to BOTTOM — First matching page runs):"; ev_box.add_child(lbl_p)
    page_list = ItemList.new(); page_list.custom_minimum_size = Vector2(0, 96)
    page_list.item_selected.connect(func(i): edit_page_idx = i; _populate_page_fields())
    ev_box.add_child(page_list)

    var row_pbtn := HBoxContainer.new(); ev_box.add_child(row_pbtn)
    btn_pg_up = Button.new(); btn_pg_up.text = "Page Up"; btn_pg_up.pressed.connect(func(): _move_page(-1)); row_pbtn.add_child(btn_pg_up)
    btn_pg_dn = Button.new(); btn_pg_dn.text = "Page Down"; btn_pg_dn.pressed.connect(func(): _move_page(1)); row_pbtn.add_child(btn_pg_dn)
    btn_pg_add = Button.new(); btn_pg_add.text = "+Add Page"; btn_pg_add.pressed.connect(_add_page); row_pbtn.add_child(btn_pg_add)
    btn_pg_del = Button.new(); btn_pg_del.text = "Del Page"; btn_pg_del.pressed.connect(_delete_page); row_pbtn.add_child(btn_pg_del)

    var row_props := HBoxContainer.new(); ev_box.add_child(row_props)
    opt_spr_type = OptionButton.new()
    for st in ["none", "builtin_char", "custom_char", "map_object"]: opt_spr_type.add_item(st)
    row_props.add_child(opt_spr_type)
    spin_spr_id = SpinBox.new(); spin_spr_id.max_value = 255; row_props.add_child(spin_spr_id)
    opt_trig = OptionButton.new()
    opt_trig.add_item("Auto/Called (0x78)", 0x78)
    opt_trig.add_item("Action Key (0x79)", 0x79)
    opt_trig.add_item("Touch/Bump (0x7A)", 0x7A)
    opt_trig.add_item("Step Floor (0x7C)", 0x7C)
    row_props.add_child(opt_trig)
    var btn_apply_props := Button.new(); btn_apply_props.text = "Apply Props"; btn_apply_props.pressed.connect(_apply_page_props); row_props.add_child(btn_apply_props)

    var lbl_c := Label.new(); lbl_c.text = "Conditions:"; ev_box.add_child(lbl_c)
    cond_list = ItemList.new(); cond_list.custom_minimum_size = Vector2(0, 68); ev_box.add_child(cond_list)
    var row_cbtn := HBoxContainer.new(); ev_box.add_child(row_cbtn)
    opt_cond_type = OptionButton.new()
    for ct in ["switch_on", "switch_off", "has_item", "not_has_item", "hero_in_party", "hero_not_in_party", "gold_gte", "gold_lt"]:
        opt_cond_type.add_item(ct)
    row_cbtn.add_child(opt_cond_type)
    spin_cond_val = SpinBox.new(); spin_cond_val.max_value = 65535; row_cbtn.add_child(spin_cond_val)
    var btn_cadd := Button.new(); btn_cadd.text = "+Add Cond"; btn_cadd.pressed.connect(_add_condition); row_cbtn.add_child(btn_cadd)
    var btn_cdel := Button.new(); btn_cdel.text = "Del Cond"; btn_cdel.pressed.connect(_del_condition); row_cbtn.add_child(btn_cdel)

    var lbl_cmd := Label.new(); lbl_cmd.text = "Commands:"; ev_box.add_child(lbl_cmd)
    cmd_list = ItemList.new(); cmd_list.custom_minimum_size = Vector2(0, 125)
    cmd_list.item_selected.connect(_on_cmd_selected)
    ev_box.add_child(cmd_list)

    var row_cmdb := HBoxContainer.new(); ev_box.add_child(row_cmdb)
    var btn_cup := Button.new(); btn_cup.text = "Cmd Up"; btn_cup.pressed.connect(func(): _move_cmd(-1)); row_cmdb.add_child(btn_cup)
    var btn_cdn := Button.new(); btn_cdn.text = "Cmd Down"; btn_cdn.pressed.connect(func(): _move_cmd(1)); row_cmdb.add_child(btn_cdn)
    var btn_cnew := Button.new(); btn_cnew.text = "+Add Cmd"; btn_cnew.pressed.connect(_add_cmd); row_cmdb.add_child(btn_cnew)
    var btn_cdl := Button.new(); btn_cdl.text = "Del Cmd"; btn_cdl.pressed.connect(_del_cmd); row_cmdb.add_child(btn_cdl)
    var btn_capply := Button.new(); btn_capply.text = "Apply Cmd Edit"; btn_capply.pressed.connect(_apply_cmd_edit); row_cmdb.add_child(btn_capply)

    var row_ce := HBoxContainer.new(); ev_box.add_child(row_ce)
    opt_cmd_op = OptionButton.new()
    for opname in ["MESSAGE", "CHOICE_YES_NO", "SET_SWITCH", "CLEAR_SWITCH", "TELEPORT", "CALL_EVENT", "GIVE_ITEM", "TAKE_ITEM", "CHANGE_GOLD", "SHOW_HERO", "HIDE_HERO", "SET_HERO_FACING", "STEP_HERO", "MOVE_PARTY_TO", "SET_SCREEN_TINT", "FADE_SCREEN_TINT", "WAIT", "BATTLE", "PLAY_BGM", "PLAY_SFX", "PLAY_CREDITS", "OPEN_SAVE_MENU", "END_BRANCH", "ELSE_BRANCH"]:
        opt_cmd_op.add_item(opname)
    row_ce.add_child(opt_cmd_op)
    spin_arg1 = SpinBox.new(); spin_arg1.max_value = 9999; spin_arg1.prefix = "A1:"; row_ce.add_child(spin_arg1)
    spin_arg2 = SpinBox.new(); spin_arg2.max_value = 9999; spin_arg2.prefix = "A2:"; row_ce.add_child(spin_arg2)
    spin_arg3 = SpinBox.new(); spin_arg3.max_value = 9999; spin_arg3.prefix = "A3:"; row_ce.add_child(spin_arg3)

    txt_cmd_msg = TextEdit.new(); txt_cmd_msg.custom_minimum_size = Vector2(0, 62); ev_box.add_child(txt_cmd_msg)

func _sync_editor_ui_visibility() -> void:
    btn_mode_toggle.text = "Play Mode (F5)" if editor_mode else "Edit Mode (F5)"
    opt_tool_select.visible = editor_mode
    chk_collision.visible = editor_mode
    btn_save_map.visible = editor_mode
    right_dock.visible = editor_mode
    lbl_status.text = ("EDIT MODE • Drag/Click Map or Pick Tiles/Events" if editor_mode else "PLAY MODE • F5 opens Map/Tile/Event Editor")

func _toggle_editor_mode() -> void:
    editor_mode = not editor_mode
    _sync_editor_ui_visibility()
    if editor_mode:
        var w := int(current_map.get("width", 24))
        var h := int(current_map.get("height", 20))
        edit_cam = Vector2i(clampi(player_pos.x - VIEW_COLS / 2, 0, maxi(0, w - VIEW_COLS)), clampi(player_pos.y - VIEW_ROWS / 2, 0, maxi(0, h - VIEW_ROWS)))
        _refresh_editor_for_map()
    queue_redraw()

func _on_map_selected(idx: int) -> void:
    var mid := opt_map_select.get_item_id(idx)
    var md := _get_map_dict(mid)
    var mw := int(md.get("width", 24))
    var mh := int(md.get("height", 20))
    var sp := Vector2i(18, 21) if mid == 1 else (Vector2i(59, 51) if mid == 2 else Vector2i(mw / 2, mh / 2))
    load_map(mid, sp, 2, not editor_mode)
    if editor_mode:
        edit_cam = Vector2i(clampi(sp.x - VIEW_COLS / 2, 0, maxi(0, mw - VIEW_COLS)), clampi(sp.y - VIEW_ROWS / 2, 0, maxi(0, mh - VIEW_ROWS)))
        queue_redraw()

func _refresh_editor_for_map() -> void:
    if not opt_ev_target: return
    opt_ev_target.clear()
    opt_ev_target.add_item("Map Intro Event (pt_records)", 0)
    for ev in current_map.get("events", []):
        opt_ev_target.add_item("Event #%d @ (%d,%d)" % [int(ev["event_id"]), int(ev["x"]), int(ev["y"])], int(ev["event_id"]) + 100)
    edit_target_mode = "intro"
    edit_event_idx = -1
    edit_page_idx = 0
    _update_picker_size()
    if picker_ctrl: picker_ctrl.queue_redraw()
    _populate_pages_list()

func _update_picker_size() -> void:
    if not picker_ctrl or current_map.is_empty(): return
    var tpath := String(system_data.get("global_l2_atlas", "tileset_global_l2.png")) if edit_picker_source == "global_l2" else String(current_map.get("tileset_atlas", "tileset_rec_000.png"))
    var tex := _get_tex("tilesets/" + tpath)
    var th := int(tex.get_height()) if tex else 480
    picker_ctrl.custom_minimum_size = Vector2(480, th * 2)

func _on_picker_draw() -> void:
    if current_map.is_empty(): return
    var is_gl2 := (edit_picker_source == "global_l2")
    var tpath := String(system_data.get("global_l2_atlas", "tileset_global_l2.png")) if is_gl2 else String(current_map.get("tileset_atlas", "tileset_rec_000.png"))
    var tex := _get_tex("tilesets/" + tpath)
    if tex == null: return
    picker_ctrl.draw_rect(Rect2(Vector2.ZERO, picker_ctrl.size), Color(0.08, 0.09, 0.12, 1))
    picker_ctrl.draw_texture_rect(tex, Rect2(Vector2.ZERO, tex.get_size() * 2.0), false)
    var rows := int(tex.get_height()) / 24
    var font := ThemeDB.fallback_font
    var pm: Array = system_data.get("global_l2_pass_meta", []) if is_gl2 else current_map.get("pass_meta", [])
    var c1 := int(current_map.get("c1", 200))
    var c2 := int(current_map.get("c2", 200))
    for r in range(rows):
        for c in range(10):
            var tid := r * 10 + c
            if is_gl2 and tid >= pm.size(): continue
            var rect := Rect2(c * 48, r * 48, 48, 48)
            picker_ctrl.draw_rect(rect, Color(1, 1, 1, 0.14), false, 1.0)
            var pidx := tid if (is_gl2 or tid < c1) else (c1 + (tid - c2))
            var pbyte := int(pm[pidx]) if (pidx >= 0 and pidx < pm.size()) else 0
            if (pbyte & 0x80) != 0:
                picker_ctrl.draw_string(font, rect.position + Vector2(35, 13), "X", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1, 0.35, 0.35, 0.85))
            picker_ctrl.draw_string(font, rect.position + Vector2(2, 44), str(tid), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.95, 0.9, 0.5, 0.8))
            if tid == edit_selected_tid:
                picker_ctrl.draw_rect(rect, Color.CYAN, false, 3.0)

func _on_picker_gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        var col := int(event.position.x / 48.0)
        var row := int(event.position.y / 48.0)
        if col < 0 or col >= 10 or row < 0: return
        var is_gl2 := (edit_picker_source == "global_l2")
        var tpath := String(system_data.get("global_l2_atlas", "tileset_global_l2.png")) if is_gl2 else String(current_map.get("tileset_atlas", "tileset_rec_000.png"))
        var tex := _get_tex("tilesets/" + tpath)
        var max_rows := (int(tex.get_height()) / 24) if tex else 60
        if row >= max_rows: return
        var tid := row * 10 + col
        var gl2_pm: Array = system_data.get("global_l2_pass_meta", [])
        if is_gl2 and tid >= gl2_pm.size(): return
        edit_selected_tid = tid
        var c1 := int(current_map.get("c1", 200))
        if is_gl2 or tid >= 200:
            edit_tool = "paint_l2"; opt_tool_select.select(1)
        elif tid < c1:
            edit_tool = "paint_l1"; opt_tool_select.select(0)
        lbl_tile_info.text = "Tile #%d (%s)" % [tid, ("Global L2" if is_gl2 else ("Primary L2" if tid >= 200 else "Primary L1"))]
        picker_ctrl.queue_redraw()

func _handle_editor_input(event: InputEvent) -> void:
    var w := int(current_map.get("width", 24))
    var h := int(current_map.get("height", 20))
    if event.is_action_pressed("ui_up"): edit_cam.y = maxi(0, edit_cam.y - 2); queue_redraw(); return
    elif event.is_action_pressed("ui_down"): edit_cam.y = mini(maxi(0, h - VIEW_ROWS), edit_cam.y + 2); queue_redraw(); return
    elif event.is_action_pressed("ui_left"): edit_cam.x = maxi(0, edit_cam.x - 2); queue_redraw(); return
    elif event.is_action_pressed("ui_right"): edit_cam.x = mini(maxi(0, w - VIEW_COLS), edit_cam.x + 2); queue_redraw(); return

    var view_rect := Rect2(Vector2(16, 52), Vector2(VIEW_W, VIEW_H))
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        edit_is_dragging = event.pressed and view_rect.has_point(event.position)
        if edit_is_dragging:
            _apply_map_tool_at(event.position)
    elif event is InputEventMouseMotion and edit_is_dragging and view_rect.has_point(event.position):
        _apply_map_tool_at(event.position)

func _apply_map_tool_at(mpos: Vector2) -> void:
    var tx := edit_cam.x + int((mpos.x - 16.0) / 24.0)
    var ty := edit_cam.y + int((mpos.y - 52.0) / 24.0)
    var w := int(current_map.get("width", 24))
    var h := int(current_map.get("height", 20))
    if tx < 0 or ty < 0 or tx >= w or ty >= h: return

    if edit_tool == "paint_l1":
        current_map["layer1"][ty][tx] = edit_selected_tid
        _recompute_cell_passable(tx, ty)
        lbl_status.text = "Painted L1 (%d,%d) = %d" % [tx, ty, edit_selected_tid]
    elif edit_tool == "paint_l2":
        current_map["layer2"][ty][tx] = edit_selected_tid
        _recompute_cell_passable(tx, ty)
        lbl_status.text = "Painted L2 (%d,%d) = %d" % [tx, ty, edit_selected_tid]
    elif edit_tool == "erase_l2":
        current_map["layer2"][ty][tx] = -1
        _recompute_cell_passable(tx, ty)
        lbl_status.text = "Erased L2 @ (%d,%d)" % [tx, ty]
    elif edit_tool == "pick":
        var t2 := int(current_map["layer2"][ty][tx])
        if t2 >= 0:
            edit_selected_tid = t2
            edit_picker_source = "global_l2" if t2 < 200 else "primary"
            opt_picker_src.select(1 if t2 < 200 else 0)
        else:
            edit_selected_tid = int(current_map["layer1"][ty][tx])
            edit_picker_source = "primary"
            opt_picker_src.select(0)
        lbl_tile_info.text = "Picked Tile #%d" % edit_selected_tid
        _update_picker_size()
        picker_ctrl.queue_redraw()
    elif edit_tool == "select_ev":
        var evs: Array = current_map.get("events", [])
        for i in range(evs.size()):
            if int(evs[i]["x"]) == tx and int(evs[i]["y"]) == ty:
                edit_target_mode = "event"; edit_event_idx = i; edit_page_idx = 0
                opt_ev_target.select(i + 1)
                dock_tabs.current_tab = 1
                _populate_pages_list()
                lbl_status.text = "Selected Event #%d @ (%d,%d)" % [int(evs[i]["event_id"]), tx, ty]
                break
    queue_redraw()

func _recompute_cell_passable(tx: int, ty: int) -> void:
    var pm: Array = current_map.get("pass_meta", [])
    var gl2_pm: Array = system_data.get("global_l2_pass_meta", [])
    var c1 := int(current_map.get("c1", 200))
    var c2 := int(current_map.get("c2", 200))
    var t1 := int(current_map["layer1"][ty][tx])
    var p1 := int(pm[t1]) if (t1 >= 0 and t1 < pm.size()) else 0
    var t2 := int(current_map["layer2"][ty][tx])
    var pass_val := 1 if (p1 & 0x80) == 0 else 0
    if t2 >= 0:
        var p2 := 0
        if t2 < 200:
            p2 = int(gl2_pm[t2]) if t2 < gl2_pm.size() else 0
        else:
            var m2 := c1 + (t2 - c2)
            p2 = int(pm[m2]) if (m2 >= 0 and m2 < pm.size()) else 0
        pass_val = 1 if (((p2 & 0x40) != 0 and (p2 & 0x80) == 0) or ((p1 & 0x80) == 0 and (p2 & 0x80) == 0)) else 0
    current_map["passable"][ty][tx] = pass_val

func _get_active_edit_pages() -> Array:
    if edit_target_mode == "intro":
        if not current_map.has("intro_event"): current_map["intro_event"] = []
        return current_map["intro_event"]
    var evs: Array = current_map.get("events", [])
    if edit_event_idx >= 0 and edit_event_idx < evs.size():
        return evs[edit_event_idx].get("pages", [])
    return []

func _on_target_selected(idx: int) -> void:
    if idx == 0:
        edit_target_mode = "intro"; edit_event_idx = -1
    else:
        edit_target_mode = "event"; edit_event_idx = idx - 1
    edit_page_idx = 0
    _populate_pages_list()

func _populate_pages_list() -> void:
    page_list.clear()
    var is_ev := (edit_target_mode == "event")
    spin_ev_x.visible = is_ev
    spin_ev_y.visible = is_ev
    if is_ev:
        var evs: Array = current_map.get("events", [])
        if edit_event_idx >= 0 and edit_event_idx < evs.size():
            spin_ev_x.value = int(evs[edit_event_idx]["x"])
            spin_ev_y.value = int(evs[edit_event_idx]["y"])
    var pages := _get_active_edit_pages()
    for i in range(pages.size()):
        var pg: Dictionary = pages[i]
        var csum := "%d conds" % pg.get("conditions", []).size() if not pg.get("conditions", []).is_empty() else "Default"
        page_list.add_item("P%d: %s | %s (%d cmds)" % [i, csum, String(pg.get("sprite_type", "none")), pg.get("commands", []).size()])
    if not pages.is_empty():
        edit_page_idx = clampi(edit_page_idx, 0, pages.size() - 1)
        page_list.select(edit_page_idx)
    _populate_page_fields()

func _reindex_pages(pages: Array) -> void:
    for i in range(pages.size()):
        pages[i]["page_index"] = i

func _move_page(delta: int) -> void:
    var pages := _get_active_edit_pages()
    var ni := edit_page_idx + delta
    if ni < 0 or ni >= pages.size(): return
    var tmp: Dictionary = pages[edit_page_idx]
    pages[edit_page_idx] = pages[ni]
    pages[ni] = tmp
    _reindex_pages(pages)
    edit_page_idx = ni
    _populate_pages_list()
    queue_redraw()

func _add_page() -> void:
    var pages := _get_active_edit_pages()
    pages.append({
        "page_index": pages.size(), "gfx_byte": 0x80, "sprite_type": "none", "sprite_id": 0, "sprite_file": null,
        "move_byte": 0, "trigger_byte": 0x79, "extra_byte": 0, "cond_header": 0, "conditions": [],
        "commands": [{"offset": 0, "op": "MESSAGE", "opcode": 16, "style": 0, "lines": ["New event dialogue."], "text": "New event dialogue."}],
        "dialogues": ["New event dialogue."], "bytecode_hex": ""
    })
    edit_page_idx = pages.size() - 1
    _populate_pages_list()

func _delete_page() -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx >= 0 and edit_page_idx < pages.size():
        pages.remove_at(edit_page_idx)
        _reindex_pages(pages)
        _populate_pages_list()

func _add_new_event() -> void:
    var evs: Array = current_map.get("events", [])
    var max_id := 0
    for ev in evs: max_id = maxi(max_id, int(ev["event_id"]))
    var new_ev := {
        "event_id": max_id + 1, "x": edit_cam.x + 12, "y": edit_cam.y + 8, "is_clone": false, "flags": 0,
        "pages": [{"page_index": 0, "gfx_byte": 0x81, "sprite_type": "builtin_char", "sprite_id": 1, "sprite_file": "char_builtin_01.png", "move_byte": 0, "trigger_byte": 0x79, "extra_byte": 0, "cond_header": 0, "conditions": [], "commands": [], "dialogues": [], "bytecode_hex": ""}]
    }
    evs.append(new_ev)
    _refresh_editor_for_map()
    opt_ev_target.select(evs.size())
    _on_target_selected(evs.size())
    queue_redraw()

func _delete_selected_event() -> void:
    if edit_target_mode != "event": return
    var evs: Array = current_map.get("events", [])
    if edit_event_idx >= 0 and edit_event_idx < evs.size():
        evs.remove_at(edit_event_idx)
        _refresh_editor_for_map()
        queue_redraw()

func _populate_page_fields() -> void:
    cond_list.clear()
    cmd_list.clear()
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var pg: Dictionary = pages[edit_page_idx]
    var st := String(pg.get("sprite_type", "none"))
    for i in range(opt_spr_type.item_count):
        if opt_spr_type.get_item_text(i) == st: opt_spr_type.select(i)
    spin_spr_id.value = int(pg.get("sprite_id", 0))
    var tb := int(pg.get("trigger_byte", 0x79)) & 7
    opt_trig.select(1 if tb == 1 else (2 if tb == 2 else (3 if tb == 4 else 0)))

    for c in pg.get("conditions", []):
        cond_list.add_item(String(c.get("desc", c.get("type", "cond"))))
    var cmds: Array = pg.get("commands", [])
    for i in range(cmds.size()):
        var cm: Dictionary = cmds[i]
        cmd_list.add_item("[%d] %s %s" % [i, String(cm.get("op", "?")), String(cm.get("text", "")).substr(0, 32).replace("\n", " ")])
    if not cmds.is_empty():
        edit_cmd_idx = clampi(edit_cmd_idx, 0, cmds.size() - 1)
        cmd_list.select(edit_cmd_idx)
        _on_cmd_selected(edit_cmd_idx)

func _apply_page_props() -> void:
    if edit_target_mode == "event":
        var evs: Array = current_map.get("events", [])
        if edit_event_idx >= 0 and edit_event_idx < evs.size():
            evs[edit_event_idx]["x"] = int(spin_ev_x.value)
            evs[edit_event_idx]["y"] = int(spin_ev_y.value)
            opt_ev_target.set_item_text(edit_event_idx + 1, "Event #%d @ (%d,%d)" % [int(evs[edit_event_idx]["event_id"]), int(spin_ev_x.value), int(spin_ev_y.value)])
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var pg: Dictionary = pages[edit_page_idx]
    var st := opt_spr_type.get_item_text(opt_spr_type.selected)
    var sid := int(spin_spr_id.value)
    pg["sprite_type"] = st
    pg["sprite_id"] = sid
    if st == "builtin_char": pg["sprite_file"] = "char_builtin_%02X.png" % clampi(sid, 1, 68)
    elif st == "custom_char":
        var names := {0x45:"Tim",0x46:"James",0x47:"Vend",0x48:"740",0x49:"Jim",0x4A:"Colby",0x4B:"Craig",0x4C:"Cart",0x4D:"840"}
        pg["sprite_file"] = "char_custom_%02X_%s.png" % [clampi(sid, 0x45, 0x4D), names.get(clampi(sid, 0x45, 0x4D), "Tim")]
    elif st == "map_object": pg["sprite_file"] = "obj_%02X.png" % clampi(sid, 0, 126)
    else: pg["sprite_file"] = null
    pg["trigger_byte"] = opt_trig.get_selected_id()
    _populate_pages_list()
    queue_redraw()

func _add_condition() -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var pg: Dictionary = pages[edit_page_idx]
    var ct := opt_cond_type.get_item_text(opt_cond_type.selected)
    var val := int(spin_cond_val.value)
    var cond := {"type": ct, "desc": "%s(%d)" % [ct, val]}
    if ct.begins_with("switch"): cond["switch_id"] = val
    elif ct.ends_with("item"): cond["item_id"] = val
    elif ct.begins_with("hero"): cond["hero_id"] = val
    else: cond["amount"] = val
    pg["conditions"].append(cond)
    _populate_pages_list()

func _del_condition() -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var sel := cond_list.get_selected_items()
    if not sel.is_empty():
        pages[edit_page_idx]["conditions"].remove_at(sel[0])
        _populate_pages_list()

func _on_cmd_selected(idx: int) -> void:
    edit_cmd_idx = idx
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var cmds: Array = pages[edit_page_idx].get("commands", [])
    if idx < 0 or idx >= cmds.size(): return
    var cm: Dictionary = cmds[idx]
    var op := String(cm.get("op", "MESSAGE"))
    for i in range(opt_cmd_op.item_count):
        if opt_cmd_op.get_item_text(i) == op: opt_cmd_op.select(i)
    txt_cmd_msg.text = String(cm.get("text", ""))
    spin_arg1.value = int(cm.get("switch_id", cm.get("map_id", cm.get("event_id", cm.get("item_id", cm.get("amount", cm.get("frames", cm.get("bgm_id", cm.get("sfx_id", cm.get("r", 0))))))))))
    spin_arg2.value = int(cm.get("x", cm.get("page_num", cm.get("dir", cm.get("g", cm.get("value", 0))))))
    spin_arg3.value = int(cm.get("y", cm.get("steps", cm.get("b", 0))))

func _move_cmd(delta: int) -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var cmds: Array = pages[edit_page_idx].get("commands", [])
    var ni := edit_cmd_idx + delta
    if edit_cmd_idx < 0 or ni < 0 or ni >= cmds.size(): return
    var tmp: Dictionary = cmds[edit_cmd_idx]
    cmds[edit_cmd_idx] = cmds[ni]
    cmds[ni] = tmp
    edit_cmd_idx = ni
    _populate_page_fields()

func _add_cmd() -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var cmds: Array = pages[edit_page_idx].get("commands", [])
    cmds.append({"op": "MESSAGE", "text": "New command.", "lines": ["New command."]})
    edit_cmd_idx = cmds.size() - 1
    _populate_page_fields()

func _del_cmd() -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var cmds: Array = pages[edit_page_idx].get("commands", [])
    if edit_cmd_idx >= 0 and edit_cmd_idx < cmds.size():
        cmds.remove_at(edit_cmd_idx)
        _populate_page_fields()

func _apply_cmd_edit() -> void:
    var pages := _get_active_edit_pages()
    if edit_page_idx < 0 or edit_page_idx >= pages.size(): return
    var cmds: Array = pages[edit_page_idx].get("commands", [])
    if edit_cmd_idx < 0 or edit_cmd_idx >= cmds.size(): return
    var op := opt_cmd_op.get_item_text(opt_cmd_op.selected)
    var a1 := int(spin_arg1.value); var a2 := int(spin_arg2.value); var a3 := int(spin_arg3.value)
    var nc: Dictionary = {"op": op}
    if op == "MESSAGE":
        nc["text"] = txt_cmd_msg.text; nc["lines"] = txt_cmd_msg.text.split("\n")
    elif op == "SET_SWITCH": nc["switch_id"] = a1; nc["value"] = 1
    elif op == "CLEAR_SWITCH": nc["switch_id"] = a1; nc["value"] = 0
    elif op == "TELEPORT": nc["map_id"] = a1; nc["x"] = a2; nc["y"] = a3; nc["dir"] = 2
    elif op == "CALL_EVENT": nc["event_id"] = a1; nc["page_num"] = maxi(1, a2)
    elif op == "GIVE_ITEM" or op == "TAKE_ITEM": nc["item_id"] = a1
    elif op == "CHANGE_GOLD": nc["amount"] = a1
    elif op == "STEP_HERO": nc["dir"] = a2 % 4; nc["steps"] = maxi(1, a3)
    elif op == "SET_HERO_FACING": nc["facing"] = a1 % 4
    elif op == "MOVE_PARTY_TO": nc["x"] = a2; nc["y"] = a3
    elif op == "SET_SCREEN_TINT" or op == "FADE_SCREEN_TINT": nc["r"] = a1; nc["g"] = a2; nc["b"] = a3
    elif op == "WAIT": nc["frames"] = a1
    elif op == "PLAY_BGM": nc["bgm_id"] = a1
    elif op == "PLAY_SFX": nc["sfx_id"] = a1
    elif op == "BATTLE": nc["monster_ids"] = [maxi(1, a1)]; nc["bg_id"] = maxi(1, a2)
    cmds[edit_cmd_idx] = nc
    _populate_page_fields()

func _save_current_map_json() -> void:
    if not map_file_by_id.has(current_map_id): return
    var path := "res://data/maps/" + map_file_by_id[current_map_id]
    var f := FileAccess.open(path, FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify(current_map, "  "))
        lbl_status.text = "Saved " + path
    else:
        lbl_status.text = "Failed to save " + path
