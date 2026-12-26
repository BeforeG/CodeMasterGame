extends EffectBase
class_name GamepadVibrationEffect

@export var device_id: int = 0
@export_range(0.0, 1.0, 0.01) var weak_magnitude: float = 0.5
@export_range(0.0, 1.0, 0.01) var strong_magnitude: float = 0.5
@export_range(0.0, 65.0, 0.01) var duration: float = 0.2
@export var vibration_curve: Curve

var _tween: Tween
var _active_device: int = -1

func on_play() -> void:
	var device := _resolve_device()
	if device < 0:
		push_warning("没有找到可用的手柄设备")
		return

	if not Input.has_joy_vibration(device):
		push_warning("设备 %d 不支持手柄震动" % device)
		return

	_active_device = device

	# 没配曲线：走原来的固定强度震动
	if vibration_curve == null:
		Input.start_joy_vibration(device, weak_magnitude, strong_magnitude, duration)
		return

	# 配了曲线：在 duration 内按曲线采样，持续刷新震动强度
	_kill_tween()

	var total := maxf(duration, 0.01)
	_tween = create_tween()
	_tween.tween_method(
		func(progress: float) -> void:
			var sample := clampf(vibration_curve.sample(progress), 0.0, 1.0)
			Input.start_joy_vibration(
				device,
				weak_magnitude * sample,
				strong_magnitude * sample,
				0.05
			),
		0.0,
		1.0,
		total
	)
	_tween.tween_callback(func() -> void:
		Input.stop_joy_vibration(device)
		_active_device = -1
	)

func on_stop() -> void:
	_kill_tween()

	var device := _active_device
	if device < 0:
		device = _resolve_device()
	if device >= 0:
		Input.stop_joy_vibration(device)
	_active_device = -1

func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null

func _resolve_device() -> int:
	if device_id >= 0:
		return device_id

	# device_id < 0 时自动找第一个支持震动的手柄
	for device in Input.get_connected_joypads():
		if Input.has_joy_vibration(device):
			return device

	return -1
