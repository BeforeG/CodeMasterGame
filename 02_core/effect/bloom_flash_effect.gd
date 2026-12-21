extends EffectBase
class_name BloomFlashEffect

@export var curve:Curve
@export var random_between_two_curves:bool = true
@export var curve2:Curve
@export var world_environment:WorldEnvironment

@export var play_on_ready:bool = false
@export var play_manually_only:bool = false
@export var unscaled_time:bool = false
@export var end_on_zero:bool = false
@export var override_duration:bool = false
@export var duration_override:float = 0.5

@export var glow_bloom:float = 1.0

var _tween: Tween
var _time_until_flash: float = 0.0
var muted: bool = false

func _ready() -> void:
	if not play_on_ready and not play_manually_only:
		_time_until_flash = randf_range(6.0, 16.0)

func _process(delta: float) -> void:
	if not play_on_ready and not play_manually_only:
		_time_until_flash -= delta
		if _time_until_flash <= 0.0:
			_time_until_flash = randf_range(6.0, 16.0)
			play()

func mute() -> void:
	muted = true

func unmute() -> void:
	muted = false
	
func is_running() -> bool:
	return _tween != null and _tween.is_valid() and _tween.is_running()

func on_play() -> void:
	ScreenUtility.register_bloom(self)
	if not play_on_ready and not play_manually_only:
		_time_until_flash = randf_range(6.0, 16.0)
	if _tween and _tween.is_valid():
		_tween.kill()

	var dur:float = duration_override if override_duration else randf_range(1.4, 1.7)
	var c:Curve = curve
	if random_between_two_curves:
		c = curve if randi() % 2 == 0 else curve2
	_tween = create_tween()
	if unscaled_time:
		_tween.set_ignore_time_scale(true)
	if c != null:
		_tween.tween_method(_apply_progress_curve.bind(c), 0.0, 1.0, dur)
	else:
		_tween.tween_method(_apply_progress, 0.0, 1.0, dur)
	_tween.tween_callback(_end_on_zero)

func on_stop() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
		_tween = null
	_set_bloom_weight(0.0)
	_end_on_zero()

func _apply_progress(x:float) -> void:
	var w: float = 0.0 if muted else x
	_set_bloom_weight(w)

func _apply_progress_curve(progress:float, c:Curve) -> void:
	_apply_progress(c.sample(progress))

func _end_on_zero() -> void:
	if end_on_zero:
		_set_bloom_weight(0.0)

func _set_bloom_weight(w:float) -> void:
	world_environment.environment.glow_bloom = glow_bloom * w
