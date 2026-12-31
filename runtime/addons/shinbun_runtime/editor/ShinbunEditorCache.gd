@tool
class_name ShinbunEditorCache
extends RefCounted
## Shared @tool data cache indexing system_database.tres, flag_registry.tres,
## audio/manifest.json (with directory fallback), and assets/sprites/ for Shinbun
## inspector pickers and authoring tools.
## Contains no editor-only class references so it stays headless and runtime safe.

const _SpritePreviewHelper := preload("res://addons/shinbun_runtime/editor/SpritePreviewHelper.gd")
const _ViewportOverlayHelper := preload("res://addons/shinbun_runtime/editor/ViewportOverlayHelper.gd")

const SFX_WAV_TAIL_PAD_SAMPLES: int = 64
const DEFAULT_PITCH_TABLE_SEMITONES: Array[float] = [
	-17.0, -16.0, -14.0, -12.0, -10.0, -9.0, -7.0, -5.0, -4.0, -2.0,
	0.0, 2.0, 3.0, 5.0, 7.0, 8.0, 10.0, 12.0, 14.0, 0.0, 19.0, 0.0, 0.0, 0.0
]

static var _shared: RefCounted = null

var db_path: String = "res://resources/system_database.tres"
var flag_registry_path: String = "res://resources/flag_registry.tres"
var audio_manifest_path: String = "res://audio/manifest.json"
var audio_root_dir: String = "res://audio"
var sprites_dir: String = "res://assets/sprites"
var maps_dir: String = "res://scenes/maps"

var _db_loaded: bool = false
var _currency_term: String = "Gold"
var _maps: Array[Dictionary] = []
var _maps_by_id: Dictionary = {}
var _field_maps: Array[Dictionary] = []
var _field_maps_by_id: Dictionary = {}
var _items_by_id: Dictionary = {}
var _heroes_by_id: Dictionary = {}
var _classes_by_id: Dictionary = {}
var _magics_by_id: Dictionary = {}
var _monsters_by_id: Dictionary = {}

var _flags_loaded: bool = false
var _flags: Array[Dictionary] = []
var _flags_by_key: Dictionary = {}
var _flags_by_switch_id: Dictionary = {}
var _flags_by_treasure_id: Dictionary = {}

var _audio_loaded: bool = false
var _pitch_table: PackedFloat32Array = PackedFloat32Array()
var _sfx_entries: Array[Dictionary] = []
var _sfx_by_id: Dictionary = {}
var _bgm_entries: Array[Dictionary] = []
var _bgm_by_id: Dictionary = {}
var _stream_cache: Dictionary = {}
var _spu_bank_cache: Dictionary = {}

var _sprites_loaded: bool = false
var _sprite_entries_all: Array[Dictionary] = []
var _sprite_entries_primary: Array[Dictionary] = []


func _init(paths: Dictionary = {}) -> void:
	if paths.has("db_path"):
		db_path = String(paths["db_path"])
	if paths.has("flag_registry_path"):
		flag_registry_path = String(paths["flag_registry_path"])
	if paths.has("audio_manifest_path"):
		audio_manifest_path = String(paths["audio_manifest_path"])
	if paths.has("audio_root_dir"):
		audio_root_dir = String(paths["audio_root_dir"])
	if paths.has("sprites_dir"):
		sprites_dir = String(paths["sprites_dir"])
	if paths.has("maps_dir"):
		maps_dir = String(paths["maps_dir"])


static func get_shared() -> RefCounted:
	if _shared == null:
		_shared = new()
	return _shared


static func invalidate_shared() -> void:
	if _shared != null:
		_shared.invalidate()


static func clear_shared() -> void:
	if _shared != null:
		_shared.invalidate()
		_shared = null


func invalidate() -> void:
	_db_loaded = false
	_currency_term = "Gold"
	_maps.clear()
	_maps_by_id.clear()
	_field_maps.clear()
	_field_maps_by_id.clear()
	_items_by_id.clear()
	_heroes_by_id.clear()
	_classes_by_id.clear()
	_magics_by_id.clear()
	_monsters_by_id.clear()

	_flags_loaded = false
	_flags.clear()
	_flags_by_key.clear()
	_flags_by_switch_id.clear()
	_flags_by_treasure_id.clear()

	_audio_loaded = false
	_pitch_table = PackedFloat32Array()
	_sfx_entries.clear()
	_sfx_by_id.clear()
	_bgm_entries.clear()
	_bgm_by_id.clear()
	_stream_cache.clear()
	_spu_bank_cache.clear()

	_sprites_loaded = false
	_sprite_entries_all.clear()
	_sprite_entries_primary.clear()

	_SpritePreviewHelper.clear_cache()
	_ViewportOverlayHelper.clear_cache()


