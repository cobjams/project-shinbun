"""Deterministic pattern classifier for PS1 RPG Maker map events."""

from __future__ import annotations

import json
from typing import Any, Dict, List, Optional, Tuple

from converter.mcr_transcoder.text_formatter import (
    format_banner_text,
    format_dialogue_windows,
    format_scrolling_text,
)

SFX_OPS = ("PLAY_SFX", "PLAY_SFX_DEFAULT")
SHOP_OP_TO_MODE: Dict[str, str] = {
    "ITEM_SHOP": "item",
    "SKILL_SHOP": "skill",
    "TRADE_SHOP": "trade",
}
EXIT_BGM_OPS = ("PLAY_BGM", "RESTORE_MAP_BGM", "RECALL_BGM")
TREASURE_ALLOWED_OPS = ("PLAY_SFX", "PLAY_SFX_DEFAULT", "MESSAGE", "GIVE_ITEM", "CHANGE_GOLD", "SET_SWITCH")


def format_message_cmd(cmd: Dict[str, Any]) -> Tuple[int, List[str]]:
    """Format a MESSAGE command into `(style, window_strings)` matching runtime output."""
    style = int(cmd.get("style", 0))
    raw_lines = cmd.get("lines") if isinstance(cmd.get("lines"), list) else str(cmd.get("text", "")).split("\n")
    str_lines = [str(ln) for ln in raw_lines]
    if style == 0:
        return style, format_dialogue_windows(str_lines)
    if style == 3:
        return style, [format_scrolling_text(str_lines)]
    if style == 4:
        return style, [format_banner_text(str_lines)]
    if style in (1, 2):
        clean_lines = [ln.strip() for ln in str_lines if ln.strip()]
        balloon_txt = "\n".join(clean_lines) if clean_lines else str(cmd.get("text", "")).strip()
        return style, [balloon_txt]
    return style, [str(cmd.get("text", ""))]


def _has_unhandled(cmds: List[Dict[str, Any]]) -> bool:
    for cmd in cmds:
        op = str(cmd.get("op", ""))
        if cmd.get("unhandled") or op.startswith("OP_0x"):
            return True
    return False


def strip_trailing_end(cmds: List[Dict[str, Any]]) -> Optional[List[Dict[str, Any]]]:
    """Return commands with trailing END ops removed, or None if unhandled opcodes exist."""
    if _has_unhandled(cmds):
        return None
    out = list(cmds)
    while out and str(out[-1].get("op", "")) == "END":
        out.pop()
    return out


