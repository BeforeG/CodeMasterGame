extends EffectBase
class_name SpriteCrossfadeEffect

@export var sprite:Sprite2D
@export var duration:float = 1.0
@export var _multiplier:float = 1.0
@export var delay:float = 0.0
@export var curve:Curve
@export var loop:bool = false
@export var start_from_zero:bool = false
@export var stop_to_zero:bool = false
@export var randomize_start_progress:bool = false
@export var play_on_ready:bool = true
var _tween:Tween

func _ready() -> void:
	if play_on_ready:
		play()

func on_play() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	if start_from_zero:
		sprite.modulate.a = 0
	_tween = create_tween()
	
	var start_progress:float = randf() if randomize_start_progress else 0.0
	_tween.tween_method(_apply_progress, start_progress, _multiplier, duration)
	if delay > 0.0:
		_tween.tween_interval(delay)
	if loop:
		_tween.set_loops()

func _apply_progress(t:float) -> void:
	if sprite == null:
		return
	var curve_value:float = curve.sample(t) if curve else t
	sprite.modulate.a = curve_value
				
func on_stop() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = null
	if stop_to_zero:
		sprite.modulate.a = 0	
