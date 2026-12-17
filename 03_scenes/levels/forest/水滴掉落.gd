extends Node2D

## 水滴的初始大小（如果太大，把这个改小，比如 0.2）
@export var start_scale: float = 0.2
## 落地前变大的最终大小（是初始大小的倍数，比如 1.5 就是变大 1.5 倍）
@export var end_scale_multiplier: float = 1.5
## 下落时长（越小掉得越快）
@export var fall_time: float = 0.5

@onready var drop: Sprite2D = $Drop
@onready var splash: GPUParticles2D = $Splash
@onready var timer: Timer = $Timer
@onready var ray: RayCast2D = $RayCast2D

var _start_y: float
var _falling := false

func _ready() -> void:
	_start_y = drop.position.y
	drop.visible = false
	splash.emitting = false
	splash.one_shot = true
	
	# 设置初始缩放
	drop.scale = Vector2.ONE * start_scale
	
	timer.timeout.connect(_on_timer_timeout)
	timer.start()

func _on_timer_timeout() -> void:
	if _falling:
		return
	_drop()

func _drop() -> void:
	_falling = true
	drop.visible = true
	drop.position.y = _start_y
	drop.scale = Vector2.ONE * start_scale
	
	# 1. 用射线检测真实地面高度
	ray.force_raycast_update()
	var hit_ground_y: float = 240.0 # 兜底高度
	if ray.is_colliding():
		# 获取碰撞点的全局坐标
		var hit_point = ray.get_collision_point()
		# 转换为 WaterDrop 的局部坐标（因为 waterdrop 可能不在 (0,0)）
		hit_ground_y = to_local(hit_point).y
	else:
		print("射线没打到地面！请检查 RayCast2D 长度或掩码")

	# 2. 开始下落动画
	var t := create_tween()
	t.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN) # 加速下落
	t.tween_property(drop, "position:y", hit_ground_y, fall_time)
	
	# 3. 同时变大
	var final_scale = start_scale * end_scale_multiplier
	t.parallel().tween_property(drop, "scale", Vector2.ONE * final_scale, fall_time)
	
	# 4. 等待下落完成
	await t.finished

	drop.visible = false
	_splash(hit_ground_y)
	_falling = false

func _splash(ground_y: float) -> void:
	splash.position = Vector2(drop.position.x, ground_y)
	
	# 非常重要：粒子节点的 emitting 设为 false 时，重启才能生效
	splash.restart() 
	splash.emitting = true