func refresh() -> void:
	invalidate()


static func _join_res_path(base: String, rel: String) -> String:
	var r := rel.strip_edges()
	if r.is_empty():
		return ""
	if r.begins_with("res://") or r.begins_with("user://"):
		return r
	var b := base.trim_suffix("/")
	return b + "/" + r.trim_prefix("/")


static func _file_exists_any(res_path: String) -> bool:
	if res_path.is_empty():
		return false
	return FileAccess.file_exists(res_path) or ResourceLoader.exists(res_path)


static func _read_json_dict(res_path: String) -> Dictionary:
	if res_path.is_empty() or not FileAccess.file_exists(res_path):
		return {}
	var f := FileAccess.open(res_path, FileAccess.READ)
	if f == null:
		return {}
	var txt := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed as Dictionary
	return {}


static func _index_resource_array(raw_arr: Variant, dest: Dictionary) -> void:
	if typeof(raw_arr) != TYPE_ARRAY:
		return
	for raw_item in raw_arr as Array:
		if raw_item == null:
			continue
		if typeof(raw_item) == TYPE_DICTIONARY:
			var d := raw_item as Dictionary
			if d.has("id"):
				dest[int(d["id"])] = d
		elif raw_item is Object:
			var obj := raw_item as Object
			var rid: Variant = obj.get("id")
			if rid != null:
				dest[int(rid)] = {
					"id": int(rid),
					"name": String(obj.get("name")) if obj.get("name") != null else "",
					"resource": obj,
				}


# ---------------------------------------------------------------------------
# Database Index (system_database.tres)
# ---------------------------------------------------------------------------

func _ensure_db_loaded(force_reload: bool = false) -> void:
	if _db_loaded and not force_reload:
		return
	_db_loaded = true
	_currency_term = "Gold"
	_maps.clear()
	_maps_by_id.clear()
	_field_maps.clear()
	_field_maps_by_id.clear()
	_items_by_id.clear()
	_heroes_by_id.clear()
	_classes_by_id.clear()
	_magics_by_id.clear()
	_monsters_by_id.clear()

	if db_path.is_empty() or not ResourceLoader.exists(db_path):
		return
	var mode := ResourceLoader.CACHE_MODE_IGNORE if force_reload else ResourceLoader.CACHE_MODE_REUSE
	var db := ResourceLoader.load(db_path, "", mode)
	if db == null:
		return

	var terms: Variant = db.get("terminology")
	if typeof(terms) == TYPE_DICTIONARY and (terms as Dictionary).has("currency"):
		var cur := String((terms as Dictionary)["currency"]).strip_edges()
		if not cur.is_empty():
			_currency_term = cur

	_index_resource_array(db.get("items"), _items_by_id)
	_index_resource_array(db.get("heroes"), _heroes_by_id)
	_index_resource_array(db.get("classes"), _classes_by_id)
	_index_resource_array(db.get("magics"), _magics_by_id)
	_index_resource_array(db.get("monsters"), _monsters_by_id)

	var raw_maps: Variant = db.get("map_directory")
	if typeof(raw_maps) == TYPE_ARRAY:
		for raw_m in raw_maps as Array:
			if typeof(raw_m) != TYPE_DICTIONARY:
				continue
			var md := raw_m as Dictionary
			if not md.has("map_id"):
				continue
			var mid := int(md["map_id"])
			var mname := String(md.get("name", "")).strip_edges()
			var spath := String(md.get("scene_path", "")).strip_edges()
			if spath.is_empty():
				spath = _ViewportOverlayHelper.find_map_scene_path_fallback(mid, maps_dir)
			var disp := ("#%02d — %s" % [mid, mname]) if not mname.is_empty() else ("#%02d" % mid)
			var entry := {
				"map_id": mid,
				"name": mname,
				"width": int(md.get("width", 0)),
				"height": int(md.get("height", 0)),
				"scene_path": spath,
				"display_label": disp,
			}
			_maps.append(entry)
			_maps_by_id[mid] = entry

	_maps.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["map_id"]) < int(b["map_id"])
	)

	var raw_fields: Variant = db.get("field_maps")
	if typeof(raw_fields) == TYPE_ARRAY:
		for raw_f in raw_fields as Array:
			if typeof(raw_f) != TYPE_DICTIONARY:
				continue
			var fd := raw_f as Dictionary
			if not fd.has("field_id"):
				continue
			var fid := int(fd["field_id"])
			var fname := String(fd.get("name", "")).strip_edges()
			var towns_v: Variant = fd.get("towns", [])
			var towns: Array = (towns_v as Array) if typeof(towns_v) == TYPE_ARRAY else []
			var disp_f := ("#%02d — %s" % [fid, fname]) if not fname.is_empty() else ("#%02d" % fid)
			var fentry := {
				"field_id": fid,
				"name": fname,
				"towns": towns,
				"display_label": disp_f,
			}
			_field_maps.append(fentry)
			_field_maps_by_id[fid] = fentry

	_field_maps.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["field_id"]) < int(b["field_id"])
	)


