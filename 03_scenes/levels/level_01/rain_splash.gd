extends Node2D
## 雨滴落地溅射：在相机视野内随机选取 x，向下发射线，命中处生成 1px 水滴。
## 强度跟随 WeatherCanvas/雨 的 modulate.a：进洞时雨淡出，溅射也一起淡出。

@export var rain_visual: CanvasItem          # 拖 WeatherCanvas/雨 进来
@export var collision_mask: int = 1          # 地面所在的物理层，TileSet 默认是 1
@export var splashes_per_second: float = 60.0  # 满强度时每秒几次溅射
@export var drops_per_splash_min: int = 2
@export var drops_per_splash_max: int = 5
@export var drop_speed_x: float = 28.0        # 左右飞散速度
@export var drop_speed_up_min: float = 18.0
@export var drop_speed_up_max: float = 52.0
@export var drop_life: float = 0.30
@export var gravity: float = 320.0
@export var color: Color = Color(0.72, 0.84, 0.95, 0.75)
@export var pixel_size: float = 1.0
@export var spawn_margin: float = 8.0         # 视野左右各多刷一点
@export var max_drops: int = 400
@export var enabled: bool = true

var _pos := PackedVector2Array()
var _vel := PackedVector2Array()
var _life := PackedFloat32Array()
var _spawn_accum: float = 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	set_process(true)

func _process(delta: float) -> void:
	if not enabled:
		return

	var intensity := _get_intensity()
	if intensity > 0.01:
		_spawn_accum += splashes_per_second * intensity * delta
		while _spawn_accum >= 1.0:
			_spawn_accum -= 1.0
			_try_spawn_splash()
	else:
		_spawn_accum = 0.0

	_update_drops(delta)
	queue_redraw()

func _get_intensity() -> float:
	if rain_visual == null:
		return 1.0
	if not rain_visual.is_visible_in_tree():
		return 0.0
	return clampf(rain_visual.modulate.a, 0.0, 1.0)

func _update_drops(delta: float) -> void:
	var i := _pos.size() - 1
	while i >= 0:
		_life[i] -= delta
		if _life[i] <= 0.0:
			var last := _pos.size() - 1
			_pos[i] = _pos[last]
			_vel[i] = _vel[last]
			_life[i] = _life[last]
			_pos.resize(last)
			_vel.resize(last)
			_life.resize(last)
		else:
			var v := _vel[i]
			v.y += gravity * delta
			_vel[i] = v
			_pos[i] += v * delta
		i -= 1

func _draw() -> void:
	for i in _pos.size():
		draw_rect(Rect2(_pos[i].round(), Vector2(pixel_size, pixel_size)), color)

## 在视野内随机取一条竖线向下打射线
func _try_spawn_splash() -> void:
	if _pos.size() >= max_drops:
		return

	var vp := get_viewport().get_visible_rect()
	if vp.size.x <= 0.0 or vp.size.y <= 0.0:
		return

	var inv := get_viewport().get_canvas_transform().affine_inverse()
	var screen_x := _rng.randf_range(vp.position.x - spawn_margin, vp.end.x + spawn_margin)
	var from: Vector2 = inv * Vector2(screen_x, vp.position.y - 2.0)
	var to: Vector2 = inv * Vector2(screen_x, vp.end.y + 32.0)

	var query := PhysicsRayQueryParameters2D.create(from, to, collision_mask)
	query.collide_with_areas = false
	query.hit_from_inside = false

	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return

	_spawn_at(hit.position)

func _spawn_at(point: Vector2) -> void:
	var count := _rng.randi_range(drops_per_splash_min, drops_per_splash_max)
	for i in count:
		if _pos.size() >= max_drops:
			return
		var vx := _rng.randf_range(-drop_speed_x, drop_speed_x)
		var vy := -_rng.randf_range(drop_speed_up_min, drop_speed_up_max)
		_add_drop(point + Vector2(_rng.randf_range(-1.0, 1.0), 0.0), Vector2(vx, vy), drop_life * _rng.randf_range(0.7, 1.2))

func _add_drop(p: Vector2, v: Vector2, life: float) -> void:
	_pos.append(p)
	_vel.append(v)
	_life.append(life)
