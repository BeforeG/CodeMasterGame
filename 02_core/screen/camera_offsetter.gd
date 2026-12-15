@tool
extends Area2D
class_name CameraOffsetter

enum OffsetterType{
	Circle = 0,
	Rect = 1
}

enum AllowedSideVert{
	Any = 0,
	UpOnly = 1,
	DownOnly = 2
}

enum AllowedSideHor{
	Any = 0,
	LeftOnly = 1,
	RightOnly = 2
}

@export_group("Type")
@export var type:OffsetterType

@export_group("Radius Settings")
@export_range(0.1, 300.0, 0.1) var inner_radius:float = 50.0
@export_range(0.1, 500.0, 0.1) var outer_radius:float = 200.0
@export var inner_rect:Rect2 = Rect2(0.0, 0.0, 100.0, 100.0)
@export var outer_rect:Rect2 = Rect2(0.0, 0.0, 150.0, 150.0)

@export_group("Offset Settings")
@export var desired_offset:Vector2 = Vector2.ZERO

@export_group("Direction Mask (Optional)")
@export var apply_dir_mask:bool = false
@export var direction_mask:Vector2 = Vector2.UP
@export var direction_sharpness:float = 2.0

@export_group("Trigger Entry Side Conditions")
@export var allowed_side_vert:AllowedSideVert = AllowedSideVert.Any
@export var allowed_side_hor:AllowedSideHor = AllowedSideHor.Any

@export_group("Debug")
## 运行时权重，序列化但不在 Inspector 显示
@export_storage var _weight:float = 0.0

var _entry_side_v:float = 0.0
var _entry_side_h:float = 0.0

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

# 注意：Y 轴方向在 Unity(Y-up) 与 Godot(Y-down) 中相反。
# 若项目采用 Godot 标准 Y-down，并且希望 "UpOnly = 玩家在上方"，
# 需要把 _entry_side_v 的判断方向翻转（UpOnly 用 <0，DownOnly 用 >0）。
func _can_activate() -> bool:
	var hor_ok:bool = (
		(allowed_side_hor == AllowedSideHor.LeftOnly and _entry_side_h < 0.0)
		or (allowed_side_hor == AllowedSideHor.RightOnly and _entry_side_h > 0.0)
		or allowed_side_hor == AllowedSideHor.Any
	)
	var vert_ok:bool = (
		(allowed_side_vert == AllowedSideVert.DownOnly and _entry_side_v > 0.0)
		or (allowed_side_vert == AllowedSideVert.UpOnly and _entry_side_v < 0.0)
		or allowed_side_vert == AllowedSideVert.Any
	)
	print("hor_ok:", hor_ok ," vert_ok:", vert_ok)
	return hor_ok and vert_ok
	
func evaluate_weight(player_pos:Vector2) -> float:
	if type == OffsetterType.Circle:
		var sqr_magnitude:float = (player_pos - global_position).length_squared()
		var inner_sq:float = inner_radius * inner_radius
		var outer_sq:float = outer_radius * outer_radius
		var w:float = 1.0 - clampf((sqr_magnitude - inner_sq) / (outer_sq - inner_sq), 0.0, 1.0)
		_weight = w * w * (3.0 - 2.0 * w)
	else:
		var center:Vector2 = global_position
		var inner_r:Rect2 = _rect_from_center(center + inner_rect.position, inner_rect.size)
		var outer_r:Rect2 = _rect_from_center(center + outer_rect.position, outer_rect.size)
		var w_x:float = _get_axis_weight(player_pos.x, inner_r.position.x, inner_r.end.x, outer_r.position.x, outer_r.end.x)
		var w_y:float = _get_axis_weight(player_pos.y, inner_r.position.y, inner_r.end.y, outer_r.position.y, outer_r.end.y)
		var w:float = minf(w_x, w_y)
		_weight = w * w * (3.0 - 2.0 * w)

	if apply_dir_mask:
		# Unity Y-up 中 directionMask=(0,1) 表示玩家在 offsetter 上方时权重高。
		# Godot Y-down 中要表达 "up" 需用 direction_mask=(0,-1)。
		var dy:float = player_pos.y - global_position.y
		var s:float = signf(direction_mask.y)
		var t:float = clampf((dy * s + 10.0) / 20.0, 0.0, 1.0)
		t = t * t * (3.0 - 2.0 * t)
		t = pow(t, direction_sharpness)
		_weight *= t

	return _weight
	
func _rect_from_center(center:Vector2, size:Vector2) -> Rect2:
	return Rect2(center - size * 0.5, size)
	
func _get_axis_weight(value:float, inner_min:float, inner_max:float, outer_min:float, outer_max:float) -> float:
	if value >= inner_min and value <= inner_max:
		return 1.0
	if value <= outer_min or value >= outer_max:
		return 0.0
	if value < inner_min:
		return inverse_lerp(outer_min, inner_min, value)
	return inverse_lerp(outer_max, inner_max, value)

func _is_player(body:Node) -> bool:
	return body.is_in_group("Player")

func _on_body_entered(body:Node2D) -> void:
	if not _is_player(body):
		return
	_entry_side_h = signf(body.global_position.x - global_position.x)
	_entry_side_v = signf(body.global_position.y - global_position.y)
	if _can_activate():
		print("CameraOffsetterBlender.register:",name)
		CameraOffsetterBlender.register(self)

func _on_body_exited(body:Node2D) -> void:
	if not _is_player(body):
		return
	print("CameraOffsetterBlender.unregister:",name)
	CameraOffsetterBlender.unregister(self)

# ==================== 编辑器可视化 ====================
func _process(_delta:float) -> void:
	# 编辑器里参数变动时刷新绘制
	if Engine.is_editor_hint():
		queue_redraw()

func _draw() -> void:
	_draw_offset_preview()
	_draw_range()

func _draw_offset_preview() -> void:
	var green:Color = Color(0.0, 1.0, 0.0, 0.8)
	var vector:Vector2 = Vector2(0.0, desired_offset.y * 0.5)

	# 两条杆
	draw_line(Vector2(-1.0, 0.0), vector + Vector2(-1.0, 0.0), green)
	draw_line(Vector2(1.0, 0.0), vector + Vector2(1.0, 0.0), green)
	# 箭头横线
	draw_line(vector + Vector2(1.0, 0.0), vector + Vector2(-1.0, 0.0), green)
	# 箭头两侧
	var arrow_y:float = -5.0 * signf(desired_offset.y)
	draw_line(vector + Vector2(1.0, 0.0), vector + Vector2(5.0, arrow_y), green)
	draw_line(vector + Vector2(-1.0, 0.0), vector + Vector2(-5.0, arrow_y), green)
	# 中线
	draw_line(vector + Vector2(-30.0, 0.0), vector + Vector2(30.0, 0.0), green)

func _draw_range() -> void:
	if type == OffsetterType.Rect:
		var inner_r:Rect2 = Rect2(inner_rect.position - inner_rect.size * 0.5, inner_rect.size)
		var outer_r:Rect2 = Rect2(outer_rect.position - outer_rect.size * 0.5, outer_rect.size)
		draw_rect(outer_r, Color.CYAN, false)
		draw_rect(inner_r, Color.GREEN, false)
	else:
		var color:Color = Color(1.0, 1.0, 1.0, 0.2)
		draw_arc(Vector2.ZERO, inner_radius, 0.0, TAU, 64, color)
		draw_arc(Vector2.ZERO, outer_radius, 0.0, TAU, 64, color)
