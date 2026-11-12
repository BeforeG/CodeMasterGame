extends Node2D

@onready var light1: Sprite2D = $Light1
@onready var light2: Sprite2D = $Light2
@onready var light3: Sprite2D = $Light3

@onready var light4: Sprite2D = $Light4
@onready var light5: Sprite2D = $Light5
@onready var light6: Sprite2D = $Light6
@onready var light7: Sprite2D = $Light7

@onready var light8: Sprite2D = $Light8
@onready var light9: Sprite2D = $Light9
@onready var light12: Sprite2D = $Light12
@onready var light10: Sprite2D = $Light10
@onready var light11: Sprite2D = $Light11

@onready var light13: Sprite2D = $Light13
@onready var light15: Sprite2D = $Light15
@onready var light16: Sprite2D = $Light16
@onready var light14: Sprite2D = $Light14
@onready var light17: Sprite2D = $Light17

@onready var light18: Sprite2D = $Light18
@onready var light22: Sprite2D = $Light22
@onready var light19: Sprite2D = $Light19
@onready var light23: Sprite2D = $Light23
@onready var light20: Sprite2D = $Light20
@onready var light21: Sprite2D = $Light21

func _ready() -> void:
	# 强制重置为纯白
	var pure_white = Color(1.0, 1.0, 1.0, 1.0)
	light1.modulate = pure_white
	light2.modulate = pure_white
	light3.modulate = pure_white
	
	light4.modulate = pure_white
	light5.modulate = pure_white
	light6.modulate = pure_white
	light7.modulate = pure_white
	
	light8.modulate = pure_white
	light9.modulate = pure_white
	light12.modulate = pure_white
	light10.modulate = pure_white
	light11.modulate = pure_white
	
	light13.modulate = pure_white
	light15.modulate = pure_white
	light16.modulate = pure_white
	light14.modulate = pure_white
	light17.modulate = pure_white
	
	light18.modulate = pure_white
	light22.modulate = pure_white
	light19.modulate = pure_white
	light23.modulate = pure_white
	light20.modulate = pure_white
	light21.modulate = pure_white
	
	# 启动呼吸动画，缩短错开的延迟时间，让交替更紧凑
	_start_breathing(light1, 0.0)
	_start_breathing(light2, 0.5) # 原来是1.5，改快
	_start_breathing(light3, 1.0) # 原来是3.0，改快
	
	_start_breathing(light4, 0.0)
	_start_breathing(light5, 0.5) # 原来是1.5，改快
	_start_breathing(light6, 1.0) # 原来是3.0，改快
	_start_breathing(light7, 0.0)
	
	_start_breathing(light8, 0.0)
	_start_breathing(light9, 0.5) # 原来是1.5，改快
	_start_breathing(light12, 1.0) # 原来是3.0，改快
	_start_breathing(light10, 0.0)
	_start_breathing(light11, 0.5) # 原来是1.5，改快
	
	_start_breathing(light13, 0.0)
	_start_breathing(light14, 0.5) # 原来是1.5，改快
	_start_breathing(light15, 1.0) # 原来是3.0，改快
	_start_breathing(light16, 0.0)
	_start_breathing(light17, 0.5) # 原来是1.5，改快
	
	_start_breathing(light18, 0.0)
	_start_breathing(light22, 0.5) # 原来是1.5，改快
	_start_breathing(light19, 1.0) # 原来是3.0，改快
	_start_breathing(light23, 0.0)
	_start_breathing(light20, 0.5) # 原来是1.5，改快
	_start_breathing(light21, 1.0) # 原来是3.0，改快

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
