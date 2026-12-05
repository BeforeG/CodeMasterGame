class_name Movement
extends Node

# ================= 物理参数 =================
@export_group("基础移动参数")
@export var speed: float = 134.0
@export_range(0.0, 1.0) var friction: float = 0
@export var gravity: float = 10.5
@export var prevent_falling_from_root_motion:bool = true
@export var affected_by_gravity: bool = true
## 角色推力
@export var character_push_force_base:float
# ================= 内部状态 =================
@export var max_external_force:Vector2 = Vector2(1000.0, 1000.0)
@export var max_gravity_force:Vector2 = Vector2(350.0, 350.0)
## 动画根运动系数
@export var root_motion_multiplier:float = 1.0
## 禁用重力时不清除作用力
@export var dont_stop_forces_on_gravity_disable:bool
@export var doesnt_push_other_characters:bool = false
## 阻力系数
@export var drag: float = 1.0
var LINEAR_DRAG_CAP_AIR:float = 8.0 * drag
var LINEAR_DRAG_CAP_GROUNDED:float = 20.0 * drag
# 宿主引用
var _character: CharacterBody2D

var drag_cap:float:
	get:
		if _character.is_on_floor():
			return LINEAR_DRAG_CAP_GROUNDED
		else:
			return LINEAR_DRAG_CAP_AIR
			
var drag_multiplier:float:
	get: 
		if _character.is_on_floor(): 
			return 0.1
		else: 
			return 0.04

var external_force: Force = Force.new(max_external_force)
var gravity_force: Force = Force.new(max_gravity_force)
var total_force: Vector2:
	get: return external_force.value + gravity_force.value
	
var controlled_movement: Vector2 = Vector2.ZERO  #控制移动
var _char_push_force: Vector2 = Vector2.ZERO

var fall_begin_position_y: float = 0.0
var disable_gravity_ticks: int = 0      #屏蔽重力ticks

var time_mid_air: float = 0.0           #空中时间 应用重力阻尼系数的时候使用
var gravity_damping: bool = false       #重力阻尼开关

## 锁定横向运动
var lock_position_x: bool = false
## Y轴上是否衰减，给冲刺的状态标记       
var y_drag_enabled: bool = false       

## 忽略角色碰撞
var ignore_characters:bool 
## catchup距离
var catchup_remaining:Vector2 = Vector2.ZERO
# catchup每秒最大移动量
const _max_catchup_per_second:Vector2 = Vector2(1900, 1300)

func setup(character: CharacterBody2D) -> void:
	_character = character
	reset_fall_begin_y()
	
func set_position(position:Vector2) -> void:
	_character.global_position = position
	#_character.collision.
	
func set_position_y(y:float) -> void:
	_character.global_position.y = y
	
func set_position_x(x:float) -> void:
	_character.global_position.x = x
	
func reset() -> void:
	affected_by_gravity = true
	controlled_movement = Vector2.ZERO
	external_force.stop()
	gravity_force.stop()
	_char_push_force = Vector2.ZERO

# ================= 核心更新逻辑 =================
func physics_update(delta: float) -> Vector2:
	_update_forces(delta)
	_apply_forces_and_input_movement()
	_apply_root_motion_movement()
	return _character.velocity
	
func set_character_push_dir(dir:Vector2) -> void:
	if ignore_characters:
		_char_push_force = Vector2.ZERO
	else:
		_char_push_force.x = dir.x * character_push_force_base

func _update_forces(delta: float) -> void:
	if disable_gravity_ticks > 0: 
		disable_gravity_ticks -= 1
		if disable_gravity_ticks <= 0:
			affected_by_gravity = true
			
	# 注意：这里需要判断宿主是否撞墙，如果是，需要宿主提供朝向方向给 Force
	external_force.apply_collision_force(_character)
	
	if abs(external_force.x) > 0:
		var b:float = external_force.value.x * drag_multiplier
		if external_force.x > 0: 
			var num:float = minf(drag_cap, b)
			if external_force.x < num: external_force.value.x = 0
			else: external_force.value.x -= num
		else:                    
			var num2:float = maxf(-drag_cap, b)
			if external_force.x > num2: external_force.value.x = 0
			else: external_force.value.x -= num2
		if external_force.x > 1.5: external_force.value.x -= 1.5
		elif external_force.x < -1.5: external_force.value.x += 1.5
		else: external_force.value.x = 0
	if y_drag_enabled and abs(external_force.y) > 0:
		var b2:float = external_force.value.y * drag_multiplier * drag
		if external_force.y < 0:
			var num3:float = maxf(drag_cap, b2)
			if external_force.y < num3: external_force.value.y = 0
			else: external_force.value.y -= num3
		else:
			var num4:float = minf(-drag_cap, b2)
			if external_force.y > num4: external_force.value.y = 0
			else: external_force.value.y -= num4
	
	gravity_force.apply_collision_force(_character)
	
	if _character.is_on_floor():

		external_force.apply_ground_friction(friction)
		
		time_mid_air = 0
		fall_begin_position_y = _character.global_position.y
		if external_force.y > gravity:
			external_force.stop_y()
	elif affected_by_gravity:
		fall_begin_position_y = min(fall_begin_position_y, _character.global_position.y)
		time_mid_air += delta
		var num5:float = (time_mid_air / 15.0) if gravity_damping else 1.0 
		var force:Vector2 = Vector2(0.0, gravity * num5)
		if external_force.y < 0: 
			external_force.add(force)
		else: 
			gravity_force.add(force)

