extends Area2D
class_name SceneTransitionEntrance
## 玩家进入区域后触发场景过渡：淡出、锁定镜头/玩家、调用管理器、触发事件


@export var fade_in_color:Color = Color.BLACK
@export var fade_out_color:Color = Color.BLACK
@export var play_default_fade_in:bool = true
@export var lock_cam_on_transiting:bool = false
@export var face_left:bool = false

# ------------------------------------------------------------------
# 信号
# ------------------------------------------------------------------
signal transition_to_here      
signal transition_from_here 

# ------------------------------------------------------------------
# 只读属性
# ------------------------------------------------------------------
var face_left_dir:bool:
	get:
		return face_left

var portal_data:PortalData:
	get:
		var data := PortalData.new()
		data.portal_position = global_position
		data.name = name
		return data

# ------------------------------------------------------------------
# 生命周期
# ------------------------------------------------------------------
func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# 延迟 1 秒后启用子节点碰撞体
	_delayed_enable_collider()


func _delayed_enable_collider() -> void:
	await get_tree().create_timer(1.0).timeout
	for child in get_children():
		if child is CollisionShape2D:
			child.set_deferred("disabled", false)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		perform_transition()


# ------------------------------------------------------------------
# 对应 PlayFadeIn：播放淡入并触发事件
# ------------------------------------------------------------------
func play_fade_in() -> void:
	ScreenUtility.set_crossfade_color(fade_in_color)
	if play_default_fade_in:
		ScreenUtility.fade_out_instantly()
		# 原参数：(null, 0.4f, 0.5f) → (callback, delay, duration)
		ScreenUtility.fade_in(Callable(), 0.4, 0.5)
	transition_to_here.emit()


# ------------------------------------------------------------------
# 对应 PerformTransition：执行场景过渡
# ------------------------------------------------------------------
func perform_transition() -> void:
	print("perform_transition()")
	ScreenUtility.set_crossfade_color(fade_out_color)
	# 原代码 InputProvider.PushHandler(this) → Godot 中通常通过输入栈/禁用 input 实现
	# 这里保留占位，可按需接入自己的输入管理器 TODO
	# InputProvider.push_handler(self)

	LevelManager.transition_from_entrance(name)

	if lock_cam_on_transiting:
		CameraFollowProxy.set_follow_player(false)
	elif LevelManager.player:
		var player:Player = LevelManager.player
		var movement:CharacterMovement = player.movement
		movement.affected_by_gravity = false
		movement.stop_forces()
		movement.set_controlled_movement_x(0.0)

		var n: = String(name)
		if n.begins_with("T"):
			movement.set_controlled_movement_y(-180.0)
		elif n.begins_with("B"):
			movement.set_controlled_movement_y(0.0)

		movement.movement_forces_and_gravity_locked = true

	transition_from_here.emit()


# ------------------------------------------------------------------
# 对应 IInputHandler 空实现（Godot 中可按需接入）
# ------------------------------------------------------------------
func on_started_handling_input() -> void:
	pass


func on_input_updated(_input_provider) -> void:
	pass


func on_stopped_handling_input() -> void:
	pass
