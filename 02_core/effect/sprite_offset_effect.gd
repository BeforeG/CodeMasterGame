extends EffectBase
class_name SpriteOffsetEffect

@export var sprite:Sprite2D
@export var character:Character
@export var outline_obj:Node2D

@export var strength:float = 1.0
@export var auto_play_on_hit_and_stun:bool = true

var _mat:ShaderMaterial
const WORLD_OFFSET_PROPERTY:String = "world_offset"

var _offset_from_shake_previous:Vector2
var _offset_from_shake:Vector2
var _offset_from_shake_smooth:Vector2
var _offset_from_hit:Vector2
var _last_offset:Vector2

var _tween:Tween

var _should_shake:bool
var _shaking:bool = false
const delay_between_shakes:float = 0.044
var total_offset:Vector2:
	get:
		return _offset_from_shake_smooth + _offset_from_hit
	
func _ready() -> void:
	if sprite and sprite.material:
		_mat = sprite.material.duplicate() as ShaderMaterial
		sprite.material = _mat
	if auto_play_on_hit_and_stun:
		character.hit_received.connect(on_hit)
		character.stunned.connect(on_stun)
		character.un_stun.connect(on_unstun)

func _process(_delta: float) -> void:
	if _last_offset != total_offset:
		_set_offset(total_offset)
		_last_offset = total_offset
	pass
	
func on_play() -> void:
	on_stun()

func on_stop() -> void:
	on_unstun()

func on_stun() -> void:
	_should_shake = true
	if not _shaking:
		_shaking = true
		_shake_loop()
		
func on_unstun() -> void:
	_should_shake = false

func on_hit(hit:Hit) -> void:
	var y_factor:float = randf_range(-0.4, 0.4)
	var x_dir:int = hit.x_direction

	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(
		func(distance: float) -> void:
			_offset_from_hit = Vector2(distance * x_dir, distance * y_factor),
		7.0 * strength, 0.0, 0.13).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)

func _shake_loop() -> void:
	while _should_shake:
		var num := 0.54
		var num2 := num / 2.0

		_offset_from_shake_previous = _offset_from_shake
		_offset_from_shake = Vector2(
			_generate_shake_offset(num),
			_generate_shake_offset(num)
		)

		while (
			(_offset_from_shake_previous.x > _offset_from_shake.x - num2 and _offset_from_shake_previous.x < _offset_from_shake.x + num2)
			or (_offset_from_shake_previous.y > _offset_from_shake.y - num2 and _offset_from_shake_previous.y < _offset_from_shake.y + num2)
		):
			_offset_from_shake = Vector2(
				_generate_shake_offset(num),
				_generate_shake_offset(num)
			)

		var prev := _offset_from_shake_previous
		var curr := _offset_from_shake
		var t := create_tween()
		t.tween_method(
			func(x: Vector2) -> void:
				_offset_from_shake_smooth = x,
			prev,
			curr,
			delay_between_shakes
		).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)

		await get_tree().create_timer(delay_between_shakes).timeout

	_offset_from_shake_smooth = Vector2.ZERO
	_offset_from_shake = Vector2.ZERO
	_shaking = false
	
func _generate_shake_offset(radius: float) -> float:
	return randf_range(-radius, radius)

func _set_offset(offset: Vector2) -> void:
	_mat.set_shader_parameter(WORLD_OFFSET_PROPERTY, Vector4(offset.x, offset.y, 0.0, 0.0))
	if outline_obj != null:
		outline_obj.position = total_offset
