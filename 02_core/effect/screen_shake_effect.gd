extends EffectBase
class_name ScreenShakeEffect

@export var scale_with_force:bool = true
const max_multiplier:float = 3.0
@export var play_on_ready:bool = false
@export var settings:Screenshake

func _ready() -> void:
	if play_on_ready:
		play()

func on_play() -> void:
	if scale_with_force:
		settings.intensity_multiplier *= minf(max_multiplier, multiplier)
	ScreenUtility.shake(settings)

func on_stop() -> void:
	pass
