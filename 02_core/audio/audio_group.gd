class_name AudioGroup
extends Resource

signal volume_changed

const VOLUME_CURVE: Array[float] = [
	0.0, 0.02, 0.05, 0.1, 0.18, 0.28, 0.4, 0.55, 0.72, 0.9, 1.0
]

@export var bus: StringName = &"Master"

@export_range(0.0, 1.0, 0.01) var raw_volume: float = 1.0:
	set(value):
		raw_volume = clampf(value, 0.0, 1.0)
		volume_changed.emit()

@export_range(0.0, 1.0, 0.01)
var spatial_blend: float = 0.0

@export_range(0.0, 1.0, 0.01)
var doppler_level: float = 0.0

@export_range(0, 50, 1)
var max_channels: int = 10

@export var ignore_pause: bool = false

@export var spatialize: bool = false

@export var loop_by_default: bool = false

@export var force_pitch_disabled: bool = false

## Unity 中的 Volume 是经过曲线映射后的值。
var volume: float:
	get:
		return _map_volume(raw_volume)


func _map_volume(slider: float) -> float:
	slider = clampf(slider, 0.0, 1.0)
	var value := slider * 10.0
	var index := floori(value)

	if index >= 10:
		return 1.0

	var t := value - float(index)
	return lerpf(VOLUME_CURVE[index], VOLUME_CURVE[index + 1], t)
