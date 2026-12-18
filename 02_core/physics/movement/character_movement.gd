@abstract
extends Node
class_name CharacterMovement

const FIXED_DELTA_TIME:float = 0.016
const PIXELS_PER_METER:int = 22
const FIXED_DELTA_TIME_ENEMY:float = 0.016
var FIXED_DELTA_TIME_OPTIMIZED_IF_ENEMY:float = 0.016


signal grounded

signal ungrounded

# 宿主引用
@export var character: CharacterBody2D
#[SerializeField]
#private CharacterCollisionDetector collision;

#[Space]
#[SerializeField]
#private bool _isGrounded;

## 角色推力
@export var character_push_force_base:float = 10.0
## 禁用重力时不清除作用力
@export var dont_stop_forces_on_gravity_disable:bool
@export var doesnt_push_other_characters:bool = false
#protected Rigidbody2D body;
#
#protected Animator animator;
@warning_ignore("unused_private_class_variable")
var _force_to_add_over_time:Vector2 = Vector2.ZERO
@warning_ignore("unused_private_class_variable")
var _frames_left_to_add_force:float = 0
@warning_ignore("unused_private_class_variable")
var _over_time_force_ended_callback:Callable

var is_grounded:bool:
	get:
		return is_grounded
	set(value):
		if value:
			grounded.emit()
		else:
			ungrounded.emit()
		is_grounded = value

static var Ground_Layer:int #TODO

## 忽略角色碰撞
var ignore_characters:bool 
#public Rigidbody2D Body => body ?? (body = GetComponent<Rigidbody2D>());
## 锁定横向运动
var lock_position_x: bool = false
## 重力阻尼开关
var gravity_damping: bool = false       

#public bool CollidingRight => Collision.Right;
#
#public bool CollidingBottomRight => Collision.BelowRight;
#
#public bool CollidingLeft => Collision.Left;
#
#public bool CollidingBottomLeft => Collision.BelowLeft;
#
#public bool CollidingBelow => Collision.Below;
## 控制移动
var controlled_movement: Vector2 = Vector2.ZERO  
var movement_forces_and_gravity_locked:bool = false
## 空中时间 应用重力阻尼系数的时候使用
var time_mid_air: float = 0.0           

var _affected_by_gravity:bool = true
@export var affected_by_gravity:bool:
	get:
		return _affected_by_gravity
	set(value):
		if not movement_forces_and_gravity_locked:
			_affected_by_gravity = value
			if not value and not dont_stop_forces_on_gravity_disable:
				stop_forces()

@export var gravity: float = 10.5

#public CharacterCollisionDetector Collision => collision;

#public BoxCollider2D BoxCol { get; private set; }

#public bool IsGrounded
#{
#get
#{
	#return _isGrounded;
#}
#protected set
#{
	#if (value)
	#{
		#onGrounded.Invoke();
	#}
	#else
	#{
		#onUngrounded.Invoke();
	#}
	#_isGrounded = value;
#}
#}
## 总力
var total_force: Vector2:
	get: 
		return get_total_force()
@abstract		
func get_total_force() -> Vector2

## 总速度
var total_velocity: Vector2:
	get: 
		return get_total_velocity()
@abstract		
func get_total_velocity() -> Vector2

@warning_ignore("unused_private_class_variable")
var _avg_velocity:Vector2
## 平均速度
var avg_velocity:Vector2:
	get: 
		return get_avg_velocity()
	set(value):
		set_avg_velocity(value)
@abstract		
func get_avg_velocity() -> Vector2
@abstract		
func set_avg_velocity(value:Vector2) -> void

@warning_ignore("unused_private_class_variable")
var _avg_velocity_5frames:Vector2
## 5 frames 的平均速度
var avg_velocity_5frames:Vector2:
	get: 
		return get_avg_velocity_5frames()
	set(value):
		set_avg_velocity_5frames(value)
@abstract		
func get_avg_velocity_5frames() -> Vector2
@abstract		
func set_avg_velocity_5frames(value:Vector2) -> void

@warning_ignore("unused_private_class_variable")
var _ticks_left_until_gravity_restores:int
## 5 frames 的平均速度
var ticks_left_until_gravity_restores:int:
	get: 
		return get_ticks_left_until_gravity_restores()
	set(value):
		set_ticks_left_until_gravity_restores(value)
@abstract		
func get_ticks_left_until_gravity_restores() -> int
@abstract		
func set_ticks_left_until_gravity_restores(value:int) -> void

@abstract
func multiply_total_force(multi:float) -> void

func _init() -> void:
	if not character:
		character = get_parent() as Character
	FIXED_DELTA_TIME_OPTIMIZED_IF_ENEMY = 0.016 if character is Player else 0.016
#protected virtual void Init()
#{
#FIXED_DELTA_TIME_OPTIMIZED_IF_ENEMY = (CompareTag("Player") ? 0.016f : 0.016f);
#BoxCol = GetComponent<BoxCollider2D>();
#animator = GetComponent<Animator>();
#UpdateBoxBounds();
#}
#
#public void SetBoxBounds(Vector2 offset, Vector2 size)
#{
#if ((bool)BoxCol)
#{
	#BoxCol.offset = offset;
	#BoxCol.size = size;
	#UpdateBoxBounds();
	#Collision.Update(base.transform.position);
#}
#}
#
#private void UpdateBoxBounds()
#{
#if ((bool)BoxCol)
#{
	#collision.ColliderBounds = BoxCol.bounds.ToRect();
#}
#collision.baseobjdmg = base.name;
#}
@abstract
func stop_forces_x() -> void
@abstract
func stop_forces_y() -> void
@abstract
func stop_forces() -> void
@abstract
func disable_gravity_for_ticks(min_ticks:int) -> void
@abstract
func restore_disabled_gravity() -> void
@abstract
func set_character_push_dir(dir:Vector2) -> void
@abstract
func add_force(force:Vector2) -> void
@abstract
func add_force_x(x:float) -> void
@abstract
func add_force_y(y:float) -> void
@abstract
func set_position(pos:Vector2) -> void
@abstract
func move_next_position(translation:Vector2) -> void
@abstract
func add_force_over_ticks(force:Vector2, frames:int, callback:Callable) -> void
@abstract
func stop_adding_force_over_ticks() -> void
@abstract
func set_controlled_movement(value:Vector2) -> void
@abstract
func set_controlled_movement_x(x:float) -> void
@abstract
func set_controlled_movement_y(y:float) -> void
@abstract
func jump_down_from_one_way() -> void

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
	
	func apply_collision_force(host: CharacterBody2D) -> void: #TODO TODO 
		if host.is_on_floor() and value.y > 0: value.y = 0
		if host.is_on_ceiling() and value.y < 0: value.y *= 0.25
		if host.is_on_wall():
			# 假设宿主有 facing_direction 变量
			var facing:int = host.get("facing_direction") 
			if facing:
				if ((facing == -1 and value.x < 0) or (facing == 1 and value.x > 0)):
					value.x *= 0.95
					
	@warning_ignore("unused_parameter")
	func apply_ground_friction(native_friction:float) -> void: #TODO
		
		pass
	#public void ApplyGroundFriction(float nativeFriction)
	#{
		#if ((bool)_collision.Below && (bool)_collision.Below.collider)
		#{
			#float t = _collision.Below.collider.friction * nativeFriction;
			#value.x = Mathf.Lerp(value.x, 0f, t);
		#}
	#}
