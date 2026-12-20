extends EffectBase
class_name ScreenOverlayEffect

@export var use_gradient:bool = false
@export var color:Color = Color.WHITE
@export var gradient:Gradient
@export var curve:Curve
@export var duration:float = 0.5
@export var delay:float = 0.0
@export var unscaled_time:bool = true
@export var play_on_ready:bool = false
@export var override_current:bool = false

var _tween:Tween

func _ready() -> void:
	if play_on_ready:
		play()

func on_play() -> void:
	if delay <= 0.0:
		_do_play()
	else:
		_play_delayed()
		
func on_stop() -> void:
	if _tween and _tween.is_running():
		_tween.kill()

func _play_delayed() -> void:
	await get_tree().create_timer(delay).timeout
	if not is_inside_tree():
		return
	_do_play()

func _do_play() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()

	_tween = create_tween()
	if unscaled_time:
		_tween.set_ignore_time_scale(true)

	# 先交给 ScreenUtility 处理 override 与初始状态
	if use_gradient:
		ScreenUtility.play_overlay_gradient(gradient, _tween, override_current)
	else:
		ScreenUtility.play_overlay_color(color, _tween, override_current)

	# 若被 ScreenUtility 拒绝（override_current=false 且已有 tween），
	# 传入的 tween 已被 kill，不必再绑定
	if not _tween.is_valid():
		return

	if curve != null:
		_tween.tween_method(_apply_progress_with_curve, 0.0, 1.0, duration)
	else:
		_tween.tween_method(_apply_progress, 0.0, 1.0, duration)


func _apply_progress(t: float) -> void:
	var img := ScreenUtility.custom_overlay_image
	if img == null:
		return
	if use_gradient and gradient != null:
		img.color = gradient.sample(t)
	else:
		img.color = Color(color.r, color.g, color.b, color.a * t)


func _apply_progress_with_curve(t: float) -> void:
	if curve == null:
		_apply_progress(t)
		return
	_apply_progress(curve.sample(t))