func get_maps(force_reload: bool = false) -> Array[Dictionary]:
	_ensure_db_loaded(force_reload)
	return _maps


func get_map_by_id(map_id: int) -> Dictionary:
	_ensure_db_loaded(false)
	if _maps_by_id.has(map_id):
		return _maps_by_id[map_id] as Dictionary
	var fallback_path := _ViewportOverlayHelper.find_map_scene_path_fallback(map_id, maps_dir)
	if not fallback_path.is_empty():
		return {
			"map_id": map_id,
			"name": "",
			"width": 0,
			"height": 0,
			"scene_path": fallback_path,
			"display_label": "#%02d" % map_id,
		}
	return {}


func get_field_maps(force_reload: bool = false) -> Array[Dictionary]:
	_ensure_db_loaded(force_reload)
	return _field_maps


func get_field_map_by_id(field_id: int) -> Dictionary:
	_ensure_db_loaded(false)
	if _field_maps_by_id.has(field_id):
		return _field_maps_by_id[field_id] as Dictionary
	return {}


func get_items(force_reload: bool = false) -> Dictionary:
	_ensure_db_loaded(force_reload)
	return _items_by_id


func get_heroes(force_reload: bool = false) -> Dictionary:
	_ensure_db_loaded(force_reload)
	return _heroes_by_id


func get_classes(force_reload: bool = false) -> Dictionary:
	_ensure_db_loaded(force_reload)
	return _classes_by_id


func get_magics(force_reload: bool = false) -> Dictionary:
	_ensure_db_loaded(force_reload)
	return _magics_by_id


func get_monsters(force_reload: bool = false) -> Dictionary:
	_ensure_db_loaded(force_reload)
	return _monsters_by_id


func get_currency_term(force_reload: bool = false) -> String:
	_ensure_db_loaded(force_reload)
	return _currency_term


# ---------------------------------------------------------------------------
# Flag Registry Index (flag_registry.tres)
# ---------------------------------------------------------------------------

func _ensure_flags_loaded(force_reload: bool = false) -> void:
	if _flags_loaded and not force_reload:
		return
	_flags_loaded = true
	_flags.clear()
	_flags_by_key.clear()
	_flags_by_switch_id.clear()
	_flags_by_treasure_id.clear()

	if flag_registry_path.is_empty() or not ResourceLoader.exists(flag_registry_path):
		return
	var mode := ResourceLoader.CACHE_MODE_IGNORE if force_reload else ResourceLoader.CACHE_MODE_REUSE
	var freg := ResourceLoader.load(flag_registry_path, "", mode)
	if freg == null:
		return
	var raw_flags: Variant = freg.get("flags")
	if typeof(raw_flags) != TYPE_ARRAY:
		return

	for raw_def in raw_flags as Array:
		if raw_def == null or not (raw_def is Object):
			continue
		var def := raw_def as Object
		var fid := int(def.get("id")) if def.get("id") != null else -1
		var fkey := String(def.get("key")) if def.get("key") != null else ""
		var fns := String(def.get("flag_namespace")) if def.get("flag_namespace") != null else "switch"
		var fscope := String(def.get("scope")) if def.get("scope") != null else "global"
		var owner_map := int(def.get("owner_map_id")) if def.get("owner_map_id") != null else -1
		var owner_ev := int(def.get("owner_event_id")) if def.get("owner_event_id") != null else -1
		var desc := String(def.get("description")) if def.get("description") != null else ""
		var raw_refs: Variant = def.get("references")
		var refs: Array = (raw_refs as Array).duplicate() if typeof(raw_refs) == TYPE_ARRAY else []
		var entry := {
			"id": fid,
			"key": fkey,
			"flag_namespace": fns,
			"scope": fscope,
			"owner_map_id": owner_map,
			"owner_event_id": owner_ev,
			"description": desc,
			"references": refs,
		}
		_flags.append(entry)
		if not fkey.is_empty():
			_flags_by_key[fkey] = entry
		if fid >= 0:
			if fns == "treasure":
				_flags_by_treasure_id[fid] = entry
			else:
				_flags_by_switch_id[fid] = entry

	_flags.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ra := _flag_namespace_rank(String(a["flag_namespace"]))
		var rb := _flag_namespace_rank(String(b["flag_namespace"]))
		if ra != rb:
			return ra < rb
		var ida := int(a["id"])
		var idb := int(b["id"])
		if ida != idb:
			return ida < idb
		return String(a["key"]) < String(b["key"])
	)


