extends Node
#ScreenUtility

static var shake_total_time:float
static var shake_current_time:float
static var intensity_multiplier:float = 1.0
static var frequency_multiplier:float = 1.0
static var intensity:Curve
static var frequency:Curve

var _shake_generation:int = 0

var _noise_modules:Array[CameraShakeNoise] = []
var _active_cameras:Array[Camera2D] = []

@export var crossfade_image:ColorRect
@export var fade_duration:float = 0.5
@export var fade_delay:float = 0.1

var _crossfade_color:Color = Color.BLACK
var current_fade_tween:Tween

const Color_Clean:Color = Color(0, 0, 0, 0)

func _ready() ->void:
	EventBus.camera_activated.connect(on_camera_activated)
	
func on_camera_activated(camera:Camera2D) -> void:
	if _active_cameras.find(camera) == -1:
		var shake_noise: = CameraShakeNoise.new(camera)
		camera.add_child(shake_noise)
		_noise_modules.append(shake_noise)
		_active_cameras.append(camera)

func shake(settings:Screenshake) -> void:
	if PlayerPreferences.screenshake_intensity <= 0:
		return 
	var num:float = settings.intensity_multiplier * 0.667 if PlayerPreferences.screenshake_intensity == 1 else settings.intensity_multiplier
	if shake_total_time - shake_current_time <= 0.25 or intensity_multiplier <= num * 1.3:
		intensity = settings.intensity_curve
		frequency = settings.frequency_curve
		intensity_multiplier = num
		frequency_multiplier = settings.frequency_multiplier
		shake_total_time = settings.duration
		if shake_current_time <= 0:
			_shake_generation += 1
			var generation:int = _shake_generation
			_shake(generation)
		else:
			shake_current_time = 0.01
			
func _shake(generation:int) -> void:
	while shake_current_time < shake_total_time:
		if generation != _shake_generation:
			return
		var t:float = shake_current_time / shake_total_time
		for module in _noise_modules:
			if is_instance_valid(module):
				module.amplitude_gain = intensity.sample(t) * intensity_multiplier
				module.frequency_gain = frequency.sample(t) * frequency_multiplier
		shake_current_time += get_physics_process_delta_time() # 返回自上次物理回调以来经过的时间（单位为秒）
		await get_tree().physics_frame		
	
	shake_current_time = 0
	shake_total_time = 0
	
	for module in _noise_modules:
		if is_instance_valid(module):
			module.amplitude_gain = 0
			module.frequency_gain = 60 

func set_crossfade_color(c:Color) -> void:
	_crossfade_color = c
	
func fade_out_instantly() -> void:
	crossfade_image.color = _crossfade_color

func fade_in_instantly() -> void:
	crossfade_image.color = Color_Clean

func fade_out(callback:Callable = Callable(), delay: float = 0.0, override_duration: float = 0.0) -> void:
	if crossfade_image == null:
		push_warning("ScreenUtility: crossfade_image 未赋值")
		if callback.is_valid():
			callback.call_deferred()
		return

	# 保留当前 alpha，只改 RGB
	var c:Color = _crossfade_color
	c.a = crossfade_image.color.a
	crossfade_image.color = c
	print("fade_out")
	_start_fade_tween(callback, delay, override_duration, 0.0, 1.0)	
	
func fade_in(callback: Callable = Callable(), delay: float = 0.0, override_duration: float = 0.0) -> void:
	if crossfade_image == null:
		push_warning("ScreenUtility: crossfade_image 未赋值")
		if callback.is_valid():
			callback.call_deferred()
		return

	crossfade_image.color = _crossfade_color
	_crossfade_color = Color.BLACK
	print("fade_in => ",callback, " ", delay + fade_delay, " ", override_duration)
	_start_fade_tween(callback, delay + fade_delay, override_duration, 1.0, 0.0)	
	
func _start_fade_tween(callback: Callable, delay: float, override_duration: float, from_a: float, to_a: float) -> void:
	if current_fade_tween and current_fade_tween.is_valid():
		current_fade_tween.kill()

	var duration := override_duration if override_duration > 0.0 else fade_duration

	current_fade_tween = create_tween()
	current_fade_tween.set_trans(Tween.TRANS_SINE)      # EaseIn
	current_fade_tween.set_ease(Tween.EASE_IN)
	current_fade_tween.set_ignore_time_scale(true)      # UnscaledTime()

	if delay > 0.0:
		current_fade_tween.tween_interval(delay)        # .In(delay)
	current_fade_tween.tween_property(crossfade_image, "color:a", to_a, duration).from(from_a)
	if callback.is_valid():
		current_fade_tween.tween_callback(callback)
