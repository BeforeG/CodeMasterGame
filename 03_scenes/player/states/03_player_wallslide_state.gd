extends PlayerState
class_name PlayerWallSlideState

var _duration:float = 1.0        
var _progress:float              
var _vert_multiplier:float       
var _movement_y_curve:Curve      #速度曲线

func _ready() -> void:
	super()
	_movement_y_curve = Curve.new()

	_movement_y_curve.add_point(Vector2(0.0, 0.0))
	_movement_y_curve.add_point(Vector2(1.0, 0.0))

	_movement_y_curve.set_point_left_tangent(0, 0.0)
	_movement_y_curve.set_point_right_tangent(0, 0.0)
	_movement_y_curve.set_point_left_tangent(1, 0.0)
	_movement_y_curve.set_point_right_tangent(1, 0.0)
	
func _enter() -> void:
	super()
	_progress = 0.0
	_vert_multiplier = clampf(Input.get_axis(&"Up",&"Down"), 1.0, 0.0)
	player.movement.stop_forces()
	player.movement.time_mid_air = 0.0
	player.movement.gravity_damping = true

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
	if player.direction != 0 and signf(player.direction) != player.facing_direction:
		player.movement.add_force_x(-player.facing_direction * 40)
		state_machine.change_state(&"FallState")
		return
	if player.is_on_floor():
		state_machine.change_state(&"GroundState")
		return
	#WallJump 先取消
	#if player.wants_to_jump():
		#player.set_can_wall_jump(false) #等待墙上起跳动画完毕后设置为true
		#state_machine.change_state(&"WallJumpState")
		#return
	var movement_y:float = 0
	if _progress < _duration:
		movement_y = _movement_y_curve.sample(_progress / _duration)
		_progress += delta
	else:
		movement_y = _movement_y_curve.sample(1.0)
	_vert_multiplier = lerpf(_vert_multiplier, clampf(Input.get_axis(&"Up",&"Down"), 0, 1), delta * 20.0)
	movement_y += _vert_multiplier * player.wall_slide_speed;
	player.movement.set_controlled_movement(Vector2(0.0, movement_y))
	
	#print(Input.get_axis("Down","Up"),"=",_vert_multiplier,"=",movement_y,"=",player.movement.controlled_movement.y, " 速度：",player.velocity)
func _exit() -> void:
	super()
	player.movement.gravity_damping = false
	player.since_wall_cling_timer = 0.0
	player.movement.set_controlled_movement(Vector2.ZERO)