static func _flag_namespace_rank(ns: String) -> int:
	match ns:
		"switch":
			return 0
		"treasure":
			return 1
		"custom":
			return 2
	return 3


func get_flags(force_reload: bool = false) -> Array[Dictionary]:
	_ensure_flags_loaded(force_reload)
	return _flags


func get_flag_by_key(flag_key: String) -> Dictionary:
	if flag_key.is_empty():
		return {}
	_ensure_flags_loaded(false)
	if _flags_by_key.has(flag_key):
		return _flags_by_key[flag_key] as Dictionary
	return {}


func get_flag_by_id(flag_id: int, is_treasure: bool = false) -> Dictionary:
	if flag_id < 0:
		return {}
	_ensure_flags_loaded(false)
	var table: Dictionary = _flags_by_treasure_id if is_treasure else _flags_by_switch_id
	if table.has(flag_id):
		return table[flag_id] as Dictionary
	return {}


func filter_flags(query: String, namespace_filter: String = "") -> Array[Dictionary]:
	_ensure_flags_loaded(false)
	var q := query.strip_edges().to_lower()
	var nsf := namespace_filter.strip_edges().to_lower()
	var out: Array[Dictionary] = []
	for entry in _flags:
		if not nsf.is_empty() and String(entry["flag_namespace"]).to_lower() != nsf:
			continue
		if q.is_empty():
			out.append(entry)
			continue
		var hay := "%s %d %s %s %s" % [
			String(entry["key"]),
			int(entry["id"]),
			String(entry["scope"]),
			String(entry["flag_namespace"]),
			String(entry["description"]),
		]
		if hay.to_lower().contains(q):
			out.append(entry)
	return out


# ---------------------------------------------------------------------------
# Audio Index (audio/manifest.json + directory scan fallback)
# ---------------------------------------------------------------------------