def _compact_conditions(conds: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
    return [{k: v for k, v in c.items() if k != "desc"} for c in conds if isinstance(c, dict)]


def _extract_sfx(cmd: Dict[str, Any]) -> Tuple[int, int]:
    op = str(cmd.get("op", ""))
    sfx_id = int(cmd.get("sfx_id", 0))
    pitch = 10 if op == "PLAY_SFX_DEFAULT" else int(cmd.get("pitch_idx", cmd.get("param", 10)))
    return sfx_id, pitch


def _collect_messages_single_style(cmds: List[Dict[str, Any]]) -> Optional[Tuple[int, List[str]]]:
    if not cmds:
        return 0, []
    chosen_style: Optional[int] = None
    windows: List[str] = []
    for cmd in cmds:
        if str(cmd.get("op", "")) != "MESSAGE":
            return None
        style, formatted = format_message_cmd(cmd)
        if chosen_style is None:
            chosen_style = style
        elif style != chosen_style:
            return None
        windows.extend(formatted)
    return (chosen_style if chosen_style is not None else 0), windows


def _extract_exit_bgm(cmd: Dict[str, Any]) -> Tuple[str, int]:
    op = str(cmd.get("op", ""))
    if op == "PLAY_BGM":
        return "play_bgm", int(cmd.get("bgm_id", 0))
    if op == "RESTORE_MAP_BGM":
        return "restore_map_bgm", 0
    if op == "RECALL_BGM":
        return "recall_bgm", 0
    return "none", 0


def _try_classify_warp_door(ev: Dict[str, Any], pg: Dict[str, Any], cmds: List[Dict[str, Any]]) -> Optional[Dict[str, Any]]:
    if bool(ev.get("is_treasure", False)) or not cmds:
        return None
    if str(cmds[-1].get("op", "")) != "TELEPORT":
        return None
    prefix = cmds[:-1]
    set_sw = 0
    clear_sw = 0
    sfx_id = 0
    sfx_pitch = 10
    stage = 0  # 0: allow SET_SWITCH, 1: allow CLEAR_SWITCH, 2: allow SFX, 3: done
    for cmd in prefix:
        if cmd.get("branch_indices"):
            return None
        op = str(cmd.get("op", ""))
        if op == "SET_SWITCH" and stage < 1:
            sw = int(cmd.get("switch_id", 0))
            if sw <= 0:
                return None
            set_sw = sw
            stage = 1
        elif op == "CLEAR_SWITCH" and stage < 2:
            sw = int(cmd.get("switch_id", 0))
            if sw <= 0 or (set_sw > 0 and sw == set_sw):
                return None
            clear_sw = sw
            stage = 2
        elif op in SFX_OPS and stage < 3:
            sfx_id, sfx_pitch = _extract_sfx(cmd)
            stage = 3
        else:
            return None

    tp = cmds[-1]
    is_field = bool(tp.get("is_field", False))
    transition = int(tp.get("transition", tp.get("dir", 0)))
    props: Dict[str, Any] = {
        "is_field_warp": is_field,
        "target_map_id": 1 if is_field else int(tp.get("map_id", 1)),
        "target_tile": [0, 0] if is_field else [int(tp.get("x", 0)), int(tp.get("y", 0))],
        "field_id": int(tp.get("field_id", 1)) if is_field else 1,
        "town_idx": int(tp.get("town_idx", 0)) if is_field else 0,
        "transition": transition,
        "warp_sfx_id": sfx_id,
        "warp_sfx_pitch": sfx_pitch,
        "set_switch_id": set_sw,
        "clear_switch_id": clear_sw,
        "page_index": int(pg.get("page_index", 0)),
    }
    return {"kind": "warp_door", "props": props}


def _try_classify_treasure_chest(ev: Dict[str, Any]) -> Optional[Dict[str, Any]]:
    if not bool(ev.get("is_treasure", False)):
        return None
    pages = ev.get("pages", [])
    if len(pages) != 2:
        return None
    opened_pg, closed_pg = pages[0], pages[1]
    opened_cmds = strip_trailing_end(opened_pg.get("commands", []))
    closed_cmds = strip_trailing_end(closed_pg.get("commands", []))
    if opened_cmds is None or closed_cmds is None:
        return None
    if len(opened_cmds) != 0:
        return None

    raw_opened_conds = _compact_conditions(opened_pg.get("conditions", []))
    treasure_sw = 0
    extra_conds: List[Dict[str, Any]] = []
    for cond in raw_opened_conds:
        if treasure_sw == 0 and str(cond.get("type", "")) == "switch_on" and int(cond.get("switch_id", 0)) > 0:
            treasure_sw = int(cond["switch_id"])
        else:
            extra_conds.append(cond)
    if treasure_sw <= 0:
        return None

    sfx_count = 0
    sfx_id = 0
    sfx_pitch = 10
    sfx_idx = -1
    msg_cmds: List[Tuple[int, Dict[str, Any]]] = []
    reward_started = False
    reward_item_id = 0
    reward_gold = 0
    set_sw = 0
    has_item = False
    has_gold = False
    has_set_sw = False

    for i, cmd in enumerate(closed_cmds):
        if cmd.get("branch_indices"):
            return None
        op = str(cmd.get("op", ""))
        if op not in TREASURE_ALLOWED_OPS:
            return None
        if op in SFX_OPS:
            if reward_started or sfx_count >= 1:
                return None
            sfx_id, sfx_pitch = _extract_sfx(cmd)
            sfx_count += 1
            sfx_idx = i
        elif op == "MESSAGE":
            if reward_started:
                return None
            msg_cmds.append((i, cmd))
        elif op == "GIVE_ITEM":
            reward_started = True
            iid = int(cmd.get("item_id", 0))
            if has_item or iid <= 0:
                return None
            reward_item_id = iid
            has_item = True
        elif op == "CHANGE_GOLD":
            reward_started = True
            if has_gold:
                return None
            reward_gold = int(cmd.get("amount", 0))
            has_gold = True
        elif op == "SET_SWITCH":
            reward_started = True
            sw = int(cmd.get("switch_id", 0))
            if has_set_sw or sw <= 0:
                return None
            set_sw = sw
            has_set_sw = True

    msg_res = _collect_messages_single_style([c for _, c in msg_cmds])
    if msg_res is None:
        return None
    msg_style, msg_windows = msg_res

    play_sfx_after_message = False
    if sfx_count == 1 and msg_cmds:
        first_msg = msg_cmds[0][0]
        last_msg = msg_cmds[-1][0]
        if sfx_idx > last_msg:
            play_sfx_after_message = True
        elif sfx_idx < first_msg:
            play_sfx_after_message = False
        else:
            return None

    return {
        "kind": "treasure_chest",
        "props": {
            "treasure_switch_id": treasure_sw,
            "opened_extra_conditions": extra_conds,
            "reward_item_id": reward_item_id,
            "reward_gold": reward_gold,
            "set_switch_id": set_sw,
            "open_sfx_id": sfx_id,
            "open_sfx_pitch": sfx_pitch,
            "play_sfx_after_message": play_sfx_after_message,
            "open_messages": msg_windows,
            "open_message_style": msg_style,
            "opened_page": opened_pg,
            "closed_page": closed_pg,
        },
    }


def _try_classify_simple_npc(ev: Dict[str, Any], pg: Dict[str, Any], cmds: List[Dict[str, Any]]) -> Optional[Dict[str, Any]]:
    if bool(ev.get("is_treasure", False)) or not cmds:
        return None
    if any(cmd.get("branch_indices") for cmd in cmds):
        return None
    msg_res = _collect_messages_single_style(cmds)
    if msg_res is None:
        return None
    style, lines = msg_res
    if not lines:
        return None
    return {
        "kind": "simple_npc",
        "props": {
            "dialogue_lines": lines,
            "dialogue_style": style,
            "page_index": int(pg.get("page_index", 0)),
        },
    }


def _parse_bgm_and_messages_wrapper(
    pre_cmds: List[Dict[str, Any]],
    post_cmds: List[Dict[str, Any]],
) -> Optional[Dict[str, Any]]:
    """Parse optional pre/post BGM and single-style message sequences around a Shop or Inn op."""
    pre_bgm_id = -1
    play_bgm_before_greeting = False
    pre_msg_cmds: List[Dict[str, Any]] = []
    if pre_cmds:
        if any(cmd.get("branch_indices") for cmd in pre_cmds):
            return None
        bgm_indices = [i for i, c in enumerate(pre_cmds) if str(c.get("op", "")) == "PLAY_BGM"]
        if len(bgm_indices) > 1:
            return None
        for i, c in enumerate(pre_cmds):
            op = str(c.get("op", ""))
            if op not in ("PLAY_BGM", "MESSAGE"):
                return None
            if op == "MESSAGE":
                pre_msg_cmds.append(c)
        if len(bgm_indices) == 1:
            bidx = bgm_indices[0]
            if bidx == 0:
                play_bgm_before_greeting = True
            elif bidx == len(pre_cmds) - 1:
                play_bgm_before_greeting = False
            else:
                return None
            pre_bgm_id = int(pre_cmds[bidx].get("bgm_id", 0))
    pre_res = _collect_messages_single_style(pre_msg_cmds)
    if pre_res is None:
        return None
    greeting_style, greeting_messages = pre_res

    exit_bgm_mode = "none"
    exit_bgm_id = 0
    post_msg_cmds: List[Dict[str, Any]] = []
    if post_cmds:
        if any(cmd.get("branch_indices") for cmd in post_cmds):
            return None
        idx = 0
        if str(post_cmds[0].get("op", "")) in EXIT_BGM_OPS:
            exit_bgm_mode, exit_bgm_id = _extract_exit_bgm(post_cmds[0])
            idx = 1
        post_msg_cmds = post_cmds[idx:]
        if any(str(c.get("op", "")) != "MESSAGE" for c in post_msg_cmds):
            return None
    post_res = _collect_messages_single_style(post_msg_cmds)
    if post_res is None:
        return None
    farewell_style, farewell_messages = post_res

    return {
        "bgm_id": pre_bgm_id,
        "play_bgm_before_greeting": play_bgm_before_greeting,
        "greeting_messages": greeting_messages,
        "greeting_style": greeting_style,
        "exit_bgm_mode": exit_bgm_mode,
        "exit_bgm_id": exit_bgm_id,
        "farewell_messages": farewell_messages,
        "farewell_style": farewell_style,
    }


def _try_classify_shop(ev: Dict[str, Any], pg: Dict[str, Any], cmds: List[Dict[str, Any]]) -> Optional[Dict[str, Any]]:
    if bool(ev.get("is_treasure", False)) or not cmds:
        return None
    shop_indices = [i for i, c in enumerate(cmds) if str(c.get("op", "")) in SHOP_OP_TO_MODE]
    if len(shop_indices) != 1:
        return None
    sidx = shop_indices[0]
    shop_cmd = cmds[sidx]
    wrapper = _parse_bgm_and_messages_wrapper(cmds[:sidx], cmds[sidx + 1:])
    if wrapper is None:
        return None
    op = str(shop_cmd.get("op", ""))
    mode = SHOP_OP_TO_MODE[op]
    raw_ids = shop_cmd.get("skill_ids", []) if mode == "skill" else shop_cmd.get("item_ids", [])
    stock_ids = [int(x) for x in raw_ids if int(x) > 0]
    props = {
        "shop_mode": mode,
        "stock_ids": stock_ids,
        "shop_bgm_id": wrapper["bgm_id"],
        "play_bgm_before_greeting": wrapper["play_bgm_before_greeting"],
        "greeting_messages": wrapper["greeting_messages"],
        "greeting_style": wrapper["greeting_style"],
        "exit_bgm_mode": wrapper["exit_bgm_mode"],
        "exit_bgm_id": wrapper["exit_bgm_id"],
        "farewell_messages": wrapper["farewell_messages"],
        "farewell_style": wrapper["farewell_style"],
        "page_index": int(pg.get("page_index", 0)),
    }
    return {"kind": "shop", "props": props}


def _try_classify_inn(ev: Dict[str, Any], pg: Dict[str, Any], cmds: List[Dict[str, Any]]) -> Optional[Dict[str, Any]]:
    if bool(ev.get("is_treasure", False)) or not cmds:
        return None
    inn_indices = [i for i, c in enumerate(cmds) if str(c.get("op", "")) == "INN"]
    if len(inn_indices) != 1:
        return None
    iidx = inn_indices[0]
    inn_cmd = cmds[iidx]
    wrapper = _parse_bgm_and_messages_wrapper(cmds[:iidx], cmds[iidx + 1:])
    if wrapper is None:
        return None
    props = {
        "inn_cost": int(inn_cmd.get("cost", 0)),
        "inn_bgm_id": wrapper["bgm_id"],
        "play_bgm_before_greeting": wrapper["play_bgm_before_greeting"],
        "greeting_messages": wrapper["greeting_messages"],
        "greeting_style": wrapper["greeting_style"],
        "exit_bgm_mode": wrapper["exit_bgm_mode"],
        "exit_bgm_id": wrapper["exit_bgm_id"],
        "farewell_messages": wrapper["farewell_messages"],
        "farewell_style": wrapper["farewell_style"],
        "page_index": int(pg.get("page_index", 0)),
    }
    return {"kind": "inn", "props": props}


def _extract_optional_sfx_and_save(cmds: List[Dict[str, Any]]) -> Optional[Tuple[int, int]]:
    sfx_id = 0
    sfx_pitch = 10
    if len(cmds) == 1:
        if str(cmds[0].get("op", "")) != "SAVE_POINT":
            return None
        return sfx_id, sfx_pitch
    if len(cmds) == 2:
        if str(cmds[0].get("op", "")) in SFX_OPS and str(cmds[1].get("op", "")) == "SAVE_POINT":
            return _extract_sfx(cmds[0])
    return None


def _try_classify_save_point(ev: Dict[str, Any], pg: Dict[str, Any], cmds: List[Dict[str, Any]]) -> Optional[Dict[str, Any]]:
    if bool(ev.get("is_treasure", False)) or not cmds:
        return None
    choice_indices = [i for i, c in enumerate(cmds) if str(c.get("op", "")) == "CHOICE_YES_NO"]
    if not choice_indices:
        if any(cmd.get("branch_indices") for cmd in cmds):
            return None
        save_idx = -1
        for i, cmd in enumerate(cmds):
            if str(cmd.get("op", "")) == "SAVE_POINT":
                save_idx = i
                break
        if save_idx < 0:
            return None
        tail = cmds[save_idx:]
        if len(tail) == 1:
            sfx_id, sfx_pitch = 0, 10
            pre = cmds[:save_idx]
        else:
            return None
        if pre and str(pre[-1].get("op", "")) in SFX_OPS:
            sfx_id, sfx_pitch = _extract_sfx(pre[-1])
            pre = pre[:-1]
        msg_res = _collect_messages_single_style(pre)
        if msg_res is None:
            return None
        prompt_style, prompt_messages = msg_res
        return {
            "kind": "save_point",
            "props": {
                "prompt_messages": prompt_messages,
                "prompt_style": prompt_style,
                "confirm_yes_no": False,
                "save_sfx_id": sfx_id,
                "save_sfx_pitch": sfx_pitch,
                "page_index": int(pg.get("page_index", 0)),
            },
        }

    if len(choice_indices) != 1:
        return None
    cidx = choice_indices[0]
    choice_cmd = cmds[cidx]
    bi = choice_cmd.get("branch_indices")
    if not isinstance(bi, list) or len(bi) != 2:
        return None
    yes_start = int(bi[0])
    no_start = int(bi[1])
    if yes_start != cidx + 1 or no_start <= yes_start or no_start > len(cmds):
        return None
    pre = cmds[:cidx]
    if any(cmd.get("branch_indices") for cmd in pre):
        return None
    msg_res = _collect_messages_single_style(pre)
    if msg_res is None:
        return None
    prompt_style, prompt_messages = msg_res

    yes_arm = list(cmds[yes_start:no_start])
    while yes_arm and str(yes_arm[-1].get("op", "")) in ("END", "END_BRANCH"):
        yes_arm.pop()
    if any(cmd.get("branch_indices") for cmd in yes_arm):
        return None
    sfx_res = _extract_optional_sfx_and_save(yes_arm)
    if sfx_res is None:
        return None
    sfx_id, sfx_pitch = sfx_res

    no_arm = list(cmds[no_start:])
    if any(str(c.get("op", "")) not in ("END", "END_BRANCH", "ELSE_BRANCH") for c in no_arm):
        return None

    return {
        "kind": "save_point",
        "props": {
            "prompt_messages": prompt_messages,
            "prompt_style": prompt_style,
            "confirm_yes_no": True,
            "save_sfx_id": sfx_id,
            "save_sfx_pitch": sfx_pitch,
            "page_index": int(pg.get("page_index", 0)),
        },
    }


def classify_event(ev: Dict[str, Any]) -> Dict[str, Any]:
    """Classify one exported event dict into a reusable Godot scene kind or `generic`."""
    treasure_res = _try_classify_treasure_chest(ev)
    if treasure_res is not None:
        return treasure_res

    pages = ev.get("pages", [])
    if len(pages) == 1 and not bool(ev.get("is_treasure", False)):
        pg = pages[0]
        cmds = strip_trailing_end(pg.get("commands", []))
        if cmds is not None:
            for fn in (
                _try_classify_warp_door,
                _try_classify_simple_npc,
                _try_classify_shop,
                _try_classify_inn,
                _try_classify_save_point,
            ):
                res = fn(ev, pg, cmds)
                if res is not None:
                    return res

    return {"kind": "generic", "props": {}}


def _cmds_signature(cmds: List[Dict[str, Any]]) -> str:
    return json.dumps(cmds, sort_keys=True, separators=(",", ":"))


def plan_map_events(map_data: Dict[str, Any]) -> Dict[str, Any]:
    """Classify all events on a map and plan minimal deduplicated script handlers."""
    events = list(map_data.get("events", []))
    classifications: List[Dict[str, Any]] = [classify_event(ev) for ev in events]

    # First assign handlers to non-clone generic events (and clones whose master isn't generic/matching).
    handler_by_ev_pidx: Dict[Tuple[int, int], Tuple[str, str]] = {}  # (ev_idx, pidx) -> (fname, sig)
    event_funcs: List[Tuple[str, List[Dict[str, Any]]]] = []
    seen_funcs = set()
    planned_events: List[Dict[str, Any]] = []

    def _assign_generic_handlers(ev_idx: int, ev: Dict[str, Any], allow_clone_reuse: bool) -> Dict[int, str]:
        eid = int(ev.get("event_id", ev_idx))
        is_clone = bool(ev.get("is_clone", False))
        master_idx = int(ev.get("master_index", -1))
        page_methods: Dict[int, str] = {}
        for pg in ev.get("pages", []):
            pidx = int(pg.get("page_index", 0))
            raw_cmds = list(pg.get("commands", []))
            effective = strip_trailing_end(raw_cmds)
            if effective is not None and len(effective) == 0:
                page_methods[pidx] = ""
                handler_by_ev_pidx[(ev_idx, pidx)] = ("", "")
                continue
            sig = _cmds_signature(raw_cmds)
            if allow_clone_reuse and is_clone and master_idx >= 0:
                master_entry = handler_by_ev_pidx.get((master_idx, pidx))
                if master_entry is not None and master_entry[1] == sig:
                    page_methods[pidx] = master_entry[0]
                    handler_by_ev_pidx[(ev_idx, pidx)] = master_entry
                    continue
            fname = f"run_event_{ev_idx:03d}_id_{eid:03d}_p{pidx}"
            page_methods[pidx] = fname
            handler_by_ev_pidx[(ev_idx, pidx)] = (fname, sig)
            if fname not in seen_funcs:
                seen_funcs.add(fname)
                event_funcs.append((fname, raw_cmds))
        return page_methods

    page_methods_by_ev: Dict[int, Dict[int, str]] = {}
    # Pass 1: non-clones
    for ev_idx, ev in enumerate(events):
        if classifications[ev_idx]["kind"] == "generic" and not bool(ev.get("is_clone", False)):
            page_methods_by_ev[ev_idx] = _assign_generic_handlers(ev_idx, ev, False)
    # Pass 2: clones (can now reuse master's handler even if clone preceded master)
    for ev_idx, ev in enumerate(events):
        if classifications[ev_idx]["kind"] == "generic" and bool(ev.get("is_clone", False)):
            page_methods_by_ev[ev_idx] = _assign_generic_handlers(ev_idx, ev, True)

    for ev_idx, ev in enumerate(events):
        cls = classifications[ev_idx]
        planned_events.append({
            "ev_idx": ev_idx,
            "event": ev,
            "kind": cls["kind"],
            "props": cls["props"],
            "page_methods": page_methods_by_ev.get(ev_idx, {}),
        })

    return {
        "events": planned_events,
        "event_funcs": event_funcs,
    }
