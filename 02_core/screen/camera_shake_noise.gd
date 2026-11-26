extends Node2D
class_name CameraShakeNoise

var max_offset: float = 0.2        # 位置抖动最大幅度（米）
var max_rotation_deg: float = 2.0  # 旋转抖动最大幅度（度）
var noise_frequency: float = 0.5   # 基础噪声频率，类似 Noise Profile 的 frequency

# 这两个属性由抖动管理器每帧写入 
## 振幅增益
var amplitude_gain: float = 0.0
## 频率增益
var frequency_gain: float = 1.0

var _noise: FastNoiseLite
var _time: float = 0.0
var _camera: Camera2D

func _init(camera: Camera2D) -> void:
	_camera = camera

	_noise = FastNoiseLite.new()
	_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	_noise.frequency = noise_frequency

func _physics_process(delta: float) -> void:
	if _camera == null:
		return

	if amplitude_gain <= 0.0:
		return

	_time += delta * frequency_gain   # frequency_gain 缩放时间推进速度，对应频率增益

	# 多通道：X/Y/Z 用不同偏移采样，避免各轴同步
	var offset := Vector2(
		_noise.get_noise_2d(_time * 10.0, 0.0) * max_offset * amplitude_gain,
		_noise.get_noise_2d(0.0, _time * 10.0) * max_offset * amplitude_gain
	)
	_camera.position += offset
