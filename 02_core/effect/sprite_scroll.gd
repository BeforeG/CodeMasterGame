extends Sprite2D
class_name SpriteScroll

@export var scroll_speed_x: float = 0.0
@export var scroll_speed_y: float = 0.0

var _offset := Vector2.ZERO

func _ready() -> void:
	# 需要 texture_repeat 才能让滚动无限循环
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED

func _process(delta: float) -> void:
	_offset.x += delta * scroll_speed_x
	_offset.y += delta * scroll_speed_y

	var mat := material as ShaderMaterial
	if mat:
		print(_offset)
		mat.set_shader_parameter("offset", _offset)
