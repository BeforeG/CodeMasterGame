@abstract
extends Node2D
class_name ProjectileBase

signal launch
signal reach_target

const REACH_THRESHOLD_SQR:int = 64
const REACH_VEL_FACTOR_SQR:float = 0.0001

var aoe:AreaOfEffect
var target_object:Node2D
#var target_cbject_combatant::Node2D
var reach_distance_threshold_multiplier:float = 1

var actively_moving:bool
var rotate_towards_direction:bool 
var flip_towards_direction:bool

var chance_of_on_launch_effect:float = 100.0
var min_initial_velocity:float = 0
var max_initial_velocity:float = 2000.0

var _target_point:Vector2
var _target_offset:Vector2
var _diff:Vector2
var direction_to_target:Vector2
var _transform:Transform2D
var rotation_steer:Transform2D

var source_last_position:Vector2:
	get:
		if not source:
			return source_last_position
		source_last_position = source.global_position
		return source_last_position

var body:RigidBody2D
var gravity_scale:float:
	get:
		return body.gravity_scale

#public MinMaxRange InitialSpeed
#{
	#get
	#{
		#return initialVelocity;
	#}
	#set
	#{
		#initialVelocity = value;
	#}
#}

var velocity:Vector2:
	get:
		return body.linear_velocity
	set(value):
		body.linear_velocity = value

var local_forward_vector:Vector2
#public Vector2 LocalForwardVector => _rotationSteer.up;

var source:Node2D
#public Transform Source { get; set; }

var caster:Character
#public Combatant Caster { get; set; }
var target:Node2D:
	get:
		return target_object
#public Transform Target => targetObject;

func _ready() -> void:
	#_transform = base.transform;
	#Transform transform = new GameObject(base.name + "_steer").transform;
	#transform.SetParent(_transform, worldPositionStays: false);
	#_rotationSteer = transform;
	if not body:
		body = get_node_or_null("RigidBody2D")
	if not aoe:
		aoe = get_node_or_null("AreaOfEffect")
	if actively_moving:
		_evaluate_direction_to_target_and_apply_offset()
		velocity = randf_range(min_initial_velocity, max_initial_velocity) * local_forward_vector
		#Velocity = initialVelocity.GetRandomValue() * LocalForwardVector;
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
	if body.gravity_scale > 0: ##TODO 这是是不是要调整符号
		actively_moving = false
		return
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
	if _transform:
		if target_object:
			_target_point = target_object.global_position
		elif _target_point == Vector2.ZERO:
			pass
		#else if (_targetPoint == Vector2.zero)
		#{
			#_targetPoint = (Vector2)base.transform.position + LocalForwardVector * 1000f;
		#}
		_target_point += _target_offset
		#_diff = _targetPoint - (Vector2)_transform.position;
		#_directionToTarget = _diff.normalized;


#private IEnumerator ActivateTimer(float delay = 0f)
#{
	#if (delay != 0f)
	#{
		#yield return new WaitForSeconds(delay);
	#}
	#if (!activelyMoving)
	#{
		#activelyMoving = true;
		#Velocity = initialVelocity.GetRandomValue() * LocalForwardVector;
		#DecideOnLaunchEvent();
	#}
#}
#
#public void SetSrcLastPosition(Vector2 v)
#{
	#_sourceLastPosition = v;
#}

@abstract
func move(delta:float) -> void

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
	if not actively_moving:
		pass
#public void Activate(float delay = 0f)
#{
	#if (!activelyMoving && base.gameObject.activeInHierarchy)
	#{
		#StartCoroutine(ActivateTimer(delay));
	#}
#}
#
#public void Deactivate()
#{
	#activelyMoving = false;
	#StartCoroutine(ClearEvents());
	#IEnumerator ClearEvents()
	#{
		#yield return null;
		#onReachTarget.Clear();
	#}
#}
#
#public void DeactivateAndOverrideVelocity(float newVel)
#{
	#Deactivate();
	#Velocity = newVel * _directionToTarget;
#}
#
#public void DestroyAfter(float delay)
#{
	#if ((bool)base.gameObject)
	#{
		#Object.Destroy(base.gameObject, delay);
	#}
#}
#
func set_direction(dir:Vector2, snapAngle:float = 0) -> void:
	pass
#public void SetDirection(Vector2 dir, float snapAngle = 0f)
#{
	#if (!_rotationSteer)
	#{
		#Transform transform = new GameObject(base.name + "_steer").transform;
		#transform.SetParent(_transform, worldPositionStays: false);
		#_rotationSteer = transform;
	#}
	#_directionToTarget = dir.normalized.SnapTo(snapAngle);
	#if (rotateTowardsDirection)
	#{
		#base.transform.up = _directionToTarget;
	#}
	#_rotationSteer.up = _directionToTarget;
#}
#}
#}
