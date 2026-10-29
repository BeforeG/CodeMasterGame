extends PlayerState
class_name PlayerWallSlideState

var duration:float = 1.0
var verticalInputEffect:float
var _progress:float
var _vertMulti:float

#var movementY:AnimationCurve ?????
func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	_progress = 0.0
	_vertMulti = clampf(1.0, 1.0, 0.0)
	#_vertMulti = Mathf.Clamp(InputProvider.Vertical.AnalogValue, -1f, 0f);
	player.movement.stop_forces()
	player.movement.time_mid_air = 0.0
	player.movement.gravity_damping = true


func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	if not player.is_on_wall(): #TODO 这里可能要切换到JUMP状态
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
	var num:float = 0
	#if _progress < duration:
		#num = movementY.Evaluate(_progress / duration);
		#_progress += delta
	#else:
		#num = movementY.Evaluate(1.0)
		
	#######################################################
			#float num = 0f;
			#if (_progress < duration)
			#{
				#num = movementY.Evaluate(_progress / duration);
				#_progress += Time.deltaTime;
			#}
			#else
			#{
				#num = movementY.Evaluate(1f);
			#}
			#_vertMulti = Mathf.Lerp(_vertMulti, Mathf.Clamp(InputProvider.Vertical.AnalogValue, -1f, 0f), Time.deltaTime * 20f);
			#num -= _vertMulti * verticalInputEffect;
			#base.agent.SetControlledMovement(new Vector2(0f, num));	
	#######################################################################
	if player.down_pressed:
		player.movement.set_controlled_movement_y(player.wall_slide_speed)
		#player.set_character_velocity(Vector2(0,player.wall_slide_speed))
	else:
		player.movement.set_controlled_movement_y(player.wall_slide_speed * 0.001)
		
		#player.set_character_velocity(Vector2(
			#player.direction,
			#move_toward(player.velocity.y, 0, player.wall_friction * delta)
		#))
	print(player.movement.controlled_movement.y, "速度：",player.velocity)
func _exit() -> void:
	super()
	player.movement.gravity_damping = false
	player.movement.set_controlled_movement(Vector2.ZERO)