func _ensure_audio_loaded(force_reload: bool = false) -> void:
	if _audio_loaded and not force_reload:
		return
	_audio_loaded = true
	_sfx_entries.clear()
	_sfx_by_id.clear()
	_bgm_entries.clear()
	_bgm_by_id.clear()
	_pitch_table = PackedFloat32Array(DEFAULT_PITCH_TABLE_SEMITONES)

	var manifest := _read_json_dict(audio_manifest_path)
	var raw_pt: Variant = manifest.get("pitch_table_semitones", null)
	if typeof(raw_pt) == TYPE_ARRAY and not (raw_pt as Array).is_empty():
		var pt := PackedFloat32Array()
		for v in raw_pt as Array:
			pt.append(float(v))
		_pitch_table = pt

	# SFX entries
	var raw_sfx: Variant = manifest.get("sfx_samples", [])
	if typeof(raw_sfx) == TYPE_ARRAY and not (raw_sfx as Array).is_empty():
		for item in raw_sfx as Array:
			if typeof(item) != TYPE_DICTIONARY:
				continue
			var sd := item as Dictionary
			var sid := int(sd.get("sfx_id", sd.get("id", -1)))
			if sid < 0:
				continue
			var wav_rel := String(sd.get("wav_file", "")).strip_edges()
			var wav_path := _join_res_path(audio_root_dir, wav_rel)
			if wav_path.is_empty():
				wav_path = _join_res_path(audio_root_dir, "sfx/sfx_%03d.wav" % sid)
			var dur := float(sd.get("duration_sec", 0.0))
			var sname := String(sd.get("name", "")).strip_edges()
			if sname.is_empty():
				sname = "SFX %03d" % sid
			var has_play := _file_exists_any(wav_path)
			var label := ("#%03d — %s (%.2fs)" % [sid, sname, dur]) if dur > 0.0 else ("#%03d — %s" % [sid, sname])
			var entry := {
				"id": sid,
				"name": sname,
				"wav_path": wav_path,
				"duration_sec": dur,
				"orig_sample_rate": float(sd.get("orig_sample_rate", 0.0)),
				"prog": int(sd.get("prog", 0)),
				"base_note": int(sd.get("base_note", 60)),
				"min_pitch": int(sd.get("min_pitch", 0)),
				"has_playable": has_play,
				"display_label": label,
			}
			_sfx_entries.append(entry)
			_sfx_by_id[sid] = entry
	else:
		_scan_sfx_directory_fallback()

	_sfx_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["id"]) < int(b["id"])
	)

	# BGM entries
	var raw_bgm: Variant = manifest.get("bgm_tracks", [])
	if typeof(raw_bgm) == TYPE_ARRAY and not (raw_bgm as Array).is_empty():
		for item_b in raw_bgm as Array:
			if typeof(item_b) != TYPE_DICTIONARY:
				continue
			var bd := item_b as Dictionary
			var bid := int(bd.get("bgm_id", bd.get("id", -1)))
			if bid < 0:
				continue
			var ogg_rel := String(bd.get("ogg_file", "") if bd.get("ogg_file", null) != null else "").strip_edges()
			var ogg_path := _join_res_path(audio_root_dir, ogg_rel) if not ogg_rel.is_empty() else ""
			if ogg_path.is_empty() or not _file_exists_any(ogg_path):
				var fb_ogg := _join_res_path(audio_root_dir, "bgm/bgm_%02d.ogg" % bid)
				if _file_exists_any(fb_ogg):
					ogg_path = fb_ogg
			var spu_rel := String(bd.get("spu_file", "") if bd.get("spu_file", null) != null else "").strip_edges()
			var spu_path := _join_res_path(audio_root_dir, spu_rel) if not spu_rel.is_empty() else ""
			if spu_path.is_empty() or not _file_exists_any(spu_path):
				var fb_spu := _join_res_path(audio_root_dir, "spu/bgm_%02d.tres" % bid)
				if _file_exists_any(fb_spu):
					spu_path = fb_spu
			var midi_rel := String(bd.get("midi_file", "") if bd.get("midi_file", null) != null else "").strip_edges()
			var midi_path := _join_res_path(audio_root_dir, midi_rel) if not midi_rel.is_empty() else ""
			var bpm := float(bd.get("bpm", 0.0))
			var dur_b := float(bd.get("duration_sec", 0.0))
			var bname := String(bd.get("name", "")).strip_edges()
			if bname.is_empty():
				bname = "BGM %02d" % bid
			var has_play_b := _file_exists_any(ogg_path) or _file_exists_any(spu_path)
			var blabel := ("#%02d — %s (%.0f BPM)" % [bid, bname, bpm]) if bpm > 0.0 else ("#%02d — %s" % [bid, bname])
			var bentry := {
				"id": bid,
				"hex_id": String(bd.get("hex_id", "0x%02X" % bid)),
				"name": bname,
				"ogg_path": ogg_path if _file_exists_any(ogg_path) else "",
				"spu_path": spu_path if _file_exists_any(spu_path) else "",
				"midi_path": midi_path,
				"bpm": bpm,
				"duration_sec": dur_b,
				"instruments": int(bd.get("instruments", 0)),
				"has_playable": has_play_b,
				"display_label": blabel,
			}
			_bgm_entries.append(bentry)
			_bgm_by_id[bid] = bentry
	else:
		_scan_bgm_directories_fallback()

	_bgm_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["id"]) < int(b["id"])
	)


static func _parse_trailing_int_id(stem: String, prefix: String) -> int:
	if not stem.begins_with(prefix):
		return -1
	var rest := stem.substr(prefix.length())
	var digits := ""
	for i in range(rest.length()):
		var ch := rest[i]
		if ch >= "0" and ch <= "9":
			digits += ch
		else:
			break
	if digits.is_empty():
		return -1
	return int(digits)


func _scan_sfx_directory_fallback() -> void:
	var sfx_dir := _join_res_path(audio_root_dir, "sfx")
	var dir := DirAccess.open(sfx_dir)
	if dir == null:
		return
	dir.list_dir_begin()
	var fname := dir.get_next()
	while not fname.is_empty():
		if not dir.current_is_dir() and fname.ends_with(".wav") and not fname.ends_with(".import"):
			var stem := fname.get_basename()
			var sid := _parse_trailing_int_id(stem, "sfx_")
			if sid >= 0 and not _sfx_by_id.has(sid):
				var wav_path := _join_res_path(sfx_dir, fname)
				var entry := {
					"id": sid,
					"name": "SFX %03d" % sid,
					"wav_path": wav_path,
					"duration_sec": 0.0,
					"orig_sample_rate": 0.0,
					"prog": 0,
					"base_note": 60,
					"min_pitch": 0,
					"has_playable": true,
					"display_label": "#%03d — SFX %03d" % [sid, sid],
				}
				_sfx_entries.append(entry)
				_sfx_by_id[sid] = entry
		fname = dir.get_next()
	dir.list_dir_end()


