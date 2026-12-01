extends Node2D
## 光束「呼吸 + 随机闪烁」总控（一个脚本管一组 Light*）
##
## 用法：把本脚本挂到所有光束节点的共同父节点上（本场景是 "01洞穴附着"）。
## 运行时会自动收集名字以 "Light" 开头的 Sprite2D，并给每个光束随机分配
##   · 呼吸周期与相位（不会整齐划一地一起亮灭）
##   · 三组不成整数比的正弦叠加出的细微抖动（避免机械感）
##   · 随机时机触发的短促闪烁
## 因此不需要在 Inspector 里一个个设置频率、强度和延迟。
##
## 场景里现在有两种光束，脚本会自动分别处理：
##   1. Shader 光束（当前 Light1/2/3/24、4/5/6/7，材质用 "光束边缘抗锯齿.gdshader"）
##      该 shader 在 fragment 里直接给 COLOR 赋值，把 modulate 覆盖掉了，
##      所以 modulate 对它无效，必须驱动 shader 的 breath_alpha。
##      另外这几个光束共用同一个 ShaderMaterial 子资源，脚本会在运行时为每个光束
##      复制一份材质，避免改一个连带改一片。
##   2. 贴图光束（其余 Light*，没材质或只有 CanvasItemMaterial）
##      走标准绘制流程，用 modulate:a 做呼吸，颜色保持原样。
## 以后全部换成 Shader 光束时，脚本不用改，新加的 Light* 会自动走 shader 分支。
##
## 注意：挂上本脚本后请把原来的 "光束呼吸(总).gd" 摘掉，
## 否则两套逻辑会同时改同一批属性，互相覆盖。

const DRIVER_MODULATE: int = 0
const DRIVER_SHADER: int = 1


class Beam:
	var sprite: Sprite2D
	var base_color: Color
	var base_scale: Vector2
	var driver: int = DRIVER_MODULATE
	# 仅 Shader 光束使用
	var shader_material: ShaderMaterial
	var base_breath: float = 1.0
	var period: float = 4.0
	var phase: float = 0.0
	var elapsed: float = 0.0
	# 细微抖动用的三组频率/相位
	var f1: float = 0.5
	var f2: float = 2.0
	var f3: float = 5.0
	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0
	# 闪烁事件状态
	var flicker_wait: float = 0.0
	var flicker_time: float = -1.0
	var flicker_length: float = 0.0
	var flicker_amp: float = 0.0
	var flicker_speed: float = 30.0


@export_category("节点收集")
## 只收集名字以此开头的节点，改了命名规则再动这里
@export var light_name_prefix: String = "Light"
## 是否连同子节点一起递归查找（灯柱下面的光晕也能被找到）
@export var include_descendants: bool = true

@export_category("总控")
## 总开关：剧情过场想停掉呼吸时把它关掉即可
@export var enabled: bool = true
## 0 = 每次运行都随机；填非 0 值可复现同一套随机结果，方便调试
@export var random_seed: int = 0

@export_category("呼吸")
## 一次完整呼吸需要的秒数区间（越小呼吸越快）
@export var breath_period: Vector2 = Vector2(2, 4)
## 最暗时保留的亮度比例（相对原图）
@export_range(0.0, 1.0) var brightness_min: float = 0.35
## 最亮时的亮度比例
@export_range(0.0, 1.0) var brightness_max: float = 1.0
## 呼吸时附加的缩放幅度，0 = 关闭（光束贴图 centered=false，缩放会带一点位移）
@export_range(0.0, 0.2) var scale_breath: float = 0.0

@export_category("Shader 光束")
## Shader 光束的加色混合会让亮度约等于 alpha 的平方，默认开根号补偿，
## 这样 Shader 光束和贴图光束的明暗变化幅度看起来一致。
## 觉得呼吸/闪烁太浅就调到 0.35，太猛就调到 1.0。
@export_range(0.2, 1.0) var shader_breath_gamma: float = 0.5

@export_category("随机闪烁")
## 平时持续细微抖动的强度
@export_range(0.0, 0.5) var noise_strength: float = 0.10
## 两次闪烁判定之间的间隔（秒）
@export var flicker_interval: Vector2 = Vector2(2.0, 6.0)
## 每次闪烁持续时长（秒）
@export var flicker_duration: Vector2 = Vector2(0.08, 0.30)
## 闪烁时最多压暗多少
@export_range(0.0, 1.0) var flicker_depth: float = 0.45
## 到点后真正触发闪烁的概率，其余时候只做呼吸
@export_range(0.0, 1.0) var flicker_chance: float = 0.35

var _beams: Array[Beam] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	if random_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = random_seed
	refresh_lights()


func _process(delta: float) -> void:
	if not enabled:
		return
	for beam: Beam in _beams:
		_tick(beam, delta)


## 重新扫描场景树里的光束。运行时增删了光源可以手动调用一次。
func refresh_lights() -> void:
	_beams.clear()
	for sprite: Sprite2D in _collect_lights():
		_beams.append(_make_beam(sprite))
	if _beams.is_empty():
		push_warning("光束呼吸：%s 下没有找到名字以 \"%s\" 开头的 Sprite2D" % [name, light_name_prefix])


