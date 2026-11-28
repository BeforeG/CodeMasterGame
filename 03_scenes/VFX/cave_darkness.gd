extends CanvasLayer
## 洞穴视野：跟随玩家的柔和明暗过渡（高斯衰减，无边界）。
## 拖到洞穴 Area2D（CaveZone）下面即可，进入淡入、离开淡出。
## 想把压暗彻底关掉，把 Darkness 的 Darkness 参数设为 0，只留 Halo。

@export_group("跟随")
## 跟随目标，留空会自动查找 groups 里的 "Player"
@export var target_path: NodePath
## 光圈中心相对角色位置的偏移（屏幕像素）
@export var center_offset: Vector2 = Vector2(0, -4)

@export_group("明暗过渡")
## 光晕影响半径，1.0 = 屏幕高度。0.8~1.2 时过渡会超出屏幕，看不到圆形
@export_range(0.05, 2.5, 0.01) var radius: float = 0.95:
	set(value):
		radius = value
		_apply()
## 衰减指数，越大光圈越聚拢。1.0~2.0 比较自然
@export_range(0.2, 6.0, 0.01) var falloff: float = 1.6:
	set(value):
		falloff = value
		_apply()
## 最暗处的压暗程度。0 = 完全不压暗，0.5 左右比较温和
@export_range(0.0, 1.0, 0.01) var darkness: float = 0.50:
	set(value):
		darkness = value
		_apply()
## 黑暗颜色（深蓝黑，别用纯黑）
@export var dark_color: Color = Color(0.015, 0.028, 0.06, 1.0):
	set(value):
		dark_color = value
		_apply()
## 抖动强度，低分辨率下用来消除色带
@export_range(0.0, 1.0, 0.01) var dither: float = 0.35:
	set(value):
		dither = value
		_apply()

@export_group("角色柔光")
@export var halo_enabled: bool = true:
	set(value):
		halo_enabled = value
		_apply()
## 柔光直径，1.0 = 屏幕高度。1.2~1.8 是比较大的柔光
@export_range(0.05, 4.0, 0.01) var halo_size: float = 1.40:
	set(value):
		halo_size = value
		_apply()
## 柔光颜色，alpha 越小越淡
@export var halo_color: Color = Color(0.45, 0.68, 1.0, 0.09):
	set(value):
		halo_color = value
		_apply()

@export_group("开关")
## 进入 / 离开区域的过渡时间（秒）
@export var fade_time: float = 1.5
## 一开始就是亮的（调试用）
@export var start_active: bool = false

var fade: float = 0.0:
	set(value):
		fade = clampf(value, 0.0, 1.0)
		_apply()

var _target: Node2D
var _darkness: ColorRect
var _halo: Sprite2D
var _material: ShaderMaterial
var _tween: Tween
var _viewport_size: Vector2 = Vector2(384, 216)
var _halo_texture_size: float = 128.0

func _ready() -> void:
	_darkness = get_node_or_null("Darkness") as ColorRect
	_halo = get_node_or_null("Halo") as Sprite2D
	if _halo and _halo.texture:
		_halo_texture_size = maxf(float(_halo.texture.get_width()), 1.0)
	if _darkness:
		_material = _darkness.material as ShaderMaterial
	if not target_path.is_empty():
		_target = get_node_or_null(target_path) as Node2D
	if _target == null:
		_target = get_tree().get_first_node_in_group("Player") as Node2D

	_viewport_size = get_viewport().get_visible_rect().size
	get_viewport().size_changed.connect(_on_viewport_resized)

	if start_active:
		fade = 1.0
	else:
		_connect_parent_area()

	_apply()

func _process(_delta: float) -> void:
	if _target == null or not is_instance_valid(_target):
		_target = get_tree().get_first_node_in_group("Player") as Node2D
		if _target == null:
			return

	var center := _center_uv()
	if _material:
		_material.set_shader_parameter("center", center)
	if _halo:
		_halo.position = center * _viewport_size

## 让明暗过渡淡入 / 淡出。duration < 0 时使用 fade_time。
func set_active(active: bool, duration: float = -1.0) -> void:
	if duration < 0.0:
		duration = fade_time
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = null

	if duration <= 0.0:
		fade = 1.0 if active else 0.0
		return

	_tween = create_tween()
	_tween.tween_property(self, "fade", 1.0 if active else 0.0, duration)

## 从自己开始向上找父级 Area2D（允许中间夹 Node2D 等包装节点）
func _connect_parent_area() -> void:
	var node: Node = get_parent()
	while node != null and not (node is Area2D):
		node = node.get_parent()

	if node == null:
		push_warning("CaveDarkness：没有找到父级 Area2D，请把本节点放进洞穴区域下，或手动调用 set_active()")
		return

	var area := node as Area2D
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		if _target == null:
			_target = body
		set_active(true)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		set_active(false)

func _center_uv() -> Vector2:
	if _target == null or not is_instance_valid(_target) or _viewport_size.y <= 0.0:
		return Vector2(0.5, 0.5)
	var screen_pos: Vector2 = get_viewport().get_canvas_transform() * _target.global_position + center_offset
	return Vector2(screen_pos.x / _viewport_size.x, screen_pos.y / _viewport_size.y)

func _apply() -> void:
	if not is_node_ready():
		return

	if _material:
		_material.set_shader_parameter("radius", radius)
		_material.set_shader_parameter("falloff", falloff)
		_material.set_shader_parameter("darkness", darkness)
		_material.set_shader_parameter("dark_color", dark_color)
		_material.set_shader_parameter("dither", dither)
		_material.set_shader_parameter("screen_aspect", _viewport_size.x / maxf(_viewport_size.y, 1.0))
		_material.set_shader_parameter("fade", fade)
		_material.set_shader_parameter("center", _center_uv())

	if _halo:
		_halo.visible = halo_enabled and fade > 0.001
		_halo.self_modulate = Color(halo_color.r, halo_color.g, halo_color.b, halo_color.a * fade)
		var s := halo_size * _viewport_size.y / _halo_texture_size
		_halo.scale = Vector2(s, s)
		_halo.position = _center_uv() * _viewport_size

func _on_viewport_resized() -> void:
	_viewport_size = get_viewport().get_visible_rect().size
	_apply()
