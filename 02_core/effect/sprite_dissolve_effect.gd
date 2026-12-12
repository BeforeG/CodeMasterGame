extends EffectBase
class_name SpriteDissolveEffect

# ---- Shader 参数名 ----
const PROP_DISSOLVE_AMOUNT := &"dissolve_amount"
const PROP_EDGE_INNER      := &"dissolve_edge_color_inner"
const PROP_EDGE_MID        := &"dissolve_edge_color_mid"
const PROP_EDGE_OUTER      := &"dissolve_edge_color_outer"
const PROP_SCALE           := &"dissolve_scale"

# 对应 Unity 的 UltEvent onPlay
signal played

@export var sprite: Sprite2D

@export var play_on_ready:  bool = false
@export var start_from_zero: bool = false
@export var zero_on_ready:   bool = false
@export var unscaled_time:   bool = false
@export var duration:        float = 0.8
@export var delay:           float = 0.0
@export var curve:           Curve

@export_group("Color Override")
@export var override_color: bool  = false
@export var color:          Color = Color(0,0,0,0)

@export_group("Scale Override")
@export var override_scale: bool  = false
@export var scale_value:    float = 1.0

var _mat: ShaderMaterial
var _readied: bool   = false
var _tween:Tween

func stop_and_revert() -> void:
	_awake()
	_stop_tween()
	_set_dissolve(_sample_curve(0.0))
		
func _ready() -> void:
	_awake()
	if play_on_ready:
		play()
			
func _awake() -> void:
	if _readied:
		return
	_readied = true
	if sprite:
		var m := sprite.material
		if m is ShaderMaterial:
			_mat = m
	if zero_on_ready:
		_set_dissolve(0.0)

func on_play() -> void:
	_awake()
	stop()
	if override_color:
		_set_dissolve_edge_color(color)
	if override_scale:
		_set_scale(scale_value)
	if start_from_zero:
		_set_dissolve(0)
	_tween = create_tween()
	if unscaled_time:
		_tween.set_ignore_time_scale(true)

	if delay > 0.0:
		_tween.tween_interval(delay)

	if duration <= 0.0:
		# duration 为 0 时直接落到终点，避免 tween_method 非法时长
		_tween.tween_callback(_apply_dissolve.bind(1.0))
	else:
		_tween.tween_method(_apply_dissolve, 0.0, 1.0, duration)
	played.emit()
	
func _apply_dissolve(t: float) -> void:
	_set_dissolve(_sample_curve(t))

func _sample_curve(t: float) -> float:
	if curve != null:
		return curve.sample(t)
	return t

func on_stop() -> void:
	_stop_tween()
	
func _stop_tween() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = null
	
func _set_scale(s: float) -> void:
	if _mat:
		_mat.set_shader_parameter(PROP_SCALE, s)

func _set_dissolve(s: float) -> void:
	if _mat:
		_mat.set_shader_parameter(PROP_DISSOLVE_AMOUNT, s)

func _set_dissolve_edge_color(c: Color) -> void:
	if _mat:
		_mat.set_shader_parameter(PROP_EDGE_INNER, c)
		_mat.set_shader_parameter(PROP_EDGE_MID,   c)
		_mat.set_shader_parameter(PROP_EDGE_OUTER, c)
