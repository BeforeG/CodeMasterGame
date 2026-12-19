extends Node2D
class_name WallClingDetector

# --- 常量 ---
const LEEWAY:float = 0.1
const WALL_JUMPABLE_DISTANCE:float = 14.0
const WALL_CLIMBABLE_DISTANCE:float = 10.0

# --- 状态 ---
var _player:Player
var _last_valid_time_touch:float = 0.0
var _last_valid_time_nearby:float = 0.0

func _ready() -> void:
	_player = LevelManager.player
	# 若 LevelManager.player 在 autoload 之后才注册，可改为延迟取：
	# if _player == null:
	#     await get_tree().process_frame
	#     _player = LevelManager.player

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_player):
		return

	var center_pos:Vector2 = _player.center.global_position
	var facing:Vector2 = _player.facing_vector

	var origin:Vector2 = center_pos + Vector2(0.0, 10.0)

	# 第一根射线：面向方向，14 像素
	var hit_facing:Dictionary = _raycast_for_default(origin, facing, WALL_JUMPABLE_DISTANCE)
	var hit_opposite: Dictionary = {}

	# 面向方向没命中时，反方向再试一次，10 像素
	if hit_facing.is_empty():
		hit_opposite = _raycast_for_default(origin, -facing, WALL_CLIMBABLE_DISTANCE)

	if not hit_facing.is_empty():
		_handle_hit(hit_facing, origin)
	elif not hit_opposite.is_empty():
		_handle_hit(hit_opposite, origin)
	else:
		if _leeway_passed_touch():
			_player.touching_wall = false
		if _leeway_passed_nearby():
			_player.near_wall = false

func _handle_hit(hit: Dictionary, origin: Vector2) -> void:
	var hit_dist: float = origin.distance_to(hit.position)

	if hit_dist <= WALL_CLIMBABLE_DISTANCE:
		_player.touching_wall = true
		_last_valid_time_touch = _now()
	elif _leeway_passed_touch():
		_player.touching_wall = false

	_last_valid_time_nearby = _now()
	_player.nearby_wall_pos = hit.position
	_player.near_wall = true

func _leeway_passed_touch() -> bool:
	return _last_valid_time_touch + LEEWAY < _now()

func _leeway_passed_nearby() -> bool:
	return _last_valid_time_nearby + LEEWAY < _now()

func _now() -> float:
	return Time.get_ticks_msec() / 1000.0

func _raycast_for_default(from:Vector2, direction:Vector2, distance:float) -> Dictionary:
	if direction == Vector2.ZERO:
		return {}
	var space_state := get_world_2d().direct_space_state
	var to:Vector2 = from + direction.normalized() * distance
	var query := PhysicsRayQueryParameters2D.create(from, to, Global.layer_from_name("Default"))
	return space_state.intersect_ray(query)
