extends PlayerState
class_name PlayerAiredState

func _ready() -> void:
	super()
	air_movement_multiplier = 1.0     #空中减速系数
	
func _enter() -> void:
	super()

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
	#TouchingWall == true：真的摸到墙了。
	#Climbable == true：这面墙允许被抓（有些墙比如冰墙可能不允许）。
	#justJumped == false：不能是刚起跳的那一帧（防止起跳瞬间判定粘在墙上）。
	#CurrentStateGroup == 2：必须处于“空中”状态组。
	#Velocity.y < 60：垂直速度必须小于 60（不能是正在极速上升时抓墙，至少得是抛物线顶点或下落状态）。
	#timeSinceWallCling > 0.15：最重要的一条。距离上次贴墙必须超过 0.15 秒（防止无限连跳）。
	#当前状态不是 Jumpoff（蹬墙跳弹射中）。
	
	if player.touching_wall and \
	   #Climbable == true：这面墙允许被抓（有些墙比如冰墙可能不允许）。
	   #justJumped == false：不能是刚起跳的那一帧（防止起跳瞬间判定粘在墙上）。
			player.velocity.y > -60.0 and \
	   #当前状态不是 Jumpoff（蹬墙跳弹射中）。
			player.since_wall_cling_timer > 0.15:
		state_machine.change_state(&"WallSlideState")
		return
	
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

			
