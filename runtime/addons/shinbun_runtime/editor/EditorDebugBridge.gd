@tool
extends EditorDebuggerPlugin
## Receives live playtest inspection messages from shinbun_runtime via EngineDebugger
## so "Inspect Event" in Playtest Debug Mode opens the map scene & event in the Godot Editor.

signal inspect_event_requested(scene_path: String, script_path: String, event_index: int, page_index: int, func_name: String, nonce: int)


func _has_capture(capture: String) -> bool:
	return capture == "shinbun"


func _capture(message: String, data: Array, _session_id: int) -> bool:
	if message == "shinbun:inspect_event":
		var scene_path := String(data[0]) if data.size() > 0 else ""
		var script_path := String(data[1]) if data.size() > 1 else ""
		var event_index := int(data[2]) if data.size() > 2 else -1
		var page_index := int(data[3]) if data.size() > 3 else 0
		var func_name := String(data[4]) if data.size() > 4 else ""
		var nonce := int(data[5]) if data.size() > 5 else 0
		inspect_event_requested.emit(scene_path, script_path, event_index, page_index, func_name, nonce)
		return true
	return false
