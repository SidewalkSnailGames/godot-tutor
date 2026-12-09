@tool
extends EditorPlugin
## Adds the Godot Tutor panel to the editor and removes it again on disable.

const DockScene := preload("res://addons/godot_tutor/dock.tscn")

var _dock: Control


func _enter_tree() -> void:
	_dock = DockScene.instantiate()
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, _dock)


func _exit_tree() -> void:
	if _dock:
		remove_control_from_docks(_dock)
		_dock.queue_free()
		_dock = null
