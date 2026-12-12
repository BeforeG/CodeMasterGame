extends NinePatchRect
class_name CharacterShadow

# 地面物理层掩码。注意这是“层掩码”，不是层编号。
@export_flags_2d_physics var ground: int = 1

@export_range(0.0, 100.0) var min_distance: float = 0.0
@export_range(0.0, 200.0) var max_distance: float = 100.0
@export_range(0.0, 1.0) var max_alpha: float = 0.5

# 射线起点。为空时自动使用父节点。
@export var raycast_origin: Node2D

# 原 Unity 版中未实际使用；这里按字段意图实现：勾选后不修改阴影 Y。
@export var dont_change_y_pos: bool = false

@export var y_offset_from_ground: float = 0.0

# 用于动画中临时替换阴影贴图，应用一次后自动清空。
@export var queued_texture: Texture2D

@export var appear_time: float = 0.5
@export var fade_time: float = 0.1

const DOWN := Vector2(0, 1)
const RAY_Y_OFFSET := 5.0
const RAY_HALF_WIDTH := 4.0

var _y_offset_from_model: float = 0.0
var _time_since_awake: float = 0.0
var _visible: bool = true
var _tween_alpha_multiplier: float = 1.0
var _tween: Tween = null

func _ready() -> void:	
	_time_since_awake = 0.0
	_visible = true

	if raycast_origin == null:
		raycast_origin = get_parent() as Node2D

	# 对应 Unity 的 transform.localPosition.y
	_y_offset_from_model = position.y

func _physics_process(delta: float) -> void:
	# 对应 queuedSprite：一次性替换阴影 Sprite
	if queued_texture != null:
		texture = queued_texture
		queued_texture = null

	# 出现渐显因子
	var appear_factor := 1.0
	if _time_since_awake < appear_time:
		_time_since_awake += delta
		if appear_time > 0.0:
			appear_factor = clampf(_time_since_awake / appear_time, 0.0, 1.0)
		else:
			appear_factor = 1.0

	if raycast_origin == null:
		_set_alpha(0.0)
		return

	var origin := raycast_origin.global_position

	# 对应 Unity:
	# Physics2D.Raycast(raycastOrigin.position.PlusY(5f).PlusX(-4f), ...)
	# Physics2D.Raycast(raycastOrigin.position.PlusY(5f).PlusX(4f), ...)
	var left_start := origin + Vector2(-RAY_HALF_WIDTH, -RAY_Y_OFFSET)
	var right_start := origin + Vector2(RAY_HALF_WIDTH, -RAY_Y_OFFSET)

	var hit_left := _raycast(left_start)
	var hit_right := _raycast(right_start)

	if not hit_left.is_empty() or not hit_right.is_empty():
		var ground_y: float
		var distance: float

		if hit_left.is_empty():
			ground_y = hit_right.position.y
			distance = right_start.distance_to(hit_right.position)
		elif hit_right.is_empty():
			ground_y = hit_left.position.y
			distance = left_start.distance_to(hit_left.position)
		else:
			# 地面 Y 取较高者；距离取较近者
			ground_y = maxf(hit_left.position.y, hit_right.position.y)
			distance = minf(
				left_start.distance_to(hit_left.position),
				right_start.distance_to(hit_right.position)
			)

		if not dont_change_y_pos:
			var gp := global_position
			gp.y = roundi(ground_y) + _y_offset_from_model + y_offset_from_ground
			global_position = gp
	
			# 关键：绕过 Control 的像素吸附，直接设置渲染变换。
			# position 可能是小数，但世界坐标 = player.global_position + position 精确等于 gp.y，
			# 所以渲染位置稳定，不会抖动。
			RenderingServer.canvas_item_set_transform(get_canvas_item(),get_transform())
	
		# 对应 Mathf.InverseLerp(maxDistance, minDistance, value)
		var distance_factor := _inverse_lerp_clamped(max_distance, min_distance, distance)

		var alpha := (
			max_alpha
			* distance_factor
			* distance_factor
			* appear_factor
			* _tween_alpha_multiplier
		)
		_set_alpha(alpha)
	else:
		_set_alpha(0.0)

func _raycast(start: Vector2) -> Dictionary:
	var end := start + DOWN * max_distance
	var query := PhysicsRayQueryParameters2D.create(start, end, ground)
	return get_world_2d().direct_space_state.intersect_ray(query)

func _inverse_lerp_clamped(edge0: float, edge1: float, value: float) -> float:
	if is_equal_approx(edge0, edge1):
		return 0.0
	return clampf((value - edge0) / (edge1 - edge0), 0.0, 1.0)


func _set_alpha(alpha: float) -> void:
	var c := modulate
	c.a = alpha
	modulate = c


# 对应原 Unity 的 SetVisible。
# 注意不要命名为 set_visible，因为 CanvasItem 已有内置 set_visible。
func set_shadow_visible(visible_now: bool) -> void:
	if _visible == visible_now:
		return

	_visible = visible_now

	if _tween != null and _tween.is_valid():
		_tween.kill()

	if not is_inside_tree():
		_tween_alpha_multiplier = 1.0 if visible_now else 0.0
		return

	_tween = create_tween()
	_tween.tween_method(
		_set_alpha_multiplier,
		0.0 if visible_now else 1.0,
		1.0 if visible_now else 0.0,
		maxf(fade_time, 0.001)
	)


func _set_alpha_multiplier(value: float) -> void:
	_tween_alpha_multiplier = value

# 对应原 Unity 的 Toggle。
# 原版直接切换 SpriteRenderer.enabled，这里直接切换 CanvasItem.visible。
func toggle_shadow() -> void:
	visible = not visible
