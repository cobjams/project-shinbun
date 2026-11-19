extends CanvasLayer
## PS1 RPG Maker MenuStack autoload.
## Implements focus-stacked UI panels, dialogue windows, and choice prompts
## using clean GDScript 2.0 `await` signals.

signal message_dismissed()
signal choice_selected(index: int)
signal menu_pushed(menu_name: String)
signal menu_popped(menu_name: String)

@export_group("PSX Window Styling")
@export var window_bg_color: Color = Color(0.06, 0.11, 0.28, 0.94)
@export var window_border_color: Color = Color(0.88, 0.90, 0.96, 1.0)
@export var choice_confirm_sfx: int = 1
@export var cursor_move_sfx: int = 2

var _stack: Array[String] = []
var _dialogue_open: bool = false
var _waiting_choice: bool = false
var _choice_index: int = 0
var _choice_count: int = 0

var _dialogue_box: PanelContainer
var _dialogue_label: Label


func _ready() -> void:
	layer = 40
	_dialogue_box = PanelContainer.new()
	_dialogue_box.name = "PSXDialogueWindow"
	_dialogue_box.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = window_bg_color
	style.border_color = window_border_color
	style.set_border_width_all(2)
	style.set_content_margin_all(12)
	_dialogue_box.add_theme_stylebox_override("panel", style)
	add_child(_dialogue_box)

	_dialogue_label = Label.new()
	_dialogue_label.name = "DialogueText"
	_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_box.add_child(_dialogue_label)


func push_menu(menu_name: String) -> void:
	_stack.append(menu_name)
	menu_pushed.emit(menu_name)


func pop_menu() -> String:
	if _stack.is_empty():
		return ""
	var popped := String(_stack.pop_back())
	menu_popped.emit(popped)
	return popped


func has_active_menu() -> bool:
	return not _stack.is_empty() or _dialogue_open


func show_message(text: String, style: int = 0) -> void:
	if style == 4:
		ScreenFX.show_message_banner(text)
		_dialogue_open = true
		await message_dismissed
		_dialogue_open = false
		await ScreenFX.hide_message_banner()
		return
	var vp := get_viewport().get_visible_rect().size
	_dialogue_box.position = Vector2(32.0, vp.y - 160.0)
	_dialogue_box.size = Vector2(vp.x - 64.0, 132.0)
	_dialogue_label.text = text
	_dialogue_box.visible = true
	_dialogue_open = true
	await message_dismissed
	_dialogue_box.visible = false
	_dialogue_open = false


func show_choices(options: Array[String]) -> int:
	if options.is_empty():
		return 0
	_choice_index = 0
	_choice_count = options.size()
	_waiting_choice = true
	var lines: PackedStringArray = PackedStringArray()
	for idx in range(options.size()):
		var prefix := "> " if idx == _choice_index else "  "
		lines.append(prefix + options[idx])
	var vp := get_viewport().get_visible_rect().size
	_dialogue_box.position = Vector2(32.0, vp.y - 180.0)
	_dialogue_box.size = Vector2(vp.x - 64.0, 152.0)
	_dialogue_label.text = "\n".join(lines)
	_dialogue_box.visible = true
	var selected: int = await choice_selected
	_dialogue_box.visible = false
	_waiting_choice = false
	return selected


func _unhandled_input(event: InputEvent) -> void:
	if not _dialogue_open and not _waiting_choice:
		return
	if _waiting_choice:
		if event.is_action_pressed("ui_up"):
			_choice_index = (_choice_index - 1 + _choice_count) % _choice_count
			AudioDirector.play_sfx(cursor_move_sfx)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_down"):
			_choice_index = (_choice_index + 1) % _choice_count
			AudioDirector.play_sfx(cursor_move_sfx)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_accept"):
			AudioDirector.play_sfx(choice_confirm_sfx)
			choice_selected.emit(_choice_index)
			get_viewport().set_input_as_handled()
	elif _dialogue_open and event.is_action_pressed("ui_accept"):
		message_dismissed.emit()
		get_viewport().set_input_as_handled()
