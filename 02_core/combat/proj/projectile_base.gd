@abstract
extends RigidBody2D
class_name ProjectileBase

## 发射信号
signal launch
## 到达目标信号
signal reach_target

## 到达距离阈值的平方
const REACH_THRESHOLD_SQR:int = 64
## 到达速度因子的平方
const REACH_VEL_FACTOR_SQR:float = 0.0001

## 范围效果对象
@export var aoe:AreaOfEffect
## 目标对象
@export var target_object:Node2D
## 到达距离阈值倍数
@export var reach_distance_threshold_multiplier:float = 1
## 是否正在主动移动
@export var actively_moving:bool
## 是否朝方向旋转
@export var rotate_towards_direction:bool
## 是否朝方向翻转
@export var flip_towards_direction:bool
## 发射时触发效果的概率
@export var chance_of_on_launch_effect:float = 100.0
## 最小初始速度
@export var min_initial_velocity:float = 0
## 最大初始速度
@export var max_initial_velocity:float = 2000.0
## 目标点
var _target_point:Vector2
## 目标偏移
var _target_offset:Vector2
## 差值向量
var _diff:Vector2
## 指向目标的方向
var direction_to_target:Vector2
## 旋转节点
var _rotation_steer:Node2D
## 源节点最后位置
var source_last_position:Vector2:
	get:
		if not source:
			return source_last_position
		source_last_position = source.global_position
		return source_last_position

## 速度
var velocity:Vector2:
	get:
		return linear_velocity
	set(value):
		linear_velocity = value
## 本地前向向量
var local_forward_vector:Vector2:
	get:
		return direction_to_target
#public Vector2 LocalForwardVector => _rotationSteer.up;
## 源节点
var source:Node2D
## 施法者角色
var caster:Character
## 目标节点
var target:Node2D:
	get:
		return target_object
		
var _clearing: bool = false

func _ready() -> void:
	if _rotation_steer == null:
		_rotation_steer = Node2D.new()
		_rotation_steer.name = "Steer"
		add_child(_rotation_steer)
	if not aoe:
		aoe = get_node_or_null("AreaOfEffect")
	if actively_moving:
		_evaluate_direction_to_target_and_apply_offset()
		velocity = randf_range(min_initial_velocity, max_initial_velocity) * local_forward_vector
		_decide_on_launch_event()

func _decide_on_launch_event() -> void:
	if chance_of_on_launch_effect != 0:
		if chance_of_on_launch_effect > 100.0:
			launch.emit()
		elif randf_range(0, 100.0) <= chance_of_on_launch_effect:
			launch.emit()

func _physics_process(delta: float) -> void:
	if rotate_towards_direction:
		if velocity.normalized() != Vector2.ZERO:
			pass
	#if (rotateTowardsDirection)
	#{
		#if (Velocity.normalized != Vector2.zero)
		#{
			#base.transform.up = Velocity.normalized;
		#}
		#_rotationSteer.up = base.transform.up;
	#}
	if not actively_moving:
		return
	#if gravity_scale > 0: ##TODO 这是是不是要调整符号
		#actively_moving = false
		#return
	_diff = _target_point - global_position
	_evaluate_direction_to_target_and_apply_offset()
	if _diff.length_squared() < 64.0 * reach_distance_threshold_multiplier + velocity.length_squared() * 0.0001:
		reach_target.emit()
	if actively_moving:
		move(delta)
		if flip_towards_direction:
			#base.transform.localScale = base.transform.localScale.WithX((!(Velocity.x < -0.1f)) ? 1 : (-1));
			pass

func _evaluate_direction_to_target_and_apply_offset() -> void:
	if target_object:
		_target_point = target_object.global_position
	elif _target_point == Vector2.ZERO:
		_target_point = global_position + local_forward_vector * 1000.0
	_target_point += _target_offset
	_diff = _target_point - global_position
	direction_to_target = _diff.normalized()

func set_src_last_position(last_position:Vector2) -> void:
	source_last_position = last_position

func set_target(_target:Node2D) -> void:
	target_object = _target
	_evaluate_direction_to_target_and_apply_offset()
	set_direction(direction_to_target)
	
#public void SetTarget(Transform target)
#{
	#targetObject = target;
	#if ((bool)target)
	#{
		#targetObjectCombatant = target.GetComponent<Combatant>();
	#}
	#EvaluateDirectionToTargetAndApplyOffset();
	#SetDirection(_directionToTarget);
#}
#
#public void SetTarget(Vector2 target)
#{
	#_targetPoint = target;
	#EvaluateDirectionToTargetAndApplyOffset();
	#SetDirection(_directionToTarget);
#}
#
#public void SetTarget(Combatant target)
#{
	#targetObject = ((target != null) ? target.Center : null);
	#targetObjectCombatant = target;
	#EvaluateDirectionToTargetAndApplyOffset();
	#SetDirection(_directionToTarget);
#}
#
func activate(delay:float = 0) -> void:
	if not actively_moving and is_instance_valid(self):
		if delay > 0:
			await get_tree().create_timer(delay).timeout
		if not actively_moving:
			actively_moving = true
			velocity = randf_range(min_initial_velocity, max_initial_velocity) * local_forward_vector
			_decide_on_launch_event()

func deactivate() -> void:
	actively_moving = false
	_clear_events_async()

func _clear_events_async() -> void:
	if _clearing:
		return
	_clearing = true
	if get_tree():
		await get_tree().process_frame
	for connection in reach_target.get_connections():
		reach_target.disconnect(connection.callable)
	_clearing = false

func deactivate_and_override_velocity(new_velocity:float) -> void:
	deactivate()
	velocity = new_velocity * direction_to_target

func destroy_after(delay: float) -> void:
	if not is_instance_valid(self):
		return
	if not get_tree():
		return

	await get_tree().create_timer(delay).timeout
	# await 期间节点可能已被别处销毁，必须再检查一次
	if is_instance_valid(self):
		queue_free()
			
func set_direction(dir: Vector2, snap_angle_deg: float = 0.0) -> void:
	if _rotation_steer == null:
		_rotation_steer = Node2D.new()
		_rotation_steer.name = "Steer"
		add_child(_rotation_steer)
	direction_to_target = _snap_to_angle(dir.normalized(), snap_angle_deg)
	if rotate_towards_direction:
		rotation = direction_to_target.angle()
	_rotation_steer.global_rotation = direction_to_target.angle()
	
func _snap_to_angle(dir: Vector2, snap_angle_deg: float) -> Vector2:
	if snap_angle_deg <= 0.0:
		return dir
	var snap_rad:float = deg_to_rad(snap_angle_deg)
	var snapped_angle:float = round(dir.angle() / snap_rad) * snap_rad
	return Vector2.from_angle(snapped_angle)

@abstract
func move(delta:float) -> void
