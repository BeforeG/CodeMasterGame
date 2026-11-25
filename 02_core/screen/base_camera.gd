extends Camera2D

var target: Node2D
var _following: bool = false
var _last_target_position:Vector2 = Vector2.ZERO
var camera_marker: ColorRect

func _ready() -> void:
	EventBus.dialog_start.connect(on_dialog_start)
	EventBus.dialog_end.connect(on_dialog_end)
	camera_marker = get_node_or_null("CameraMarker")
	
func set_target(_target:Node2D) -> void:
	target = _target
	if target: _following = true
	if _following:
		_last_target_position = target.global_position
		global_position = _follow_position()
		#EventBus.camera_activated.emit(self)

func _process(_delta: float) -> void:
	if _following:
		global_position = _follow_position()
	if camera_marker:
		camera_marker.global_position = global_position

func on_dialog_start(player:Node2D, npc:Node2D, duration:float = 0.6) -> void:
	_following = false
	var mid := Vector2((player.global_position.x + npc.global_position.x) * 0.5, global_position.y)
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(self, "global_position", mid, duration)
	await t.finished
	
func on_dialog_end(duration: float = 0.6) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(self, "global_position", _follow_position(), duration)
	await t.finished
	_following = true
		
func _follow_position() -> Vector2:	
	if not is_inside_tree():
		return Vector2.ZERO
	#if is_instance_valid(target): 
		#return Vector2.ZERO
	var new_target_position:Vector2 = target.global_position
	if _last_target_position == new_target_position: return global_position
	# 获取屏幕大小(假设你的项目设置里是 viewport 大小)
	var viewport_size:Vector2 = get_viewport_rect().size
	# 计算屏幕的半宽和半高 (基于 anchor_mode 为 DRAG_CENTER)
	var half_screen:Vector2 = viewport_size / 2.0
	#print(viewport_size, half_screen)
	# 【水平死区计算】
	if drag_horizontal_enabled:
		# 原生 Margin 是 0~1 的比例，转化为像素距离
		var left_dist:float = drag_left_margin * viewport_size.x
		var right_dist:float = drag_right_margin * viewport_size.x
		
		# 获取死区的绝对边界
		var left_bound:float = global_position.x - half_screen.x + left_dist
		var right_bound:float = global_position.x + half_screen.x - right_dist
		
		# 加上 Offset 的修正
		var target_x:float = target.global_position.x
		
		# 超出左边死区
		if target_x < left_bound:
			new_target_position.x -= (left_bound - target_x)
		# 超出右边死区
		elif target_x > right_bound:
			new_target_position.x += (target_x - right_bound)

	# 【垂直死区计算】（同理）
	if drag_vertical_enabled:
		var top_dist:float = drag_top_margin * viewport_size.y
		var bottom_dist:float = drag_bottom_margin * viewport_size.y
		
		var top_bound:float = global_position.y - half_screen.y + top_dist
		var bottom_bound:float = global_position.y + half_screen.y - bottom_dist
		
		var target_y:float = target.global_position.y
		
		if target_y < top_bound:
			new_target_position.y -= (top_bound - target_y)
		elif target_y > bottom_bound:
			new_target_position.y += (target_y - bottom_bound)
			
	#return (new_pos + offset).ceil()	
	#print(new_target_position + offset)
	return (new_target_position + offset)
	
