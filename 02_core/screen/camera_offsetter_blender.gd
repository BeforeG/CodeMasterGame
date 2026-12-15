extends Node
class_name CameraOffsetterBlender

static var instance:CameraOffsetterBlender = null

@export var base_offset:Vector2 = Vector2.ZERO
@export var smooth_time:float = 0.25
@export_range(0.0, 10.0, 0.01) var fall_cancel_factor: float = 1.0
# 推荐用导出路径明确指定 CameraFollowProxy
@export var proxy_path: NodePath = ^"CameraFollowProxy"

var _proxy:CameraFollowProxy
var _current_offset:Vector2 = Vector2.ZERO
var _offset_velocity:Vector2 = Vector2.ZERO
var offsetters:Array[CameraOffsetter] = []
var _ignore_all_effectors:bool = false
var _prev_player_y:float = 0.0
var _has_prev:bool = false

var _is_duplicate: bool = false

func _enter_tree() -> void:
	if is_instance_valid(instance) and instance != self:
		push_error("CameraOffsetterBlender 只能有一个实例")
		_is_duplicate = true
		queue_free()
		return
	instance = self
	process_physics_priority = 100
	offsetters.clear()
	
func _exit_tree() -> void:
	if instance == self:
		instance = null

func _ready() -> void:
	if _is_duplicate:
		return
	_proxy = get_node_or_null(proxy_path) as CameraFollowProxy
	if _proxy == null:
		_proxy = get_parent() as CameraFollowProxy
	if _proxy == null:
		push_error("CameraOffsetterBlender: 找不到 CameraFollowProxy")
		set_physics_process(false)
		return
	if not EventBus.player_died.is_connected(on_player_died):
		EventBus.player_died.connect(on_player_died)

func on_player_died(_event:Object = null) -> void:
	offsetters.clear()
	_ignore_all_effectors = true

func _physics_process(delta: float) -> void:
	if _is_duplicate or _proxy == null:
		return
	var player = LevelManager.player
	if player == null or player.center == null:
		return
	var player_pos:Vector2 = player.center.global_position
	if not _has_prev:
		_prev_player_y = player_pos.y
		_has_prev = true
	var offset:Vector2 = base_offset
	var num:float = 1.0
	for i in range(offsetters.size() - 1, -1, -1):
		var offsetter: CameraOffsetter = offsetters[i]
		if not is_instance_valid(offsetter):
			offsetters.remove_at(i)
			continue
		var weight:float = offsetter.evaluate_weight(player_pos)
		if weight > 0.0:
			offset += offsetter.desired_offset * weight
			num += weight
	var target_offset:Vector2 = offset / num
	
	var dy:float = player_pos.y - _prev_player_y
	_prev_player_y = player_pos.y
	var flag:bool = false
	if dy > 0.0:
		var diff_y:float = target_offset.y - _current_offset.y
		if diff_y > 0:
			var cancel:float = minf(dy * fall_cancel_factor, maxf(0.0, diff_y))
			if cancel > 0.0:
				_current_offset.y += cancel
				_offset_velocity.y = 0.0
				flag = true
		
	var result_x:Array = Global.smooth_damp(_current_offset.x, target_offset.x, _offset_velocity.x, smooth_time, delta)
	_current_offset.x = result_x[0]
	_offset_velocity.x = result_x[1]
	
	if not flag:
		var result_y:Array = Global.smooth_damp(_current_offset.y, target_offset.y, _offset_velocity.y, smooth_time, delta)
		_current_offset.y = result_y[0]
		_offset_velocity.y = result_y[1]
		
	_proxy.final_offset = _current_offset
	
static func register(offsetter: CameraOffsetter) -> void:
	if not is_instance_valid(instance):
		return
	if instance._ignore_all_effectors:
		return
	if not instance.offsetters.has(offsetter):
		instance.offsetters.append(offsetter)

static func unregister(offsetter: CameraOffsetter) -> void:
	if not is_instance_valid(instance):
		return

	if instance.offsetters.has(offsetter):
		instance.offsetters.erase(offsetter)
		
func reset_effectors() -> void:
	_ignore_all_effectors = false
	_has_prev = false
	_prev_player_y = 0.0
	offsetters.clear()
