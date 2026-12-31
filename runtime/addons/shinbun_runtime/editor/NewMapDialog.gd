@tool
class_name ShinbunNewMapDialog
extends ConfirmationDialog
## Lightweight ConfirmationDialog for creating a ready-to-paint Map_XX_<Name>.tscn
## scene + starter event script and registering it in system_database.tres.

signal map_created(result: Dictionary)

const _CreatorHelper := preload("res://addons/shinbun_runtime/editor/CreatorStudioHelper.gd")

var _paths: Dictionary = {}
var _name_edit: LineEdit
var _map_id_spin: SpinBox
var _width_spin: SpinBox
var _height_spin: SpinBox
var _tileset_option: OptionButton
var _bgm_spin: SpinBox
var _error_label: Label


func _init() -> void:
	title = "New Shinbun Map"
	ok_button_text = "Create Map"
	min_size = Vector2i(380, 250)
	_build_ui()
	confirmed.connect(_on_confirmed)


func _build_ui() -> void:
	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(360.0, 0.0)
	add_child(vb)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 6)
	vb.add_child(grid)

	var name_lbl := Label.new()
	name_lbl.text = "Map Name:"
	grid.add_child(name_lbl)
	_name_edit = LineEdit.new()
	_name_edit.placeholder_text = "Town Square"
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(_name_edit)

	var id_lbl := Label.new()
	id_lbl.text = "Map ID:"
	grid.add_child(id_lbl)
	_map_id_spin = SpinBox.new()
	_map_id_spin.min_value = 1
	_map_id_spin.max_value = 999
	_map_id_spin.step = 1
	_map_id_spin.value = 1
	grid.add_child(_map_id_spin)

	var w_lbl := Label.new()
	w_lbl.text = "Width (tiles):"
	grid.add_child(w_lbl)
	_width_spin = SpinBox.new()
	_width_spin.min_value = 4
	_width_spin.max_value = 512
	_width_spin.step = 1
	_width_spin.value = 24
	grid.add_child(_width_spin)

	var h_lbl := Label.new()
	h_lbl.text = "Height (tiles):"
	grid.add_child(h_lbl)
	_height_spin = SpinBox.new()
	_height_spin.min_value = 4
	_height_spin.max_value = 512
	_height_spin.step = 1
	_height_spin.value = 20
	grid.add_child(_height_spin)

	var ts_lbl := Label.new()
	ts_lbl.text = "Tileset:"
	grid.add_child(ts_lbl)
	_tileset_option = OptionButton.new()
	_tileset_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(_tileset_option)

	var bgm_lbl := Label.new()
	bgm_lbl.text = "Default BGM ID:"
	grid.add_child(bgm_lbl)
	_bgm_spin = SpinBox.new()
	_bgm_spin.min_value = 0
	_bgm_spin.max_value = 255
	_bgm_spin.step = 1
	_bgm_spin.value = 0
	grid.add_child(_bgm_spin)

	_error_label = Label.new()
	_error_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45, 1.0))
	_error_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error_label.visible = false
	vb.add_child(_error_label)


func prepare_for_open(paths: Dictionary = {}) -> void:
	_paths = paths.duplicate()
	var db_path := String(_paths.get("db_path", "res://resources/system_database.tres"))
	var maps_dir := String(_paths.get("maps_dir", "res://scenes/maps"))
	var tilesets_dir := String(_paths.get("tilesets_dir", "res://resources/tilesets"))

	_name_edit.text = ""
	_map_id_spin.value = float(_CreatorHelper.next_free_map_id(db_path, maps_dir))
	_width_spin.value = 24
	_height_spin.value = 20
	_bgm_spin.value = 0
	_error_label.text = ""
	_error_label.visible = false

	_tileset_option.clear()
	_tileset_option.add_item("(None)", 0)
	_tileset_option.set_item_metadata(0, "")
	var tilesets := _CreatorHelper.list_available_tilesets(tilesets_dir)
	for i in range(tilesets.size()):
		var ts_path := tilesets[i]
		_tileset_option.add_item(ts_path.get_file(), i + 1)
		_tileset_option.set_item_metadata(i + 1, ts_path)


func _selected_tileset_path() -> String:
	if _tileset_option == null or _tileset_option.selected < 0:
		return ""
	var meta: Variant = _tileset_option.get_item_metadata(_tileset_option.selected)
	return String(meta) if meta != null else ""


func _on_confirmed() -> void:
	var params := {
		"map_name": _name_edit.text.strip_edges(),
		"map_id": int(_map_id_spin.value),
		"width": int(_width_spin.value),
		"height": int(_height_spin.value),
		"tileset_path": _selected_tileset_path(),
		"bgm_id": int(_bgm_spin.value),
		"register_in_db": true,
	}
	for k in ["db_path", "maps_dir", "scripts_dir"]:
		if _paths.has(k):
			params[k] = _paths[k]

	var res := _CreatorHelper.create_new_map(params)
	if not bool(res.get("ok", false)):
		_error_label.text = String(res.get("error", "Could not create map."))
		_error_label.visible = true
		call_deferred("popup_centered", Vector2i(400, 270))
		return
	_error_label.visible = false
	map_created.emit(res)
