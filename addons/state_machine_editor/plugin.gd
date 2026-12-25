@tool
extends EditorPlugin

const EDITOR_SCENE := preload("res://addons/state_machine_editor/sm_editor.tscn")

var _panel: Control
var _panel_button: Button

func _enter_tree() -> void:
	_panel = EDITOR_SCENE.instantiate()
	_panel_button = add_control_to_bottom_panel(_panel, "State Machine")
	_panel.visible = false
	if _panel_button:
		_panel_button.visible = false

func _exit_tree() -> void:
	if _panel:
		remove_control_from_bottom_panel(_panel)
		_panel.queue_free()
		_panel = null
	_panel_button = null

func _handles(object: Object) -> bool:
	return object is StateMachine

func _edit(object: Object) -> void:
	if _panel == null:
		return
	if object is StateMachine:
		_panel.open_state_machine(object)
	else:
		_panel.open_state_machine(null)

func _make_visible(visible: bool) -> void:
	if _panel_button:
		_panel_button.visible = visible
	if _panel:
		_panel.visible = visible
