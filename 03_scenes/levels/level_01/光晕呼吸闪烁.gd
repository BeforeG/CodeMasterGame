extends PointLight2D

@export var base_energy: float = 4.0     # 基础亮度
@export var flicker_strength: float = 0.8# 闪烁幅度（越小越柔和）
@export var flicker_speed: float = 2.5    # 闪烁速度（越小越慢）

var time_passed: float = 0.0

func _process(delta):
	time_passed += delta
	
	# 核心逻辑：两个不同频率的正弦波叠加，模拟自然的不规则律动
	var wave1 = sin(time_passed * flicker_speed)
	var wave2 = sin(time_passed * flicker_speed * 2.7) * 0.5 # 辅助频率，产生细微变化
	
	# 将波形范围归一化到 -1 到 1 之间
	var smooth_noise = (wave1 + wave2) / 1.5 
	
	# 应用到能量上
	energy = base_energy + smooth_noise * flicker_strength
