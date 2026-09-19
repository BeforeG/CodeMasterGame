extends PlayerState
class_name PlayerWallJumpState

func _ready() -> void:
	super()
	
func _enter() -> void:
	player._animation_player.play("Jump");
	player.velocity.x = -player.wall_jump_velocity.x * player.facing_direction 
	player.velocity.y = -player.wall_jump_velocity.y 
	player.update_facing_direction()

func _physics_update(delta: float) -> void:
	# 空中阻力：线性减速到 0，和帧率无关
	player.velocity.x = move_toward(player.velocity.x, 0, player.air_friction * delta)
	# 重力：加速度，要乘 delta
	player.velocity.y = min(player.velocity.y + player.gravity * delta, player.max_fall_speed)
	
	if player.velocity.y >= 0:
		state_machine.change_state("FallState")
	if player.wall_detected:
		state_machine.change_state("WallState")

func _exit() -> void:
	pass
