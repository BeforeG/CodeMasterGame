extends CharacterMovement
class_name CharacterMovementNative

@export var non_character_mode:bool
@export var mass:float = 1.0
## 0 表示关闭。建议 0.1 ~ 10
@export var linear_drag:float = 0.0
@export var angular_drag:float = 0.0
## 恒定减速度
@export var friction:float = 0

# ================= 核心更新逻辑 =================
@warning_ignore("unused_parameter")
func physics_update(delta: float) -> void:
	
	var flag:bool = character.is_on_floor()
	if flag and not is_grounded:
		is_grounded = true
	elif not flag and is_grounded:
		is_grounded = false
	
	if _frames_left_to_add_force > 0:
		add_force(_force_to_add_over_time)
		_frames_left_to_add_force -= 1
		if _frames_left_to_add_force <= 0:
			_over_time_force_ended_callback.call()
	on_animator_move()
	
	# 线性阻尼：指数衰减，低帧率下也不会反向，比 1 - k*delta 稳定
	if linear_drag > 0.0:
		character.velocity *= exp(-linear_drag * delta)

	# 恒定减速度（干摩擦），线性拉向 0
	if friction > 0.0:
		character.velocity = character.velocity.move_toward(Vector2.ZERO, friction * delta)

	#if character.velocity.length() > 0:
		#print("CharacterMovementNative:",character.velocity)
	#应用最终移动
	character.move_and_slide()

#region 属性 getter/setter
func get_total_force() -> Vector2:	
	return character.velocity
func get_total_velocity() -> Vector2:
	return character.velocity
func get_avg_velocity() -> Vector2:
	return _avg_velocity
func set_avg_velocity(value:Vector2) -> void:
	_avg_velocity = value	
func get_avg_velocity_5frames() -> Vector2:
	return _avg_velocity_5frames
func set_avg_velocity_5frames(value:Vector2) -> void:
	_avg_velocity_5frames = value
func get_ticks_left_until_gravity_restores() -> int:
	return _ticks_left_until_gravity_restores
func set_ticks_left_until_gravity_restores(value:int) -> void:
	_ticks_left_until_gravity_restores = value
#endregion

#region override
func multiply_total_force(multi:float) -> void:
	character.velocity *= multi

func stop_forces_x() -> void:
	character.velocity.x = 0

func stop_forces_y() -> void:
	character.velocity.y = 0
	
func stop_forces() -> void:
	if character:
		character.velocity = Vector2.ZERO
	
@warning_ignore("unused_parameter")
func disable_gravity_for_ticks(min_ticks:int) -> void:pass

func restore_disabled_gravity() -> void:pass

func set_character_push_dir(dir:Vector2) -> void:
	character.velocity.x += dir.x * (character_push_force_base / mass)

func add_force(force:Vector2) -> void: 
	character.velocity += force / mass
	
func add_force_x(x:float) -> void: 
	add_force(Vector2(x, 0))
	
func add_force_y(y:float) -> void: 
	add_force(Vector2(0, y))

func set_position(position:Vector2) -> void:
	character.global_position = position

@warning_ignore("unused_parameter")
func move_next_position(delta:Vector2) -> void:pass

func add_force_over_ticks(force:Vector2, frames:int, callback:Callable) -> void:
	_force_to_add_over_time = force
	_frames_left_to_add_force = frames
	_over_time_force_ended_callback = callback

func stop_adding_force_over_ticks() -> void:
	_force_to_add_over_time = Vector2.ZERO
	_frames_left_to_add_force = 0

func set_controlled_movement(value:Vector2) -> void: 
	controlled_movement = value
	
func set_controlled_movement_y(y:float) -> void: 
	character.velocity.y = y
	
func set_controlled_movement_x(x:float) -> void: 
	character.velocity.x = x
	
func jump_down_from_one_way() -> void:pass

#endregion

func on_animator_move() -> void:
	if not non_character_mode:
		var motion_delta:Vector2 = character.get_animation_motion()		
		var collision: = KinematicCollision2D.new()
		# 如果 motion_delta 很大，直接移动会穿模
		if character.test_move(character.global_transform, motion_delta, collision):
			# 截断位移，只移动到碰撞点前
			motion_delta = collision.get_travel()
			if Global.AreaOfEffect_Debug and motion_delta != Vector2.ZERO: 
				print("[%s]>>>>>>>>motion_delta:%s" % [character.name, motion_delta])
		set_position(character.global_position + motion_delta)
