extends Node2D

@export_group("呼吸灯参数")
## 最暗时的亮度
@export var min_alpha: float = 0.1
## 最亮时的亮度
@export var max_alpha: float = 1.0
## 呼吸速度
@export var speed: float = 2.0
## 错开时间（3个光束分别填 0.0, 2.0, 4.0）
@export var phase_offset: float = 0.0

var _time: float = 0.0

func _ready() -> void:
	_time = phase_offset

func _process(delta: float) -> void:
	_time += delta * speed
	
	# 算出一个 0 到 1 之间平滑起伏的值
	var wave = (sin(_time) + 1.0) * 0.5
	var current_alpha = lerp(min_alpha, max_alpha, wave)
	
	# 直接修改 Material (Shader) 里的参数！
	if material is ShaderMaterial:
		material.set_shader_parameter("breath_alpha", current_alpha)