func _scan_bgm_directories_fallback() -> void:
	var by_id: Dictionary = {}
	var bgm_dir := _join_res_path(audio_root_dir, "bgm")
	var d_ogg := DirAccess.open(bgm_dir)
	if d_ogg != null:
		d_ogg.list_dir_begin()
		var fn := d_ogg.get_next()
		while not fn.is_empty():
			if not d_ogg.current_is_dir() and fn.ends_with(".ogg") and not fn.ends_with(".import"):
				var bid := _parse_trailing_int_id(fn.get_basename(), "bgm_")
				if bid >= 0:
					if not by_id.has(bid):
						by_id[bid] = {"ogg_path": "", "spu_path": ""}
					(by_id[bid] as Dictionary)["ogg_path"] = _join_res_path(bgm_dir, fn)
			fn = d_ogg.get_next()
		d_ogg.list_dir_end()

	var spu_dir := _join_res_path(audio_root_dir, "spu")
	var d_spu := DirAccess.open(spu_dir)
	if d_spu != null:
		d_spu.list_dir_begin()
		var fn2 := d_spu.get_next()
		while not fn2.is_empty():
			if not d_spu.current_is_dir() and fn2.ends_with(".tres"):
				var bid2 := _parse_trailing_int_id(fn2.get_basename(), "bgm_")
				if bid2 >= 0:
					if not by_id.has(bid2):
						by_id[bid2] = {"ogg_path": "", "spu_path": ""}
					(by_id[bid2] as Dictionary)["spu_path"] = _join_res_path(spu_dir, fn2)
			fn2 = d_spu.get_next()
		d_spu.list_dir_end()

	for k in by_id.keys():
		var bid3 := int(k)
		var info := by_id[k] as Dictionary
		var bentry := {
			"id": bid3,
			"hex_id": "0x%02X" % bid3,
			"name": "BGM %02d" % bid3,
			"ogg_path": String(info["ogg_path"]),
			"spu_path": String(info["spu_path"]),
			"midi_path": "",
			"bpm": 0.0,
			"duration_sec": 0.0,
			"instruments": 0,
			"has_playable": true,
			"display_label": "#%02d — BGM %02d" % [bid3, bid3],
		}
		_bgm_entries.append(bentry)
		_bgm_by_id[bid3] = bentry


func get_sfx_entries(force_reload: bool = false) -> Array[Dictionary]:
	_ensure_audio_loaded(force_reload)
	return _sfx_entries


func get_sfx_by_id(sfx_id: int) -> Dictionary:
	_ensure_audio_loaded(false)
	if _sfx_by_id.has(sfx_id):
		return _sfx_by_id[sfx_id] as Dictionary
	return {}


func get_bgm_entries(force_reload: bool = false) -> Array[Dictionary]:
	_ensure_audio_loaded(force_reload)
	return _bgm_entries


func get_bgm_by_id(bgm_id: int) -> Dictionary:
	_ensure_audio_loaded(false)
	if _bgm_by_id.has(bgm_id):
		return _bgm_by_id[bgm_id] as Dictionary
	return {}


func get_pitch_table_semitones() -> PackedFloat32Array:
	_ensure_audio_loaded(false)
	return _pitch_table


func get_sfx_pitch_scale(pitch_index: int) -> float:
	_ensure_audio_loaded(false)
	if _pitch_table.is_empty():
		return 1.0
	var idx := clampi(pitch_index, 0, _pitch_table.size() - 1)
	var semitones := float(_pitch_table[idx])
	return pow(2.0, semitones / 12.0)


static func _load_wav_from_disk(res_path: String) -> AudioStreamWAV:
	if not FileAccess.file_exists(res_path):
		return null
	var bytes := FileAccess.get_file_as_bytes(res_path)
	if bytes.size() < 44:
		return null
	if bytes.slice(0, 4).get_string_from_ascii() != "RIFF":
		return null
	if bytes.slice(8, 12).get_string_from_ascii() != "WAVE":
		return null
	var audio_format := 0
	var channels := 0
	var sample_rate := 0
	var bits_per_sample := 0
	var pcm_data := PackedByteArray()
	var offset := 12
	while offset + 8 <= bytes.size():
		var chunk_id := bytes.slice(offset, offset + 4).get_string_from_ascii()
		var chunk_size := bytes.decode_u32(offset + 4)
		var body_start := offset + 8
		var body_end := mini(bytes.size(), body_start + chunk_size)
		if chunk_id == "fmt " and body_end - body_start >= 16:
			audio_format = bytes.decode_u16(body_start)
			channels = bytes.decode_u16(body_start + 2)
			sample_rate = bytes.decode_u32(body_start + 4)
			bits_per_sample = bytes.decode_u16(body_start + 14)
		elif chunk_id == "data":
			pcm_data = bytes.slice(body_start, body_end)
		offset = body_end + (chunk_size & 1)
	if audio_format != 1 or (channels != 1 and channels != 2) or sample_rate <= 0:
		return null
	if bits_per_sample != 8 and bits_per_sample != 16:
		return null
	if pcm_data.is_empty():
		return null
	var bytes_per_frame := channels * (bits_per_sample >> 3)
	var pad_bytes := SFX_WAV_TAIL_PAD_SAMPLES * bytes_per_frame
	var needs_pad := pcm_data.size() < pad_bytes
	if not needs_pad:
		var tail_start := pcm_data.size() - pad_bytes
		for bi in range(tail_start, pcm_data.size()):
			if pcm_data[bi] != 0:
				needs_pad = true
				break
	if needs_pad:
		var pad := PackedByteArray()
		pad.resize(pad_bytes)
		pcm_data.append_array(pad)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS if bits_per_sample == 16 else AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = sample_rate
	wav.stereo = (channels == 2)
	wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	wav.data = pcm_data
	return wav


