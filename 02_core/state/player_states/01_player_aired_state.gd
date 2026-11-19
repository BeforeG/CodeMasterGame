extends PlayerState
class_name PlayerAiredState

var just_jump:bool = false #是否刚刚起跳

func _ready() -> void:
	super()
	air_movement_multiplier = 1.0     #空中减速系数
	
func _enter() -> void:
	super()

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
	if player.has_weapon \
	and InputProvider.consume_released_if_pressed(
			Axis.PRIMARY_ATTACK,
			VirtualAxis.VerticalModifier.NOT_DOWN,
			VirtualAxis.Mode.PRESS,
			true):
		state_machine.change_state(&"AerialCombo1")
		return	

	if player.climb_area and player.near_wall \
	   and player.is_facing_node2D(player.climb_area) \
	   and signf(player.direction) == signf(player.nearby_wall_position.x - player.global_position.x):
		if player.center.global_position.distance_to(player.climb_area.global_position) >= 17.0:
			state_machine.change_state(&"ClimbHighState")
		else:
			state_machine.change_state(&"ClimbShortState")
		return
	#TouchingWall == true：真的摸到墙了。
	#Climbable == true：这面墙允许被抓（有些墙比如冰墙可能不允许）。
	#justJumped == false：不能是刚起跳的那一帧（防止起跳瞬间判定粘在墙上）。
	#CurrentStateGroup == 2：必须处于“空中”状态组。
	#Velocity.y < 60：垂直速度必须小于 60（不能是正在极速上升时抓墙，至少得是抛物线顶点或下落状态）。
	#timeSinceWallCling > 0.15：最重要的一条。距离上次贴墙必须超过 0.15 秒（防止无限连跳）。
	#当前状态不是 Jumpoff（蹬墙跳弹射中）。
	#print(player.touching_wall,
	   #not player.climb_area,
	   #not just_jump,
	   #player.velocity.y > -60.0,
	   ##当前状态不是 Jumpoff（蹬墙跳弹射中）。
	   #player.since_wall_cling_timer > 0.15)
	if player.touching_wall and not player.climb_area \
		and not just_jump and player.velocity.y > -60.0 \
	   #当前状态不是 Jumpoff（蹬墙跳弹射中）。
		and player.since_wall_cling_timer > 0.15:
		state_machine.change_state(&"WallSlideState")
		return

	#if (isWallClimb && !base.agent.NearWall):
	if not player.near_wall: #TODO TODO TODO
		_calculate_horizontal_movement(player.direction, delta)
		player.face_direction(player.direction)
		player.movement.set_controlled_movement_x(h_speed)
	
func _exit() -> void:
	super()

			
