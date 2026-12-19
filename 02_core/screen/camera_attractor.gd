@tool
extends Node2D
class_name CameraAttractor

enum EffectorType{
	Circle = 0,
	VerticalBandMagnet = 1,
	LockLeft = 2,
	LockRight = 3,
	LockBottom = 4,
	HorizontalBandTunnel = 5
}

const LOCK_DISTANCE:float = 300.0

@export var inner_radius:float = 40.0
@export var outer_radius:float = 120.0
@export var edge_radius:float = 200.0
@export var edge_radius_perpendicular:float = 200.0
@export var offset_vertical:float = 40.0
@export var offset_horizontal:float = 0.0
@export var offset_for_target:Vector2 = Vector2.ZERO
@export var set_x:bool = true
@export var set_y:bool = true
@export_range(0.0, 1.0, 0.01) var max_weight:float = 1.0
@export_range(0.0, 0.5, 0.01) var base_smooth_time:float = 0.16
@export var type:EffectorType = EffectorType.Circle

var _lock_velocity:float = 0.0
var _weight:float = 0.0
var _lookahead_velocity:float = 0.0
var _lookahead_factor: float = 0.0

func _ready() -> void:
	if _should_enact_lock():
		_weight = 1.0
		_lookahead_factor = 0.0
		_lookahead_velocity = 0.0
		_lock_velocity = 0.0
		
func _enter_tree() -> void:
	CameraFollowProxy.register(self)

func _exit_tree() -> void:
	CameraFollowProxy.unregister(self)
	
func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		queue_redraw()
	
func fade_out() -> void:
	var tween := create_tween()
	tween.tween_method(func(v: float) -> void: max_weight = v, max_weight, 0.0, 2.0)
	
func is_y_only() -> bool:
	return type == EffectorType.HorizontalBandTunnel
	
func get_weight(player_pos: Vector2) -> float:
	var offset_pos:Vector2 = global_position + Vector2(offset_horizontal, offset_vertical)
	match type:
		EffectorType.Circle:
			var sq:float = (player_pos - offset_pos).length_squared()
			if sq >= outer_radius * outer_radius:
				return 0.0
			if sq <= inner_radius * inner_radius:
				return max_weight
			_weight = 1.0 - inverse_lerp(inner_radius * inner_radius, outer_radius * outer_radius, sq)
			
		EffectorType.VerticalBandMagnet:
			if not _vertically_inside(player_pos, offset_pos):
				return 0.0
			_evaluate_weight_on_band(player_pos, offset_pos)
			
		EffectorType.LockLeft, EffectorType.LockRight:
			if not _vertically_inside(player_pos, offset_pos):
				return 0.0
			if not _should_enact_lock():
				_evaluate_weight_on_band(player_pos, offset_pos)
			else:
				var smooth_result:Array = Global.smooth_damp(_weight, 1.0, _lock_velocity, base_smooth_time / 2.0)
				_weight = smooth_result[0]
				_lock_velocity = smooth_result[1]
				
		EffectorType.LockBottom:
			if not _horizontally_inside(player_pos, offset_pos):
				return 0.0
			if not _should_enact_lock():
				_evaluate_weight_on_band(player_pos, offset_pos)
			else:
				var smooth_result:Array = Global.smooth_damp(_weight, 1.0, _lock_velocity, base_smooth_time / 2.0)
				_weight = smooth_result[0]
				_lock_velocity = smooth_result[1]
				
		EffectorType.HorizontalBandTunnel:
			if player_pos.x > offset_pos.x + edge_radius \
					or player_pos.x < offset_pos.x - edge_radius:
				return 0.0
			var dist := absf(player_pos.y - offset_pos.y)
			if dist >= edge_radius_perpendicular:
				return 0.0
			if dist >= outer_radius:
				return max_weight
			if dist <= inner_radius:
				return 0.0
			_evaluate_weight_on_band(player_pos, offset_pos)
		_:
			push_error("Unknown EffectorType: %d" % type)
			return 0.0

	return _weight * max_weight
	
func get_magnetized_position(proxy_pos: Vector2) -> Vector2:
	var b: Vector2 = global_position
	var num := 1.0

	if (type == EffectorType.LockLeft or type == EffectorType.LockRight) \
			and not _should_enact_lock():
		var facing:int = LevelManager.player.facing_direction
		if (type == EffectorType.LockLeft and facing >= 0) \
				or (type == EffectorType.LockRight and facing < 0):
			var smooth_result:Array = Global.smooth_damp(_lookahead_factor, 1.0, _lookahead_velocity, base_smooth_time * 0.5)
			_lookahead_factor = smooth_result[0]
			_lookahead_velocity = smooth_result[1]
		else:
			var smooth_result:Array = Global.smooth_damp(_lookahead_factor, 0.0, _lookahead_velocity, base_smooth_time * 4.0)
			_lookahead_factor = smooth_result[0]
			_lookahead_velocity = smooth_result[1]
		num -= _lookahead_factor
	elif type == EffectorType.HorizontalBandTunnel:
		b = global_position + offset_for_target

	if not set_x:
		b.x = proxy_pos.x
	if not set_y:
		b.y = proxy_pos.y

	return proxy_pos.lerp(b, num)
	
