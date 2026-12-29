"""Pure static-analysis pass for semantic flag scopes and named GDScript constants."""

from __future__ import annotations

import re
from collections import Counter
from typing import Any, Dict, List, Optional, Set, Tuple

MAX_RANGE_EXPAND = 1024

GDSCRIPT_RESERVED_KEYWORDS: Set[str] = {
    "IF",
    "ELIF",
    "ELSE",
    "FOR",
    "WHILE",
    "MATCH",
    "BREAK",
    "CONTINUE",
    "PASS",
    "RETURN",
    "CLASS",
    "CLASS_NAME",
    "EXTENDS",
    "IS",
    "IN",
    "AS",
    "SELF",
    "SUPER",
    "SIGNAL",
    "FUNC",
    "STATIC",
    "CONST",
    "ENUM",
    "VAR",
    "BREAKPOINT",
    "PRELOAD",
    "AWAIT",
    "YIELD",
    "ASSERT",
    "VOID",
    "PI",
    "TAU",
    "INF",
    "NAN",
    "TRUE",
    "FALSE",
    "NULL",
    "AND",
    "OR",
    "NOT",
    "WHEN",
    "TRAIT",
    "NAMESPACE",
    "NEW",
    "OBJECT",
    "REFCOUNTED",
}

CONSTANT_GROUP_ORDER: Tuple[str, ...] = (
    "Items",
    "Heroes",
    "Monsters",
    "Magics",
    "Classes",
    "Maps",
    "FieldMaps",
    "Flags",
    "TreasureFlags",
)

_NON_ALNUM_RE = re.compile(r"[^A-Za-z0-9]+")


def sanitize_const_name(raw_name: str, fallback_prefix: str, item_id: int) -> str:
    """Convert an arbitrary label into a valid UPPER_SNAKE_CASE GDScript constant name."""
    prefix = _NON_ALNUM_RE.sub("_", str(fallback_prefix)).strip("_").upper() or "ID"
    ascii_text = "".join(ch if ord(ch) < 128 else " " for ch in str(raw_name or ""))
    cleaned = _NON_ALNUM_RE.sub("_", ascii_text).strip("_").upper()
    if not cleaned:
        return f"{prefix}_{item_id}"
    if cleaned[0].isdigit():
        cleaned = f"{prefix}_{cleaned}"
    if cleaned in GDSCRIPT_RESERVED_KEYWORDS:
        cleaned = f"{cleaned}_{item_id}"
    return cleaned


def build_constant_table(
    entries: List[Tuple[int, str]],
    fallback_prefix: str,
) -> Tuple[List[Tuple[str, int]], Dict[int, str]]:
    """Build deterministic collision-free (CONST_NAME, id) pairs and id->name map."""
    deduped: Dict[int, str] = {}
    for raw_id, raw_name in entries:
        entry_id = int(raw_id)
        name_str = str(raw_name or "")
        if entry_id not in deduped or (not deduped[entry_id] and name_str):
            deduped[entry_id] = name_str

    sorted_items = sorted(deduped.items(), key=lambda kv: kv[0])
    base_names: Dict[int, str] = {
        entry_id: sanitize_const_name(name_str, fallback_prefix, entry_id)
        for entry_id, name_str in sorted_items
    }
    counts = Counter(base_names.values())

    used_names: Set[str] = set()
    pairs: List[Tuple[str, int]] = []
    id_to_name: Dict[int, str] = {}

    for entry_id, _name_str in sorted_items:
        base = base_names[entry_id]
        candidate = f"{base}_{entry_id}" if counts[base] > 1 else base
        if candidate in used_names:
            candidate = f"{base}_{entry_id}"
        suffix = 2
        while candidate in used_names:
            candidate = f"{base}_{entry_id}_{suffix}"
            suffix += 1
        used_names.add(candidate)
        pairs.append((candidate, entry_id))
        id_to_name[entry_id] = candidate

    return pairs, id_to_name


def _normalize_maps(maps_payloads: Any) -> List[Tuple[int, Dict[str, Any]]]:
    """Normalize dict or list map payloads into sorted (map_id, map_data) pairs."""
    items: List[Tuple[int, Dict[str, Any]]] = []
    if isinstance(maps_payloads, dict):
        for raw_mid, map_data in maps_payloads.items():
            if not isinstance(map_data, dict):
                continue
            mid = int(map_data.get("map_id", raw_mid))
            items.append((mid, map_data))
    elif isinstance(maps_payloads, list):
        for map_data in maps_payloads:
            if not isinstance(map_data, dict):
                continue
            mid = int(map_data.get("map_id", 0))
            items.append((mid, map_data))
    items.sort(key=lambda kv: kv[0])
    return items