## 需要临时停掉呼吸并恢复原样时调用（例如切场景/暂停演出）
func reset_to_base() -> void:
	for beam: Beam in _beams:
		beam.sprite.modulate = beam.base_color
		beam.sprite.scale = beam.base_scale
		beam.flicker_time = -1.0
		if beam.shader_material != null:
			beam.shader_material.set_shader_parameter("breath_alpha", beam.base_breath)


func _collect_lights() -> Array[Sprite2D]:
	var found: Array[Sprite2D] = []
	_collect_into(self, found)
	return found


func _collect_into(parent: Node, found: Array[Sprite2D]) -> void:
	for child: Node in parent.get_children():
		if child is Sprite2D and String(child.name).begins_with(light_name_prefix):
			found.append(child as Sprite2D)
		if include_descendants:
			_collect_into(child, found)


func _make_beam(sprite: Sprite2D) -> Beam:
	var beam: Beam = Beam.new()
	beam.sprite = sprite
	beam.base_color = sprite.modulate
	beam.base_scale = sprite.scale

	# Shader 光束：复制一份材质，让每个光束的 breath_alpha 互不影响
	var mat: Material = sprite.material
	if mat is ShaderMaterial and _has_breath_alpha(mat as ShaderMaterial):
		var own: ShaderMaterial = (mat as ShaderMaterial).duplicate() as ShaderMaterial
		sprite.material = own
		beam.shader_material = own
		beam.driver = DRIVER_SHADER
		var current: Variant = own.get_shader_parameter("breath_alpha")
		beam.base_breath = 1.0 if current == null else float(current)

	# 每个光束的呼吸节奏都不同：周期随机 + 相位随机，起始时间也错开
	beam.period = _rng.randf_range(breath_period.x, breath_period.y)
	beam.phase = _rng.randf() * TAU
	beam.elapsed = _rng.randf() * beam.period

	# 抖动频率取互不成整数比的值，叠加后不会出现明显循环
	beam.f1 = _rng.randf_range(0.35, 1.10)
	beam.f2 = _rng.randf_range(1.60, 3.40)
	beam.f3 = _rng.randf_range(4.00, 7.00)
	beam.p1 = _rng.randf() * TAU
	beam.p2 = _rng.randf() * TAU
	beam.p3 = _rng.randf() * TAU

	beam.flicker_wait = _rng.randf_range(0.0, flicker_interval.y)
	return beam


func _has_breath_alpha(mat: ShaderMaterial) -> bool:
	var shader: Shader = mat.shader
	return shader != null and shader.code.contains("breath_alpha")


func _tick(beam: Beam, delta: float) -> void:
	beam.elapsed += delta

	# 1. 呼吸曲线：余弦取反再 smoothstep，暗↔亮过渡柔和，两端会稍作停留
	var wave: float = 0.5 - 0.5 * cos(beam.elapsed * TAU / beam.period + beam.phase)
	wave = smoothstep(0.0, 1.0, wave)
	var level: float = lerpf(brightness_min, brightness_max, wave)

	# 2. 持续的细微抖动：三组正弦叠加，只往下压，模拟火光的不稳定
	var wobble: float = (sin(beam.elapsed * beam.f1 + beam.p1) \
		+ 0.6 * sin(beam.elapsed * beam.f2 + beam.p2) \
		+ 0.35 * sin(beam.elapsed * beam.f3 + beam.p3)) / 1.95
	level *= 1.0 - noise_strength * maxf(wobble, 0.0)

	# 3. 随机闪烁：一次短促的压暗，期间带高频抖动，末尾快速收回
	if beam.flicker_time >= 0.0:
		beam.flicker_time += delta
		var progress: float = beam.flicker_time / beam.flicker_length
		if progress >= 1.0:
			beam.flicker_time = -1.0
		else:
			var envelope: float = (1.0 - progress) * (1.0 - progress)
			var shiver: float = 0.55 + 0.45 * sin(beam.flicker_time * beam.flicker_speed + beam.p2)
			level *= 1.0 - beam.flicker_amp * envelope * shiver
	else:
		beam.flicker_wait -= delta
		if beam.flicker_wait <= 0.0:
			beam.flicker_wait = _rng.randf_range(flicker_interval.x, flicker_interval.y)
			if _rng.randf() < flicker_chance:
				beam.flicker_time = 0.0
				beam.flicker_length = maxf(_rng.randf_range(flicker_duration.x, flicker_duration.y), 0.01)
				beam.flicker_amp = flicker_depth * _rng.randf_range(0.55, 1.0)
				beam.flicker_speed = _rng.randf_range(22.0, 46.0)

	level = clampf(level, 0.0, 1.0)

	# 4. 写回：Shader 光束驱动 breath_alpha，贴图光束驱动 modulate:a
	if beam.driver == DRIVER_SHADER:
		var value: float = beam.base_breath * pow(level, shader_breath_gamma)
		beam.shader_material.set_shader_parameter("breath_alpha", value)
	else:
		var alpha: float = clampf(beam.base_color.a * level, 0.0, 1.0)
		beam.sprite.modulate = Color(beam.base_color.r, beam.base_color.g, beam.base_color.b, alpha)

	if scale_breath > 0.0:
		var ratio: float = 1.0 + scale_breath * (wave * 2.0 - 1.0)
		beam.sprite.scale = beam.base_scale * ratio
