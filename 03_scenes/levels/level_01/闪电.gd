extends CanvasLayer
## 全屏闪电：随机间隔闪一下；雨停（洞穴内）时自动禁用。
## 结构：CanvasLayer
##        └─ Flash (ColorRect，全屏，白色)

@export var rain_visual: CanvasItem            # 拖 WeatherCanvas/雨 进来
@export var enabled: bool = true
## 闪电颜色（alpha 由脚本控制，这里填白色即可）
@export var flash_color: Color = Color(0.86, 0.93, 1.0, 1.0)
## 两次闪电之间的随机间隔（秒）
@export_range(2.0, 120.0, 0.5) var interval_min: float = 8.0
@export_range(2.0, 120.0, 0.5) var interval_max: float = 20.0
## 闪光的最大不透明度（0.3 很含蓄，0.8 很刺眼）
@export_range(0.0, 1.0, 0.01) var max_alpha: float = 0.55
## 补一下"双闪"的概率，0 = 每次只闪一下
@export_range(0.0, 1.0, 0.01) var double_flash_chance: float = 0.6

var flash_alpha: float = 0.0:
	set(value):
		flash_alpha = clampf(value, 0.0, 1.0)
		_apply_alpha()

var _rect: ColorRect
var _timer: float = 0.0
var _tween: Tween
var _rng := RandomNumberGenerator.new()
var _in_cave := false

func _ready() -> void:
	_rect = get_node_or_null("Flash") as ColorRect
	_rng.randomize()
	if interval_max < interval_min:
		var t := interval_min
		interval_min = interval_max
		interval_max = t
	_timer = _rng.randf_range(interval_min, interval_max)
	_apply_alpha()

func _process(delta: float) -> void:
	if not enabled or _rect == null:
		return

	# 洞里 / 雨停时：清掉正在闪的，并重新计时，出洞后不会立刻闪
	if _get_rain_intensity() < 0.1:
		if not _in_cave:
			_in_cave = true
			_timer = _rng.randf_range(interval_min, interval_max)
			if _tween and _tween.is_valid():
				_tween.kill()
			flash_alpha = 0.0
		return

	_in_cave = false
	_timer -= delta
	if _timer <= 0.0:
		_timer = _rng.randf_range(interval_min, interval_max)
		_play_flash()

func _get_rain_intensity() -> float:
	if rain_visual == null:
		return 1.0
	if not rain_visual.is_visible_in_tree():
		return 0.0
	return clampf(rain_visual.modulate.a, 0.0, 1.0)

func _play_flash() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()

	_tween = create_tween()
	# 瞬间亮起
	_tween.tween_property(self, "flash_alpha", max_alpha, 0.055)
	# 快速回落
	_tween.tween_property(self, "flash_alpha", max_alpha * 0.12, 0.09)

	if _rng.randf() < double_flash_chance:
		# 第二次更弱的回闪
		_tween.tween_property(self, "flash_alpha", max_alpha * 0.85, 0.03)
		_tween.tween_property(self, "flash_alpha", 0.0, 0.28)
	else:
		_tween.tween_property(self, "flash_alpha", 0.0, 0.30)

func _apply_alpha() -> void:
	if _rect == null:
		return
	_rect.color = Color(flash_color.r, flash_color.g, flash_color.b, flash_alpha)
