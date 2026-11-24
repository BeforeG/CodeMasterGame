extends Area2D

@export var speed := 600.0          # 下落速度 px/s
@export var life := 3.0             # 最长存活时间（防止飞出屏幕不消失）

var _life := 0.0

func _ready() -> void:
	# 监听与其他物理物体的碰撞
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	position.y += speed * delta
	_life += delta
	if _life >= life:
		queue_free()

func _on_body_entered(_body: Node2D) -> void:
	# 打到了 StaticBody2D / CharacterBody2D / RigidBody2D 等
	# 这里可以播放溅水粒子，然后销毁
	queue_free()

func _on_area_entered(_area: Area2D) -> void:
	# 打到了另一个 Area2D（比如 Enemy 的受击区）
	queue_free()
