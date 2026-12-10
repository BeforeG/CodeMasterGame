extends EffectBase
class_name SpriteFlashEffect

## 是否循环
@export var loop:bool
## 是否可以执行
@export var play_on_enable:bool
## 颜色
@export var color:Color = Color(1, 1, 1, 0.75)
## 持续时间
@export var duration:float = 0.065
## 
@export var curve:Curve
## 延迟
@export var delay:float
## sprite1
@export var sprite:Sprite2D
## sprite2
@export var sprite2:Sprite2D

var _run_id: int = 0   # 用于取消 delay 期间的播放请求
var _mat1:ShaderMaterial
var _mat2:ShaderMaterial

const PROP_OVERLAID_COLOR:String = "overlaid_color"

var _tween:Tween

func _ready() -> void:	
	if curve == null:
		curve = Curve.new()
		curve.add_point(Vector2(0, 1))
		curve.add_point(Vector2(1, 1))
		
	if sprite and sprite.material:
		#_mat1 = sprite.material.duplicate() as ShaderMaterial
		#sprite.material = _mat1
		_mat1 = sprite.material
	if sprite2 and sprite2.material:
		#_mat2 = sprite2.material.duplicate() as ShaderMaterial
		#sprite2.material = _mat2
		_mat2 = sprite2.material
		
func on_play() -> void:
	if duration <= 0.0:
		return
	if not is_visible_in_tree():
		return
	if _tween and _tween.is_valid():
		_tween.kill()
	_run_id += 1
	_run_effect(_run_id)

func on_stop() -> void:
	_run_id += 1                    
	if _tween and _tween.is_valid():
		_tween.kill()
	_set_alpha(0.0)  
					 
func _run_effect(id: int) -> void:
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
		if id != _run_id or not is_inside_tree():
			return

	_set_alpha(color.a)

	_tween = create_tween()
	if loop:
		_tween.set_loops()
	_tween.tween_method(_update_alpha, 0.0, 1.0, duration)
	if not loop:
		_tween.finished.connect(_on_tween_finished, CONNECT_ONE_SHOT)
		
func _update_alpha(t: float) -> void:
	var v: float = curve.sample(t)
	_set_alpha(color.a * v)
	
func _set_alpha(a: float) -> void:
	var c := Color(color.r, color.g, color.b, a)
	if _mat1:
		_mat1.set_shader_parameter(PROP_OVERLAID_COLOR, c)
	if _mat2:
		_mat2.set_shader_parameter(PROP_OVERLAID_COLOR, c)
		
func _on_tween_finished() -> void:
	_set_alpha(0.0)		

func _notification(what: int) -> void:
	# OnEnable 的近似对应：每次可见性变化时检查
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		if play_on_enable and is_visible_in_tree():
			play()