func _should_enact_lock() -> bool:
	if not is_instance_valid(LevelManager.player):
		return false
	var player_pos:Vector2 = LevelManager.player.global_position
	var offset_pos:Vector2 = global_position + Vector2(offset_horizontal, offset_vertical)

	if type == EffectorType.LockRight \
			and player_pos.x > offset_pos.x \
			and player_pos.x < offset_pos.x + LOCK_DISTANCE \
			and _vertically_inside(player_pos, offset_pos):
		return true

	if type == EffectorType.LockLeft \
			and player_pos.x < offset_pos.x \
			and player_pos.x > offset_pos.x - LOCK_DISTANCE \
			and _vertically_inside(player_pos, offset_pos):
		return true

	if type == EffectorType.LockBottom \
			and player_pos.y < offset_pos.y \
			and player_pos.y > offset_pos.y - LOCK_DISTANCE:
		return _horizontally_inside(player_pos, offset_pos)

	return false
	
func _horizontally_inside(player_pos:Vector2, offset_pos:Vector2) -> bool:
	return player_pos.x > offset_pos.x - edge_radius \
		and player_pos.x < offset_pos.x + edge_radius

func _vertically_inside(player_pos:Vector2, offset_pos:Vector2) -> bool:
	return player_pos.y > offset_pos.y - edge_radius \
		and player_pos.y < offset_pos.y + edge_radius

func _evaluate_weight_on_band(player_pos: Vector2, offset_pos: Vector2) -> void:
	match type:
		EffectorType.LockBottom:
			var value := absf(player_pos.y - offset_pos.y)
			var smooth_result:Array = Global.smooth_damp(_weight, 1.0 - inverse_lerp(inner_radius, outer_radius, value), _lock_velocity, base_smooth_time)
			_weight = smooth_result[0]
			_lock_velocity = smooth_result[1]
		EffectorType.HorizontalBandTunnel:
			var value := absf(player_pos.y - offset_pos.y)
			var smooth_result:Array = Global.smooth_damp(_weight, inverse_lerp(inner_radius, outer_radius, value), _lock_velocity, base_smooth_time)
			_weight = smooth_result[0]
			_lock_velocity = smooth_result[1]
		_:
			var value := absf(player_pos.x - offset_pos.x)
			var smooth_result:Array = Global.smooth_damp(_weight, 1.0 - inverse_lerp(inner_radius, outer_radius, value), _lock_velocity, base_smooth_time)
			_weight = smooth_result[0]
			_lock_velocity = smooth_result[1]
			
