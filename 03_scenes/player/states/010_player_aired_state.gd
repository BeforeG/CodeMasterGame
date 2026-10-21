extends PlayerState
class_name PlayerAiredState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
	#if player.can_turn_in_air && player.direction != 0 : #空中可以转向 && player.direction != player.facing_direction
		#player.set_character_velocity(Vector2(
			#move_toward(player.velocity.x, signf(player.direction) * player.speed, player.air_acceleration * delta),
			#player.velocity.y
		#))
	#else:
		#player.set_character_velocity(Vector2(
			#move_toward(player.velocity.x, 0, player.air_friction * delta),
			#player.velocity.y
		#))
	# 空中阻力：线性减速到 0，和帧率无关
	
	#if (isWallClimb && !base.agent.NearWall):
	if true:
		_calculate_horizontal_movement(player.direction, delta)
		#print(h_speed)
		player.movement.set_controlled_movement_x(h_speed)
	
	if player.attack_pressed:
		if player.down_pressed:
			state_machine.change_state(&"Attack/LandStrike")
		elif SkillSystem.can_use(&"AerialCombo1"):
			state_machine.change_state(&"Attack/AerialCombo1")
		return
		

func _exit() -> void:
	super()

			
