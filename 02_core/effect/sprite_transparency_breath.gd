extends Sprite2D
class_name SpriteTransparencyBreath

@export_range(0.01, 100.0) var speed: float = 1.0
@export var transparency_range: Vector2 = Vector2(0.5, 1.0)

var _tween: Tween

func _ready() -> void:
	if visible:
		_start()

func _exit_tree() -> void:
	_stop()

# 等价于 Unity 的 OnEnable / OnDisable（通过可见性变化触发）
func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and is_node_ready():
		if visible:
			_start()
		else:
			_stop()

func _start() -> void:
	# 随机初始透明度
	modulate.a = randf_range(transparency_range.x, transparency_range.y)
	_do_next_tween()

func _do_next_tween() -> void:
	# 1~2 秒的随机时长，除以 speed
	var seconds: float = randf_range(1.0, 2.0) / speed
	var min_diff: float = (transparency_range.y - transparency_range.x) / 3.0

	# 随机挑一个与当前 alpha 差距足够大的目标值
	var target: float = modulate.a
	var attempts: int = 0
	while attempts < 100:
		target = randf_range(transparency_range.x, transparency_range.y)
		if abs(target - modulate.a) >= min_diff:
			break
		attempts += 1

	if _tween and _tween.is_valid():
		_tween.kill()

	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(self, "modulate:a", target, seconds)
	_tween.tween_callback(_do_next_tween)

func _stop() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = null