func load_audio_stream_for_path(res_path: String) -> AudioStream:
	if res_path.is_empty():
		return null
	if _stream_cache.has(res_path):
		return _stream_cache[res_path] as AudioStream
	if res_path.ends_with(".ogg") and FileAccess.file_exists(res_path):
		var bytes := FileAccess.get_file_as_bytes(res_path)
		if not bytes.is_empty():
			var ogg := AudioStreamOggVorbis.load_from_buffer(bytes)
			if ogg != null:
				_stream_cache[res_path] = ogg
				return ogg
	if res_path.ends_with(".wav"):
		var wav := _load_wav_from_disk(res_path)
		if wav != null:
			_stream_cache[res_path] = wav
			return wav
	if ResourceLoader.exists(res_path):
		var loaded := ResourceLoader.load(res_path)
		if loaded is AudioStream:
			_stream_cache[res_path] = loaded
			return loaded as AudioStream
	return null


func load_spu_bank_for_path(res_path: String) -> Resource:
	if res_path.is_empty():
		return null
	if _spu_bank_cache.has(res_path):
		return _spu_bank_cache[res_path] as Resource
	if ResourceLoader.exists(res_path):
		var loaded := ResourceLoader.load(res_path)
		if loaded != null:
			_spu_bank_cache[res_path] = loaded
			return loaded
	return null


# ---------------------------------------------------------------------------
# Sprite Index (assets/sprites/manifest.json + directory scan fallback)
# ---------------------------------------------------------------------------

func _append_sprite_group(
	raw_group: Variant,
	sprite_type: String,
	default_prefix: String
) -> void:
	if typeof(raw_group) != TYPE_DICTIONARY:
		return
	var grp := raw_group as Dictionary
	var keys: Array[int] = []
	for k in grp.keys():
		keys.append(int(k))
	keys.sort()
	for sid in keys:
		var raw_item: Variant = grp.get(str(sid), grp.get(sid, null))
		if typeof(raw_item) != TYPE_DICTIONARY:
			continue
		var sd := raw_item as Dictionary
		var primary_file := String(sd.get("file", "")).strip_edges()
		if primary_file.is_empty():
			continue
		var sname := String(sd.get("name", "")).strip_edges()
		if sname.is_empty():
			sname = "%s %02d" % [default_prefix, sid]
		var sw := int(sd.get("width", 0))
		var sh := int(sd.get("height", 0))

		var files_list: Array[String] = [primary_file]
		var raw_vars: Variant = sd.get("variant_files", [])
		if typeof(raw_vars) == TYPE_ARRAY:
			for vf in raw_vars as Array:
				var vstr := String(vf).strip_edges()
				if not vstr.is_empty() and not files_list.has(vstr):
					files_list.append(vstr)

		for vi in range(files_list.size()):
			var fname := files_list[vi]
			var is_var := (vi > 0)
			var disp := ("#%02d %s" % [sid, sname]) if not is_var else ("#%02d %s [p%d]" % [sid, sname, vi])
			var entry := {
				"sprite_type": sprite_type,
				"sprite_id": sid,
				"name": sname,
				"file": fname,
				"path": _join_res_path(sprites_dir, fname),
				"width": sw,
				"height": sh,
				"is_variant": is_var,
				"variant_index": vi,
				"display_label": disp,
			}
			_sprite_entries_all.append(entry)
			if not is_var:
				_sprite_entries_primary.append(entry)


func _ensure_sprites_loaded(force_reload: bool = false) -> void:
	if _sprites_loaded and not force_reload:
		return
	_sprites_loaded = true
	_sprite_entries_all.clear()
	_sprite_entries_primary.clear()

	var manifest_path := _join_res_path(sprites_dir, "manifest.json")
	var manifest := _read_json_dict(manifest_path)
	if not manifest.is_empty():
		_append_sprite_group(manifest.get("builtin_characters", {}), "builtin_char", "Char")
		_append_sprite_group(manifest.get("custom_characters", {}), "custom_char", "Custom")
		_append_sprite_group(manifest.get("map_objects", {}), "map_object", "Obj")
		return

	_scan_sprites_directory_fallback()


