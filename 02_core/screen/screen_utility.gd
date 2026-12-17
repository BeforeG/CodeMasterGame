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

func set_crossfade_color(_fade_out_color:Color) -> void:
	pass
	
#func show_transition_out() -> Tween:
#	var tween:Tween = create_tween().set_trans(Tween.TRANS_SINE)
#	tween.tween_property(effect.material,"shader_parameter/progress", 1.0 , 1.0)
#	return tween
#	
#func show_transition_in() -> Tween:
#	var tween:Tween = create_tween().set_trans(Tween.TRANS_SINE)
#	tween.tween_property(effect.material,"shader_parameter/progress", 0.0 , 1.0)
#	return tween