func _apply_forces_and_input_movement() -> void:
	# 这里只计算速度，不调用 move_and_slide
	if not lock_position_x:
		_character.velocity.x = (controlled_movement.x + total_force.x + _char_push_force.x)
	_character.velocity.y = (controlled_movement.y + total_force.y + _char_push_force.y) 

func _get_catchup() -> Vector2:
	if abs(catchup_remaining.x) < 0.1: catchup_remaining.x = 0.0
	if abs(catchup_remaining.y) < 0.1: catchup_remaining.y = 0.0
	if catchup_remaining == Vector2.ZERO:
		return Vector2.ZERO

	var move_x:float = _max_catchup_per_second.x / Engine.physics_ticks_per_second
	var move_y:float = _max_catchup_per_second.y / Engine.physics_ticks_per_second
	move_x = lerpf(move_x * 0.5, move_x, catchup_remaining.x / 45.0)
	move_y = lerpf(move_y * 0.5, move_y, catchup_remaining.y / 20.0)
	var catchup_delta:Vector2 = Vector2(clampf(catchup_remaining.x, -move_x, move_x),
								   clampf(catchup_remaining.y, -move_y, move_y))
											
	catchup_remaining -= catchup_delta
	return catchup_delta

func _get_root_motion_delta() -> Vector2:
	var vecter:Vector2 = Vector2.ZERO	
	vecter = _character.get_animation_motion()
	vecter *= root_motion_multiplier
	vecter += _get_catchup()
	# 悬崖判定 TODO
	#if _character.is_on_floor() \
	#and ((move_vec.x < 0 and not _character.collision.is_bottom_left_on_floor()) \
	#or (move_vec.x > 0 and not _character.collision.is_bottom_right_on_floor())):
		#move_vec.x = 0
		#catchup_remaining.x = 0 # 直接清零，放弃吸附
	# 悬崖判定 TODO
	#if prevent_falling_from_root_motion and _character.is_on_floor():
		
	return vecter

func _apply_root_motion_movement() -> void:
	var motion_delta:Vector2 = _get_root_motion_delta()
	if lock_position_x:
		motion_delta.x = 0
				
	var collision: = KinematicCollision2D.new()
	# 如果 motion_delta 很大，直接移动会穿模
	if _character.test_move(_character.global_transform, motion_delta, collision):
		# 截断位移，只移动到碰撞点前
		motion_delta = collision.get_travel()
		
	if Global.AreaOfEffect_Debug and motion_delta != Vector2.ZERO: 
		print("[%s]>>>>>>>>motion_delta:%s" % [_character.name, motion_delta])
	set_position(_character.global_position + motion_delta)

# ================= 公开 API =================
func multiply_total_force(multi:float) -> void:
	external_force.value *= multi
	gravity_force.value *= multi

func disable_gravity_for_ticks(frames: int) -> void:
	affected_by_gravity = false
	disable_gravity_ticks = frames

func restore_disabled_gravity() -> void:
	affected_by_gravity = true
	disable_gravity_ticks = 0

func stop_forces() -> void:
	external_force.stop()
	gravity_force.stop()

func stop_forces_x() -> void:
	external_force.stop_x()

func stop_forces_y() -> void:
	external_force.stop_y()
	gravity_force.stop()
	
func add_force(force: Vector2) -> void: external_force.add(force)
func add_force_x(x: float) -> void: external_force.add(Vector2(x, 0.0))
func add_force_y(y: float) -> void: external_force.add(Vector2(0.0, y))

func set_controlled_movement(value: Vector2) -> void: controlled_movement = value
func set_controlled_movement_y(y: float) -> void: controlled_movement.y = y
func set_controlled_movement_x(x: float) -> void: controlled_movement.x = x

func reset_fall_begin_y() -> void:
	fall_begin_position_y = _character.global_position.y


# ================= 内部类 =================
class Force:
	var value: Vector2 = Vector2.ZERO
	var _max_absolute_value: Vector2
	
	func _init(max_absolute_value: Vector2) -> void:
		_max_absolute_value = max_absolute_value

	var x: float:
		get: return value.x

	var y: float:
		get: return value.y

	func stop() -> void: value = Vector2.ZERO
	func stop_y() -> void: value.y = 0.0
	func stop_x() -> void: value.x = 0.0
	func add(force: Vector2) -> void: 
		value = (value + force).clamp(-_max_absolute_value, _max_absolute_value)
	
	func apply_collision_force(host: CharacterBody2D) -> void:
		if host.is_on_floor() and value.y > 0: value.y = 0
		if host.is_on_ceiling() and value.y < 0: value.y *= 0.25
		#TODO TODO 这里不应该用 host.is_on_wall(): 应该是和怪物碰撞减速用的
		if host.is_on_wall():
			# 假设宿主有 facing_direction 变量
			var facing:int = host.get("facing_direction") 
			if facing:
				if ((facing == -1 and value.x < 0) or (facing == 1 and value.x > 0)):
					value.x *= 0.95
					
	@warning_ignore("unused_parameter")
	func apply_ground_friction(native_friction:float) -> void:
		#TODO
		pass
	#public void ApplyGroundFriction(float nativeFriction)
	#{
		#if ((bool)_collision.Below && (bool)_collision.Below.collider)
		#{
			#float t = _collision.Below.collider.friction * nativeFriction;
			#value.x = Mathf.Lerp(value.x, 0f, t);
		#}
	#}
