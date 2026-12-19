#extends CollisionShape2D
#
#@onready var wall_raycast_face: RayCast2D = %WallRaycastFace      #14px
#@onready var wall_raycast_back: RayCast2D = %WallRaycastBack      #10px
#
#var player:Player
#
#var _last_touch_time:float = 0.0
#var _last_near_time:float  = 0.0
#var _leeway:float = 0.1
#
#func _ready() -> void:
#	player = get_parent() as Player
#
#func _physics_process(delta: float) -> void:
#	var collision_point:Vector2 = Vector2.INF
#	var distance:float = INF
#	
#	if wall_raycast_face.is_colliding():
#		collision_point = wall_raycast_face.get_collision_point()
#		distance = wall_raycast_face.global_position.distance_to(collision_point)
#		if distance <= 10.0:
#			player.touching_wall = true
#			_last_touch_time = _leeway
#		elif _last_touch_time < 0.0:
#			player.touching_wall = false
#		_last_near_time = _leeway
#		player.nearby_wall_position = collision_point
#		player.near_wall = true
#	elif wall_raycast_back.is_colliding():
#		collision_point = wall_raycast_back.get_collision_point()
#		distance = wall_raycast_back.global_position.distance_to(collision_point)
#		if distance <= 10.0:
#			player.touching_wall = true
#			_last_touch_time = _leeway
#		elif _last_touch_time < 0.0:
#			player.touching_wall = false
#		_last_near_time = _leeway
#		player.nearby_wall_position = collision_point
#		player.near_wall = true	
#	else:
#		if _last_touch_time < 0.0:
#			player.touching_wall = false	
#		if _last_near_time < 0.0:
#			player.near_wall = false	
#			
#	_last_touch_time -= delta
#	_last_near_time -= delta
#	
### 检测左下角
#func is_bottom_left_on_floor() -> bool:
#	if not shape is RectangleShape2D:
#		return true # 若不是矩形，默认返回安全（不触发防坠落）
#		
#	var rect_size = shape.size * global_scale
#	var inset = 1.0 # 向内收缩 1 像素防抖
#	
#	# 左下角偏移 (X为负，Y为正)
#	var x_offset = -(rect_size.x / 2.0) + inset
#	var y_offset = (rect_size.y / 2.0) - inset
#	
#	var check_pos = global_position + Vector2(x_offset, y_offset)
#	return _is_point_on_floor(check_pos)
#
### 检测右下角
#func is_bottom_right_on_floor() -> bool:
#	if not shape is RectangleShape2D:
#		return true	
#	var rect_size = shape.size * global_scale
#	var inset = 1.0
#	
#	# 右下角偏移 (X为正，Y为正)
#	var x_offset = (rect_size.x / 2.0) - inset
#	var y_offset = (rect_size.y / 2.0) - inset
#	
#	var check_pos = global_position + Vector2(x_offset, y_offset)
#	return _is_point_on_floor(check_pos)
#
## 内部私有函数：执行物理点查询
#func _is_point_on_floor(check_pos: Vector2) -> bool:
#	var space_state = get_world_2d().direct_space_state
#	var query = PhysicsPointQueryParameters2D.new()
#	query.position = check_pos
#	
#	query.collision_mask = player.collision_mask 
#	
#	var result = space_state.intersect_point(query)
#	return not result.is_empty()
