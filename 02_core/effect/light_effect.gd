extends EffectBase
class_name LightEffect

@export var light2d:Light2D
@export var curve:Curve
@export var duration:float = 0.5
@export var energy_multiplier:float = 1.0
@export var loop:bool
@export var stop_to_zero:bool = true
#[FormerlySerializedAs("playOnAwake")]
#[SerializeField]
#private bool playOnEnable;
#
@export var randomize_start_progress:bool
var _tween:Tween

#private void OnEnable()
#{
	#if (playOnEnable)
	#{
		#Play();
	#}
#}
#
#private void OnDisable()
#{
	#if (playOnEnable)
	#{
		#Stop();
	#}
#}
#

func on_play() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	var start_progress:float = randf() if randomize_start_progress else 0.0
	_tween.tween_method(_apply_progress, start_progress, 1.0, duration)
	if loop:
		_tween.set_loops()

func _apply_progress(t: float) -> void:
	if light2d == null:
		return
	var curve_value: float = curve.sample(t) if curve else t
	light2d.energy = curve_value * energy_multiplier

func on_stop() -> void:
	if light2d:
		if _tween and _tween.is_valid():
			_tween.kill()
		if stop_to_zero:
			light2d.energy = 0.0