def _expand_switch_range(start_id: int, end_id: int) -> List[int]:
    """Expand a switch range deterministically with a safety cap."""
    s_id = int(start_id)
    e_id = int(end_id)
    if s_id > 0 and e_id >= s_id and (e_id - s_id) <= MAX_RANGE_EXPAND:
        return list(range(s_id, e_id + 1))
    out: List[int] = []
    if s_id > 0:
        out.append(s_id)
    if e_id > 0 and e_id != s_id:
        out.append(e_id)
    return out


def _ref_sort_key(ref: Dict[str, Any]) -> Tuple[Any, ...]:
    return (
        str(ref.get("source", "")),
        int(ref.get("map_id", -1)),
        int(ref.get("event_index", -1)),
        int(ref.get("page_index", -1)),
        str(ref.get("access", "")),
        str(ref.get("op", ref.get("condition", ""))),
        int(ref.get("field_id", -1)),
        int(ref.get("class_id", -1)),
        int(ref.get("town_idx", -1)),
        int(ref.get("path_idx", -1)),
    )


def _format_description(
    refs: List[Dict[str, Any]],
    related_items: Set[str],
    maps_by_id: Dict[int, str],
) -> str:
    """Build a concise deterministic context summary for a flag."""
    writers: List[str] = []
    readers: List[str] = []
    seen_w: Set[str] = set()
    seen_r: Set[str] = set()

    for ref in refs:
        src = str(ref.get("source", ""))
        access = str(ref.get("access", "read"))
        if src in ("event_condition", "event_command"):
            mid = int(ref.get("map_id", -1))
            eid = int(ref.get("event_id", -1))
            mname = maps_by_id.get(mid, f"Map {mid}")
            label = f"Map {mid:02d} ({mname}) ev {eid:03d}"
            op_name = str(ref.get("op", ""))
            if op_name in ("SET_SWITCH_RANGE", "CLEAR_SWITCH_RANGE"):
                label = f"{label} [{op_name}]"
        elif src in ("intro_condition", "intro_command"):
            mid = int(ref.get("map_id", -1))
            mname = maps_by_id.get(mid, f"Map {mid}")
            label = f"Map {mid:02d} ({mname}) intro"
        elif src == "class_req":
            cid = int(ref.get("class_id", -1))
            cname = str(ref.get("class_name", "") or f"Class {cid}")
            label = f"Class {cname} (#{cid})"
        elif src == "field_town":
            fid = int(ref.get("field_id", -1))
            fname = str(ref.get("field_name", "") or f"Field {fid}")
            tname = str(ref.get("town_name", "") or f"Town {ref.get('town_idx', 0)}")
            label = f"Field {fname} town {tname}"
        elif src in ("field_path_appear", "field_path_move"):
            fid = int(ref.get("field_id", -1))
            fname = str(ref.get("field_name", "") or f"Field {fid}")
            pidx = int(ref.get("path_idx", 0))
            role = "appear" if src == "field_path_appear" else "move"
            label = f"Field {fname} path {pidx} ({role})"
        else:
            label = src or "unknown"

        if access == "write":
            if label not in seen_w:
                seen_w.add(label)
                writers.append(label)
        else:
            if label not in seen_r:
                seen_r.add(label)
                readers.append(label)

    parts: List[str] = []
    if writers:
        parts.append("Written by: " + ", ".join(writers[:6]) + (" (+more)" if len(writers) > 6 else ""))
    if readers:
        parts.append("Read by: " + ", ".join(readers[:6]) + (" (+more)" if len(readers) > 6 else ""))
    if related_items:
        sorted_items = sorted(related_items)
        parts.append("Related items: " + ", ".join(sorted_items[:5]) + (" (+more)" if len(sorted_items) > 5 else ""))
    return "; ".join(parts)


