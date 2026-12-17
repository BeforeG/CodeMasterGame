extends Node2D
## 四支蜡烛氛围组：火焰由 shader 跳动，这里驱动灯光呼吸。
## 每个实例相位随机，多摆几组不会同步闪。

@export_range(0.0, 4.0, 0.05) var light_energy: float = 0.9
@export var light_color: Color = Color(1.0, 0.72, 0.38, 1.0)
@export_range(0.1, 20.0, 0.1) var flicker_speed: float = 6.0
@export_range(0.0, 1.0, 0.01) var flicker_strength: float = 0.22
@export var random_phase: bool = true

@onready var _light: PointLight2D = $Light

var _time: float = 0.0
var _phase: float = 0.0

func _ready() -> void:
	_phase = randf() * TAU if random_phase else 0.0
	_time = _phase
	if is_instance_valid(_light):
		_light.color = light_color
		_light.energy = light_energy

func _process(delta: float) -> void:
	if not is_instance_valid(_light):
		return
	_time += delta
	var wave: float = sin(_time * flicker_speed) * 0.65 + sin(_time * flicker_speed * 2.31 + 1.7) * 0.35
	_light.energy = maxf(0.0, light_energy * (1.0 + wave * flicker_strength))
