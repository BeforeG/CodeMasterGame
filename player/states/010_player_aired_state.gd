extends PlayerState
class_name PlayerAiredState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()

func _physics_update(delta: float) -> void:
	super(delta)
	#print(player.velocity.x, "==",-player.velocity.x, "==", player.air_acceleration * delta)
	if player.can_turn_in_air && player.direction != 0 && player.direction != player.facing_direction: #空中可以转向
		player.set_character_velocity(Vector2(
			move_toward(player.velocity.x, -player.velocity.x, player.air_acceleration * delta),
			#move_toward(-player.velocity.x, 0, player.air_friction * delta),
			min(player.velocity.y + player.gravity * delta, player.max_fall_speed)
		))
	else:
		player.set_character_velocity(Vector2(
			move_toward(player.velocity.x, 0, player.air_friction * delta),
			min(player.velocity.y + player.gravity * delta, player.max_fall_speed)
		))
	# 空中阻力：线性减速到 0，和帧率无关
	
	if player.attack_pressed:
		state_machine.change_state(&"JumpAttackState");


func _exit() -> void:
	super()

			