def analyze_semantics(
    system_json: Dict[str, Any],
    maps_payloads: Any,
) -> Dict[str, Any]:
    """Statically analyze switches across all 4 sources and emit named GDScript constants."""
    norm_maps = _normalize_maps(maps_payloads)

    items_by_id: Dict[int, str] = {
        int(rec["id"]): str(rec.get("name", ""))
        for rec in system_json.get("items", [])
        if isinstance(rec, dict) and "id" in rec
    }
    classes_by_id: Dict[int, str] = {
        int(rec["id"]): str(rec.get("name", ""))
        for rec in system_json.get("classes", [])
        if isinstance(rec, dict) and "id" in rec
    }
    maps_by_id: Dict[int, str] = {}
    for entry in system_json.get("map_directory", []):
        if isinstance(entry, dict) and "map_id" in entry:
            maps_by_id[int(entry["map_id"])] = str(entry.get("name", ""))
    for mid, map_data in norm_maps:
        if mid not in maps_by_id or not maps_by_id[mid]:
            maps_by_id[mid] = str(map_data.get("name", f"Map_{mid:02d}"))

    # Track per-(namespace, switch_id) metadata
    refs_by_flag: Dict[Tuple[str, int], List[Dict[str, Any]]] = {}
    items_by_flag: Dict[Tuple[str, int], Set[str]] = {}
    # Track event-scoped multi-switch ranges: (map_id, ev_idx, start_id, end_id)
    event_ranges: List[Tuple[int, int, int, int]] = []
    # Track switch-id -> set of distinct non-event-local owners for cross-event range detection
    switch_owners: Dict[int, Set[Tuple[str, int, int]]] = {}

    def _add_ref(ns: str, sid: int, ref: Dict[str, Any], item_names: Optional[Set[str]] = None) -> None:
        if sid <= 0:
            return
        key = (ns, sid)
        sorted_ref = {k: ref[k] for k in sorted(ref.keys())}
        refs_by_flag.setdefault(key, []).append(sorted_ref)
        if item_names:
            items_by_flag.setdefault(key, set()).update(item_names)
        if ns == "switch":
            src = str(ref.get("source", ""))
            if src in ("event_condition", "event_command"):
                owner = ("event", int(ref.get("map_id", -1)), int(ref.get("event_index", -1)))
            elif src in ("intro_condition", "intro_command"):
                owner = ("intro", int(ref.get("map_id", -1)), -1)
            elif src == "class_req":
                owner = ("class", int(ref.get("class_id", -1)), -1)
            else:
                owner = ("field", int(ref.get("field_id", -1)), -1)
            switch_owners.setdefault(sid, set()).add(owner)

    def _collect_page_item_names(pages: List[Dict[str, Any]]) -> Set[str]:
        found: Set[str] = set()
        for pg in pages:
            if not isinstance(pg, dict):
                continue
            req_iid = int(pg.get("required_item_id", 0) or 0)
            if req_iid > 0:
                found.add(items_by_id.get(req_iid) or f"Item#{req_iid}")
            for cond in pg.get("conditions", []):
                if not isinstance(cond, dict):
                    continue
                ctype = str(cond.get("type", ""))
                if ctype in ("has_item", "not_has_item"):
                    ciid = int(cond.get("item_id", 0) or 0)
                    if ciid > 0:
                        found.add(items_by_id.get(ciid) or f"Item#{ciid}")
            for cmd in pg.get("commands", []):
                if not isinstance(cmd, dict):
                    continue
                op = str(cmd.get("op", ""))
                if op in ("GIVE_ITEM", "TAKE_ITEM"):
                    ciid = int(cmd.get("item_id", 0) or 0)
                    if ciid > 0:
                        found.add(items_by_id.get(ciid) or f"Item#{ciid}")
        return found

    # Source 1 & 2: Maps (intro pages and placed events)
    for mid, map_data in norm_maps:
        intro_pages = map_data.get("intro_event")
        if not isinstance(intro_pages, list):
            intro_pages = map_data.get("intro_pages", [])
        if not isinstance(intro_pages, list):
            intro_pages = []
        intro_items = _collect_page_item_names(intro_pages)
        for pg in intro_pages:
            if not isinstance(pg, dict):
                continue
            pidx = int(pg.get("page_index", 0))
            for cond in pg.get("conditions", []):
                if not isinstance(cond, dict):
                    continue
                ctype = str(cond.get("type", ""))
                if ctype in ("switch_on", "switch_off", "switch"):
                    sid = int(cond.get("switch_id", cond.get("id", 0)) or 0)
                    _add_ref(
                        "switch",
                        sid,
                        {
                            "access": "read",
                            "condition": ctype,
                            "map_id": mid,
                            "page_index": pidx,
                            "source": "intro_condition",
                        },
                        intro_items,
                    )
            for cmd in pg.get("commands", []):
                if not isinstance(cmd, dict):
                    continue
                op = str(cmd.get("op", ""))
                if op in ("SET_SWITCH", "CLEAR_SWITCH"):
                    sid = int(cmd.get("switch_id", 0) or 0)
                    _add_ref(
                        "switch",
                        sid,
                        {
                            "access": "write",
                            "map_id": mid,
                            "op": op,
                            "page_index": pidx,
                            "source": "intro_command",
                        },
                        intro_items,
                    )
                elif op in ("SET_SWITCH_RANGE", "CLEAR_SWITCH_RANGE"):
                    start_id = int(cmd.get("start_id", 0) or 0)
                    end_id = int(cmd.get("end_id", 0) or 0)
                    for sid in _expand_switch_range(start_id, end_id):
                        _add_ref(
                            "switch",
                            sid,
                            {
                                "access": "write",
                                "end_id": end_id,
                                "map_id": mid,
                                "op": op,
                                "page_index": pidx,
                                "source": "intro_command",
                                "start_id": start_id,
                            },
                            intro_items,
                        )

        for ev_idx, ev in enumerate(map_data.get("events", [])):
            if not isinstance(ev, dict):
                continue
            eid = int(ev.get("event_id", ev_idx))
            is_treasure = bool(ev.get("is_treasure", False))
            ev_pages = ev.get("pages", [])
            if not isinstance(ev_pages, list):
                ev_pages = []
            ev_items = _collect_page_item_names(ev_pages)

            for pg in ev_pages:
                if not isinstance(pg, dict):
                    continue
                pidx = int(pg.get("page_index", 0))
                for cond in pg.get("conditions", []):
                    if not isinstance(cond, dict):
                        continue
                    ctype = str(cond.get("type", ""))
                    if ctype in ("switch_on", "switch_off", "switch", "treasure_switch"):
                        sid = int(cond.get("switch_id", cond.get("id", 0)) or 0)
                        ns = "treasure" if (is_treasure or ctype == "treasure_switch") else "switch"
                        _add_ref(
                            ns,
                            sid,
                            {
                                "access": "read",
                                "condition": ctype,
                                "event_id": eid,
                                "event_index": ev_idx,
                                "map_id": mid,
                                "page_index": pidx,
                                "source": "event_condition",
                            },
                            ev_items,
                        )
                for cmd in pg.get("commands", []):
                    if not isinstance(cmd, dict):
                        continue
                    op = str(cmd.get("op", ""))
                    if op in ("SET_SWITCH", "CLEAR_SWITCH"):
                        sid = int(cmd.get("switch_id", 0) or 0)
                        _add_ref(
                            "switch",
                            sid,
                            {
                                "access": "write",
                                "event_id": eid,
                                "event_index": ev_idx,
                                "map_id": mid,
                                "op": op,
                                "page_index": pidx,
                                "source": "event_command",
                            },
                            ev_items,
                        )
                    elif op in ("SET_SWITCH_RANGE", "CLEAR_SWITCH_RANGE"):
                        start_id = int(cmd.get("start_id", 0) or 0)
                        end_id = int(cmd.get("end_id", 0) or 0)
                        expanded = _expand_switch_range(start_id, end_id)
                        if len(expanded) > 1:
                            event_ranges.append((mid, ev_idx, start_id, end_id))
                        for sid in expanded:
                            _add_ref(
                                "switch",
                                sid,
                                {
                                    "access": "write",
                                    "end_id": end_id,
                                    "event_id": eid,
                                    "event_index": ev_idx,
                                    "map_id": mid,
                                    "op": op,
                                    "page_index": pidx,
                                    "source": "event_command",
                                    "start_id": start_id,
                                },
                                ev_items,
                            )

    # Source 3: Classes req_switch_id
    for cls in system_json.get("classes", []):
        if not isinstance(cls, dict):
            continue
        req_sw = int(cls.get("req_switch_id", 0) or 0)
        if req_sw <= 0:
            continue
        cid = int(cls.get("id", 0))
        cname = str(cls.get("name", "") or classes_by_id.get(cid, ""))
        _add_ref(
            "switch",
            req_sw,
            {
                "access": "read",
                "class_id": cid,
                "class_name": cname,
                "source": "class_req",
            },
        )

    # Source 4: Field maps towns and paths
    for fm in system_json.get("field_maps", []):
        if not isinstance(fm, dict):
            continue
        fid = int(fm.get("field_id", 0))
        fname = str(fm.get("name", "") or f"Field_{fid}")
        for t_i, town in enumerate(fm.get("towns", [])):
            if not isinstance(town, dict):
                continue
            asw = int(town.get("appear_switch", 0) or 0)
            if asw > 0:
                tidx = int(town.get("town_idx", t_i))
                tname = str(town.get("name", "") or f"Town_{tidx}")
                _add_ref(
                    "switch",
                    asw,
                    {
                        "access": "read",
                        "field_id": fid,
                        "field_name": fname,
                        "source": "field_town",
                        "town_idx": tidx,
                        "town_name": tname,
                    },
                )
        for p_i, path_entry in enumerate(fm.get("paths", [])):
            if not isinstance(path_entry, dict):
                continue
            sw_app = int(path_entry.get("appear_switch", 0) or 0)
            if sw_app > 0:
                _add_ref(
                    "switch",
                    sw_app,
                    {
                        "access": "read",
                        "field_id": fid,
                        "field_name": fname,
                        "path_idx": p_i,
                        "source": "field_path_appear",
                    },
                )
            sw_mov = int(path_entry.get("move_switch", 0) or 0)
            if sw_mov > 0:
                _add_ref(
                    "switch",
                    sw_mov,
                    {
                        "access": "read",
                        "field_id": fid,
                        "field_name": fname,
                        "path_idx": p_i,
                        "source": "field_path_move",
                    },
                )

    # Detect switches touched by cross-event switch ranges
    cross_event_range_switches: Set[int] = set()
    for rng_mid, rng_ev_idx, start_id, end_id in event_ranges:
        expanded = _expand_switch_range(start_id, end_id)
        range_owner = ("event", rng_mid, rng_ev_idx)
        touches_outside = False
        for sid in expanded:
            owners = switch_owners.get(sid, set())
            if any(o != range_owner for o in owners):
                touches_outside = True
                break
        if touches_outside:
            cross_event_range_switches.update(expanded)

    # Classify scopes and assign deterministic globally-unique keys
    ordered_keys = sorted(
        refs_by_flag.keys(),
        key=lambda item: (0 if item[0] == "switch" else 1, item[1]),
    )
    used_flag_keys: Set[str] = set()
    flags_list: List[Dict[str, Any]] = []
    switch_key_entries: List[Tuple[int, str]] = []
    treasure_key_entries: List[Tuple[int, str]] = []

    for ns, fid in ordered_keys:
        refs = sorted(refs_by_flag[(ns, fid)], key=_ref_sort_key)
        map_ids: Set[int] = set()
        placed_events: Set[Tuple[int, int]] = set()
        event_ids_by_pair: Dict[Tuple[int, int], int] = {}
        has_intro = False
        has_class = False
        has_field = False

        for ref in refs:
            src = str(ref.get("source", ""))
            if src in ("event_condition", "event_command"):
                mid = int(ref.get("map_id", -1))
                ev_idx = int(ref.get("event_index", -1))
                eid = int(ref.get("event_id", ev_idx))
                map_ids.add(mid)
                placed_events.add((mid, ev_idx))
                event_ids_by_pair[(mid, ev_idx)] = eid
            elif src in ("intro_condition", "intro_command"):
                map_ids.add(int(ref.get("map_id", -1)))
                has_intro = True
            elif src == "class_req":
                has_class = True
            elif src in ("field_town", "field_path_appear", "field_path_move"):
                has_field = True

        if ns == "treasure":
            scope = "treasure"
            if len(map_ids) == 1:
                owner_map_id = next(iter(map_ids))
                if len(placed_events) == 1:
                    owner_pair = next(iter(placed_events))
                    owner_event_id = event_ids_by_pair[owner_pair]
                else:
                    owner_event_id = -1
            else:
                owner_map_id = -1
                owner_event_id = -1
        else:
            if has_class or has_field or len(map_ids) > 1:
                scope = "global"
                owner_map_id = -1
                owner_event_id = -1
            elif (
                len(map_ids) == 1
                and len(placed_events) == 1
                and not has_intro
                and fid not in cross_event_range_switches
            ):
                scope = "event_local"
                owner_map_id = next(iter(map_ids))
                owner_pair = next(iter(placed_events))
                owner_event_id = event_ids_by_pair[owner_pair]
            else:
                scope = "map_local"
                owner_map_id = next(iter(map_ids)) if map_ids else -1
                owner_event_id = -1

        if scope == "treasure":
            if owner_map_id > 0 and owner_event_id >= 0:
                candidate = f"map_{owner_map_id:02d}.ev_{owner_event_id:03d}.opened"
            elif owner_map_id > 0:
                candidate = f"map_{owner_map_id:02d}.tr_{fid:03d}"
            else:
                candidate = f"treasure.tr_{fid:03d}"
        elif scope == "event_local":
            candidate = f"map_{owner_map_id:02d}.ev_{owner_event_id:03d}.sw_{fid:03d}"
        elif scope == "map_local":
            candidate = f"map_{owner_map_id:02d}.sw_{fid:03d}"
        else:
            candidate = f"global.sw_{fid:03d}"

        if candidate in used_flag_keys:
            tag = "tr" if ns == "treasure" else "sw"
            candidate = f"{candidate}_{tag}_{fid:03d}"
        suffix = 2
        while candidate in used_flag_keys:
            candidate = f"{candidate}_{suffix}"
            suffix += 1
        used_flag_keys.add(candidate)

        description = _format_description(refs, items_by_flag.get((ns, fid), set()), maps_by_id)
        flags_list.append({
            "id": fid,
            "namespace": ns,
            "key": candidate,
            "scope": scope,
            "owner_map_id": owner_map_id,
            "owner_event_id": owner_event_id,
            "description": description,
            "references": refs,
        })
        if ns == "treasure":
            treasure_key_entries.append((fid, candidate))
        else:
            switch_key_entries.append((fid, candidate))

    # Build named constant tables for all 9 groups
    raw_groups: Dict[str, Tuple[str, List[Tuple[int, str]]]] = {
        "Items": (
            "ITEM",
            [
                (int(r["id"]), str(r.get("name", "")))
                for r in system_json.get("items", [])
                if isinstance(r, dict) and "id" in r
            ],
        ),
        "Heroes": (
            "HERO",
            [
                (int(r["id"]), str(r.get("name", "")))
                for r in system_json.get("heroes", [])
                if isinstance(r, dict) and "id" in r
            ],
        ),
        "Monsters": (
            "MONSTER",
            [
                (int(r["id"]), str(r.get("name", "")))
                for r in system_json.get("monsters", [])
                if isinstance(r, dict) and "id" in r
            ],
        ),
        "Magics": (
            "MAGIC",
            [
                (int(r["id"]), str(r.get("name", "")))
                for r in system_json.get("magics", [])
                if isinstance(r, dict) and "id" in r
            ],
        ),
        "Classes": (
            "CLASS",
            [
                (int(r["id"]), str(r.get("name", "")))
                for r in system_json.get("classes", [])
                if isinstance(r, dict) and "id" in r
            ],
        ),
        "Maps": (
            "MAP",
            sorted(maps_by_id.items(), key=lambda kv: kv[0]),
        ),
        "FieldMaps": (
            "FIELD",
            [
                (int(r["field_id"]), str(r.get("name", "")))
                for r in system_json.get("field_maps", [])
                if isinstance(r, dict) and "field_id" in r
            ],
        ),
        "Flags": ("FLAG", switch_key_entries),
        "TreasureFlags": ("TREASURE", treasure_key_entries),
    }

    constants_dict: Dict[str, List[Tuple[str, int]]] = {}
    id_to_const: Dict[str, Dict[int, str]] = {}
    for group in CONSTANT_GROUP_ORDER:
        prefix, entries = raw_groups[group]
        pairs, id_map = build_constant_table(entries, prefix)
        constants_dict[group] = pairs
        id_to_const[group] = {eid: f"GameIds.{group}.{cname}" for eid, cname in id_map.items()}

    return {
        "flags": flags_list,
        "constants": constants_dict,
        "id_to_const": id_to_const,
    }
