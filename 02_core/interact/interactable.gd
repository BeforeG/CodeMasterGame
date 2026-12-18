@abstract
extends Node2D
class_name Interactable

enum CameraPositionMode {
	Between_Player_And_This = 0,
	Right_Of_Between = 1,
	Center_Of_This = 2,
	Right_Of_This = 3,
}

@export var ui_pos_node:Node2D
@export var grounded_only:bool = true
@export var set_cam:bool = true
@export var cam:Camera2D                 
@export var position_mode:CameraPositionMode = CameraPositionMode.Between_Player_And_This

signal interaction_began
signal interaction_ended

var _interacting:bool = false
var _vcam:Camera2D = null

var ui_pos_transform_resolved:Node2D:
	get:
		return ui_pos_node if ui_pos_node else self

var vcam:Camera2D:
	get:
		if _vcam == null and cam != null:
			_vcam = _find_camera(cam)
		return _vcam

var interacting:bool:
	get:
		return _interacting

var can_interact:bool:
	get:
		return true

# 子类必须覆盖的只读属性
var prompt_text:String:
	get:
		return get_prompt_text()  # 子类实现

# ---------- 静态辅助 ----------
static func _with_x(v:Vector2, x:float) -> Vector2:
	return Vector2(x, v.y)

func _find_camera(node:Node) -> Camera2D:
	if node is Camera2D:
		return node
	for child in node.get_children():
		var c := _find_camera(child)
		if c != null:
			return c
	return null

# ---------- 公开交互 API ----------
func interact() -> void:
	if _interacting:
		return
	if set_cam and cam != null:
		cam.global_position = get_interaction_camera_target_pos()
		if vcam != null:
			vcam.priority = 50
	_interacting = true
	interaction_began.emit()
	on_interacted()

func get_interaction_camera_target_pos() -> Vector2:
	var cam_pos:Vector2 = cam.global_position
	var this_x:float = global_position.x
	var player_x:float = LevelManager.player.global_position.x

	match position_mode:
		CameraPositionMode.Between_Player_And_This:
			return _with_x(cam_pos, (this_x + player_x) / 2.0)
		CameraPositionMode.Right_Of_Between:
			return _with_x(cam_pos, (this_x + player_x) / 2.0 + 80.0)
		CameraPositionMode.Center_Of_This:
			return _with_x(cam_pos, this_x)
		CameraPositionMode.Right_Of_This:
			return _with_x(cam_pos, this_x + 80.0)
		_:
			push_error("Interactable: 未知的 CameraPositionMode: %d" % position_mode)
			return cam_pos

func end_interaction() -> void:
	if _interacting:
		_interacting = false
		interaction_ended.emit()
		on_interaction_ended()
		if set_cam and vcam != null:
			vcam.priority = 0

func interrupt() -> void:
	end_interaction()

func focus_cam() -> void:
	if cam == null:
		return
	var cam_pos: Vector2 = cam.global_position
	var this_x: float = global_position.x
	var player_x: float = LevelManager.player.global_position.x

	match position_mode:
		CameraPositionMode.Between_Player_And_This:
			cam.global_position = _with_x(cam_pos, (this_x + player_x) / 2.0)
		CameraPositionMode.Right_Of_Between:
			cam.global_position = _with_x(cam_pos, (this_x + player_x) / 2.0 + 80.0)
		CameraPositionMode.Center_Of_This:
			cam.global_position = _with_x(cam_pos, this_x)
		CameraPositionMode.Right_Of_This:
			cam.global_position = _with_x(cam_pos, this_x + 80.0)
		_:
			push_error("Interactable: 未知的 CameraPositionMode: %d" % position_mode)
			return
	if vcam != null:
		vcam.priority = 50

func unfocus_cam() -> void:
	if vcam != null:
		vcam.priority = 0

@abstract
func get_prompt_text() -> String
@abstract
func on_player_entered() -> void
@abstract
func on_player_exited() -> void
@abstract
func on_interacted() -> void
@abstract
func on_interaction_ended() -> void
