extends PlayerState
class_name PlayerWallState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.allow_gravity = false #NOTE 重要 墙上状态要关闭重力

	#player.play_animation(&"Wall")

##TODO 按左右键 有bug
func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	if not player.wall_detected:
		state_machine.change_state(&"FallState")
		return
	if player.is_on_floor():
		state_machine.change_state(&"IdleState")
		return
	#WallJump 先取消
	#if player.wants_to_jump():
		#player.set_can_wall_jump(false) #等待墙上起跳动画完毕后设置为true
		#state_machine.change_state(&"WallJumpState")
		#return
	if player.down_pressed:
		player.set_character_velocity(Vector2(0,player.wall_slide_speed))
	else:
		player.set_character_velocity(Vector2(
			player.direction,
			move_toward(player.velocity.y, 0, player.wall_friction * delta)
		))

func _exit() -> void:
	super()
	player.allow_gravity = true #NOTE 重要 退出状态打开重力