# ======================= 绘制（对应 OnDrawGizmos）=======================
func _draw() -> void:
	# _Draw 使用节点本地坐标，直接用相对偏移即可
	var vec := Vector2(offset_horizontal, offset_vertical)

	match type:
		EffectorType.Circle:
			var white := Color(1, 1, 1, 0.25)
			if inner_radius > 0.0:
				draw_arc(vec, inner_radius, 0.0, TAU, 64, white, 1.0, true)
			draw_arc(vec, outer_radius, 0.0, TAU, 64, white, 1.0, true)
			return

		EffectorType.VerticalBandMagnet:
			var green_half := Color(0, 1, 0, 0.5)
			var right := vec + Vector2(outer_radius, 0)
			var left := vec + Vector2(-outer_radius, 0)

			draw_line(vec + Vector2(0, edge_radius), left + Vector2(0, edge_radius), green_half)
			draw_line(vec + Vector2(0, edge_radius), right + Vector2(0, edge_radius), green_half)
			draw_line(vec + Vector2(0, -edge_radius), right + Vector2(0, -edge_radius), green_half)
			draw_line(vec + Vector2(0, -edge_radius), left + Vector2(0, -edge_radius), green_half)
			draw_line(vec + Vector2(inner_radius, -edge_radius),
					vec + Vector2(inner_radius, edge_radius), green_half)
			draw_line(vec + Vector2(-inner_radius, -edge_radius),
					vec + Vector2(-inner_radius, edge_radius), green_half)
			draw_line(left + Vector2(0, edge_radius), left + Vector2(0, -edge_radius), green_half)
			draw_line(right + Vector2(0, edge_radius), right + Vector2(0, -edge_radius), green_half)
			return

		EffectorType.HorizontalBandTunnel:
			var v4 := vec + Vector2(edge_radius, edge_radius_perpendicular)
			var v5 := vec + Vector2(-edge_radius, edge_radius_perpendicular)
			var v6 := vec + Vector2(-edge_radius, -edge_radius_perpendicular)
			var v7 := vec + Vector2(edge_radius, -edge_radius_perpendicular)
			draw_line(v4, v5, Color.BLUE)
			draw_line(v5, v6, Color.BLUE)
			draw_line(v6, v7, Color.BLUE)
			draw_line(v7, v4, Color.BLUE)

			var v8 := vec + Vector2(-edge_radius, outer_radius)
			var v9 := vec + Vector2(edge_radius, outer_radius)
			var v10 := vec + Vector2(edge_radius, -outer_radius)
			var v11 := vec + Vector2(-edge_radius, -outer_radius)
			draw_line(v8, v9, Color.CYAN)
			draw_line(v9, v10, Color.CYAN)
			draw_line(v10, v11, Color.CYAN)
			draw_line(v11, v8, Color.CYAN)

			var v12 := vec + Vector2(-edge_radius, inner_radius)
			var v13 := vec + Vector2(edge_radius, inner_radius)
			var v14 := vec + Vector2(edge_radius, -inner_radius)
			var v15 := vec + Vector2(-edge_radius, -inner_radius)
			draw_line(v12, v13, Color.GREEN)
			draw_line(v13, v14, Color.GREEN)
			draw_line(v14, v15, Color.GREEN)
			draw_line(v15, v12, Color.GREEN)
			return

		EffectorType.LockLeft, EffectorType.LockRight:
			var v16 := vec + Vector2(300.0 if type == EffectorType.LockRight else -300.0, 0)
			if inner_radius > 0.0:
				var xx := inner_radius if type == EffectorType.LockLeft else -inner_radius
				draw_line(vec + Vector2(xx, edge_radius),
						vec + Vector2(xx, -edge_radius), Color.GREEN)
			draw_line(vec + Vector2(0, edge_radius), vec + Vector2(0, -edge_radius), Color.GREEN)
			draw_line(vec + Vector2(0, edge_radius), v16 + Vector2(0, edge_radius), Color.GREEN)
			draw_line(vec + Vector2(0, -edge_radius), v16 + Vector2(0, -edge_radius), Color.GREEN)
			draw_line(v16 + Vector2(0, -edge_radius), v16 + Vector2(0, edge_radius), Color.GREEN)

			var v17 := vec + Vector2(-outer_radius if type == EffectorType.LockRight else outer_radius, 0)
			var green_half := Color(0, 1, 0, 0.5)
			draw_line(vec + Vector2(0, edge_radius), v17 + Vector2(0, edge_radius), green_half)
			draw_line(vec + Vector2(0, -edge_radius), v17 + Vector2(0, -edge_radius), green_half)
			draw_line(v17 + Vector2(0, edge_radius), v17 + Vector2(0, -edge_radius), green_half)

			var _position := global_position
			if type == EffectorType.LockRight:
				_position.x += 210.0
			if type == EffectorType.LockLeft:
				_position.x -= 210.0
			draw_arc(_position + Vector2(0, -25), 5.0, 0.0, TAU, 32, Color.RED, 1.0, true)
			draw_line(_position + Vector2(0, -25), position + Vector2(0, 25), Color.RED)
			draw_arc(_position + Vector2(0, 25), 5.0, 0.0, TAU, 32, Color.RED, 1.0, true)

		EffectorType.LockBottom:
			var v18 := vec + Vector2(0, -300.0)
			draw_line(vec + Vector2(-edge_radius, inner_radius),
					vec + Vector2(edge_radius, inner_radius), Color.GREEN)
			draw_line(vec + Vector2(-edge_radius, 0), vec + Vector2(edge_radius, 0), Color.GREEN)
			draw_line(vec + Vector2(-edge_radius, 0), v18 + Vector2(-edge_radius, 0), Color.GREEN)
			draw_line(vec + Vector2(edge_radius, 0), v18 + Vector2(edge_radius, 0), Color.GREEN)
			draw_line(v18 + Vector2(-edge_radius, 0), v18 + Vector2(edge_radius, 0), Color.GREEN)

			var v19 := vec + Vector2(0, outer_radius)
			var green_half := Color(0, 1, 0, 0.5)
			draw_line(vec + Vector2(-edge_radius, 0), v19 + Vector2(-edge_radius, 0), green_half)
			draw_line(vec + Vector2(edge_radius, 0), v19 + Vector2(edge_radius, 0), green_half)
			draw_line(v19 + Vector2(-edge_radius, 0), v19 + Vector2(edge_radius, 0), green_half)

			var position2 := Vector2(0, -130)
			draw_arc(position2 + Vector2(-25, 0), 5.0, 0.0, TAU, 32, Color.RED, 1.0, true)
			draw_line(position2 + Vector2(-25, 0), position2 + Vector2(25, 0), Color.RED)
			draw_arc(position2 + Vector2(25, 0), 5.0, 0.0, TAU, 32, Color.RED, 1.0, true)
