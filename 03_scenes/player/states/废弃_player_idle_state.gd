extends PlayerGroundState
class_name PlayerIdleState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	# 从墙上滑下的翻转暂时去掉 TODO
	#if state_machine.pre_state_name == &"WallState": #如果是从墙上下滑，需要翻转
		#player.set_character_velocity(Vector2(-player.facing_direction,0))
	player.set_character_velocity(Vector2.ZERO)
	

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态

	if player.block_pressed and SkillSystem.can_use(&"Block"):
		state_machine.change_state(&"Attack/Block")
		return

	#if player.down_pressed:
		#state_machine.change_state(&"CrouchState")
		#return

	if signf(player.direction) == player.facing_direction and player.wall_detected:
		return
	if signf(player.direction) != 0:
		#player.set_character_velocity(Vector2(
			#signf(player.direction) * player.speed,
			#player.velocity.y))
		state_machine.change_state(&"RunState")
		

func _exit() -> void:
	super()
