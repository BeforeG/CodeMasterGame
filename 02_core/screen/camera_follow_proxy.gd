extends Node2D
class_name CameraFollowProxy

static var instance:CameraFollowProxy

@export var follow_player:bool = true
@export var follow_smooth_time:float = 0.01
@export var y_curve_factor:float = 1.0
@export var lookahead_time:float = 0.2
@export var max_lookahead:float = 5.0
@export var lookahead_reverse_rate:float = 0.33
@export var lookahead_reversal_vel_threshold:float = 1.0

var _prev_target_pos:Vector2 = Vector2.ZERO
var _lookahead_offset:Vector2 = Vector2.ZERO
var _held_desired_offset:Vector2 = Vector2.ZERO
var _lookahead_offset_velocity:Vector2 = Vector2.ZERO
var _stable_dir:int = 0
var _candidate_dir:int = 0
var _candidate_timer:float = 0.0 
var _player:Node2D
var _attractors:Array[CameraAttractor] = []

var base_x_damping:float = 0.0
var base_y_damping:float = 0.0

var _just_teleported:bool = false
var _total_attractor_weight:float = 0.0
var last_valid:Vector2 = Vector2.ZERO
var _ignore_all_effectors:bool = false

var final_offset:Vector2 = Vector2.ZERO

static func get_follow_player() -> bool:
	if instance != null and is_instance_valid(instance):
		return instance.follow_player
	return true
	
static func set_follow_player(value: bool) -> void:
	if instance != null and is_instance_valid(instance):
		instance.follow_player = value

func _enter_tree() -> void:
	if is_instance_valid(instance) and instance != self:
		push_error("CameraFollowProxy 只能有一个实例")
		queue_free()
		return
	instance = self
	process_physics_priority = 110 #设置优先级，最后处理
	_attractors.clear()

func _ready() -> void:
	last_valid = global_position
	if LevelManager.is_main_menu:
		set_physics_process(false)
		return
	_player = LevelManager.player
	#_player = get_tree().get_first_node_in_group("Player")
	if _player == null:
		push_error("CameraFollowProxy: LevelManager.player 为空")
		set_physics_process(false)
		return
	_prev_target_pos = _player.global_position
	if not EventBus.player_died.is_connected(on_player_died):
		EventBus.player_died.connect(on_player_died)
	var camera:Node2D = get_node_or_null("Camera2D")
	if camera and camera is Camera2D:	
		EventBus.camera_activated.emit(camera)

func _exit_tree() -> void:
	if instance == self:
		instance = null

static func reset_follow() -> void:
	if instance != null and is_instance_valid(instance):
		instance._reset_follow_internal()

func _reset_follow_internal() -> void:
	_just_teleported = true
	
func _get_blended_pos() -> Vector2:
	var blended_pos:Vector2 = _player.global_position + final_offset
	_total_attractor_weight = 0
	for i in range(_attractors.size() - 1, -1, -1):
		var attractor:CameraAttractor = _attractors[i]
		if not is_instance_valid(attractor):
			_attractors.remove_at(i)
			continue
		var weight:float = attractor.get_weight(_player.global_position) 
		if weight <= 0: continue
		_total_attractor_weight += weight
		var magnetized_pos:Vector2 = attractor.get_magnetized_position(global_position)
		if is_valid(magnetized_pos):
			if not attractor.is_y_only():
				blended_pos.x = lerpf(blended_pos.x, magnetized_pos.x, weight)
			var p:float = lerpf(1.0, 2.0, weight)
			var t:float = 1.0 - pow(1.0 - weight, p)
			blended_pos.y = lerpf(blended_pos.y, magnetized_pos.y, t)
	return blended_pos
	
func is_valid(v:Vector2) -> bool:
	return is_finite(v.x) and is_finite(v.y)

func _physics_process(delta: float) -> void:
	if not is_valid(global_position):
		global_position = last_valid
		#LevelManager.VCam.PreviousStateIsValid = false;
	else:
		last_valid = global_position
	if not follow_player:
		return
	var blended_pos:Vector2 = _get_blended_pos()
	if _just_teleported:
		global_position = blended_pos
		_prev_target_pos = blended_pos
		_held_desired_offset = Vector2.ZERO
		_lookahead_offset_velocity = Vector2.ZERO
		_just_teleported = false
		return
	var frame_time:float = maxf(delta, 0.0001)
	var velocity:Vector2 = (blended_pos - _prev_target_pos) / frame_time
	_prev_target_pos = blended_pos
	if not is_valid(velocity):
		velocity = Vector2.ZERO
	var num2:float = 1.0 - _total_attractor_weight
	var desired_lookahead:Vector2 = velocity * num2
	desired_lookahead.y = 0.0
	desired_lookahead = desired_lookahead.limit_length(max_lookahead)
	
	var num3:int = 0
	var x:float = velocity.x
	if absf(x) > lookahead_reversal_vel_threshold:
		num3 = 1 if x > 0.0 else -1
		
	if num3 != 0 and num3 != _stable_dir:
		_candidate_dir = num3
		_candidate_timer += frame_time
		if _candidate_timer >= 0.8:
			_stable_dir = _candidate_dir
			_candidate_timer = 0.0		
	else:
		_candidate_dir = 0
		_candidate_timer = 0.0
		
	var smooth_time:float = lookahead_time * lookahead_reverse_rate if _candidate_dir != 0 and _candidate_timer > 0.0 else lookahead_time
	
	if absf(desired_lookahead.x) > absf(_held_desired_offset.x):
		_held_desired_offset = desired_lookahead
	else:
		_held_desired_offset = _held_desired_offset.move_toward(desired_lookahead, 20.0 * frame_time)
	var smooth_result:Array = Global.smooth_damp_vector2(
		_lookahead_offset, 
		_held_desired_offset, 
		_lookahead_offset_velocity, 
		smooth_time, 
		INF, 
		frame_time)
	_lookahead_offset = smooth_result[0]
	_lookahead_offset_velocity = smooth_result[1]

	var target_pos:Vector2 = blended_pos + _lookahead_offset * clampf(1.0 - _total_attractor_weight * 1.2, 0.0, 1.0)
	if not is_valid(target_pos):
		target_pos = blended_pos
	var rate:float = 1.0 / maxf(follow_smooth_time, 0.0001)
	var t:float = 1.0 - exp(-rate * maxf(frame_time, 1e-5))
	var new_pos:Vector2 = global_position.lerp(target_pos, t)
	if is_valid(new_pos):
		global_position = new_pos

static func register(attractor:CameraAttractor) -> void:
	if is_instance_valid(instance) and not instance._ignore_all_effectors:
		if not instance._attractors.has(attractor):
			instance._attractors.append(attractor)

static func unregister(attractor:CameraAttractor) -> void:
	if is_instance_valid(instance):
		instance._attractors.erase(attractor)

func on_player_died(_event:Object = null) -> void:
	_attractors.clear()
	_ignore_all_effectors = true
	
func reset_effectors() -> void:
	_ignore_all_effectors = false
	_attractors.clear()
	_just_teleported = true
