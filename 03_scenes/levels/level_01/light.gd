extends Node2D

@onready var light1: Sprite2D = $Light1
@onready var light2: Sprite2D = $Light2
@onready var light3: Sprite2D = $Light3

func _ready() -> void:
	# 强制重置为纯白
	var pure_white = Color(1.0, 1.0, 1.0, 1.0)
	light1.modulate = pure_white
	light2.modulate = pure_white
	light3.modulate = pure_white
	
	# 启动呼吸动画，缩短错开的延迟时间，让交替更紧凑
	_start_breathing(light1, 0.0)
	_start_breathing(light2, 0.5) # 原来是1.5，改快
	_start_breathing(light3, 1.0) # 原来是3.0，改快

func _start_breathing(sprite: Sprite2D, initial_delay: float) -> void:
	var tween = sprite.create_tween().set_loops()
	
	tween.tween_interval(initial_delay)
	
	# 🔥 修改这里：随机时长从 0.8秒 到 1.5秒 之间
	var fade_out_time = randf_range(0.8, 1.5)
	var fade_in_time = randf_range(0.8, 1.5)
	
	# 第一段：变暗 (Alpha 降到 0.2)
	tween.tween_property(sprite, "modulate:a", 0.2, fade_out_time)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
		
	# 第二段：变亮 (Alpha 升回 1.0)
	tween.tween_property(sprite, "modulate:a", 1.0, fade_in_time)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