static func _parse_hex_or_dec_id(token: String, is_hex: bool) -> int:
	if token.is_empty():
		return -1
	if is_hex:
		return ("0x" + token).hex_to_int()
	if token.is_valid_int():
		return int(token)
	return -1


func _scan_sprites_directory_fallback() -> void:
	var dir := DirAccess.open(sprites_dir)
	if dir == null:
		return
	var fnames: Array[String] = []
	dir.list_dir_begin()
	var fn := dir.get_next()
	while not fn.is_empty():
		if not dir.current_is_dir() and fn.to_lower().ends_with(".png") and not fn.ends_with(".import"):
			if fn != "map_objects_atlas.png":
				fnames.append(fn)
		fn = dir.get_next()
	dir.list_dir_end()
	fnames.sort()

	var variant_rx := RegEx.new()
	variant_rx.compile("_p(\\d+)$")

	for fname in fnames:
		var stem := fname.get_basename()
		var stype := "map_object"
		var sid := 0
		var sname := stem
		var var_idx := 0
		var vm := variant_rx.search(stem)
		var base_stem := stem
		if vm != null:
			var_idx = int(vm.get_string(1))
			base_stem = stem.substr(0, vm.get_start())

		if base_stem.begins_with("char_builtin_"):
			stype = "builtin_char"
			sid = _parse_hex_or_dec_id(base_stem.substr(13), false)
			if sid < 0:
				sid = 0
			sname = "Char %02d" % sid
		elif base_stem.begins_with("char_custom_"):
			stype = "custom_char"
			var rest := base_stem.substr(12)
			var parts := rest.split("_", true, 1)
			var parsed_hex := _parse_hex_or_dec_id(parts[0], true)
			sid = parsed_hex if parsed_hex >= 0 else 0
			if parts.size() > 1 and not parts[1].is_empty():
				sname = parts[1]
			else:
				sname = "Custom %02d" % sid
		elif base_stem.begins_with("obj_"):
			stype = "map_object"
			sid = _parse_hex_or_dec_id(base_stem.substr(4), false)
			if sid < 0:
				sid = 0
			sname = "Obj %02d" % sid

		var is_var := (var_idx > 0)
		var disp := ("#%02d %s" % [sid, sname]) if not is_var else ("#%02d %s [p%d]" % [sid, sname, var_idx])
		var entry := {
			"sprite_type": stype,
			"sprite_id": sid,
			"name": sname,
			"file": fname,
			"path": _join_res_path(sprites_dir, fname),
			"width": 0,
			"height": 0,
			"is_variant": is_var,
			"variant_index": var_idx,
			"display_label": disp,
		}
		_sprite_entries_all.append(entry)
		if not is_var:
			_sprite_entries_primary.append(entry)


func get_sprite_entries(
	category: String = "",
	force_reload: bool = false,
	include_variants: bool = false
) -> Array[Dictionary]:
	_ensure_sprites_loaded(force_reload)
	var src: Array[Dictionary] = _sprite_entries_all if include_variants else _sprite_entries_primary
	var cat := category.strip_edges()
	if cat.is_empty():
		return src
	var out: Array[Dictionary] = []
	for entry in src:
		if String(entry["sprite_type"]) == cat:
			out.append(entry)
	return out


func filter_sprites(
	query: String,
	category: String = "",
	include_variants: bool = false
) -> Array[Dictionary]:
	var src := get_sprite_entries(category, false, include_variants)
	var q := query.strip_edges().to_lower()
	if q.is_empty():
		return src
	var out: Array[Dictionary] = []
	for entry in src:
		var hay := "%s %d %s %s" % [
			String(entry["name"]),
			int(entry["sprite_id"]),
			String(entry["file"]),
			String(entry["sprite_type"]),
		]
		if hay.to_lower().contains(q):
			out.append(entry)
	return out


func find_sprite_entry(
	sprite_file: String,
	sprite_type: String = "",
	sprite_id: int = -1
) -> Dictionary:
	_ensure_sprites_loaded(false)
	var trimmed_file := sprite_file.strip_edges()
	if not trimmed_file.is_empty():
		var base := trimmed_file.get_file()
		for entry in _sprite_entries_all:
			if String(entry["file"]) == trimmed_file or String(entry["file"]) == base or String(entry["path"]) == trimmed_file:
				return entry
	if not sprite_type.is_empty() and sprite_id >= 0:
		for entry in _sprite_entries_primary:
			if String(entry["sprite_type"]) == sprite_type and int(entry["sprite_id"]) == sprite_id:
				return entry
	return {}
