extends Node2D

# 暴露给检查器，方便随时调整
@export_group("移动参数")
@export var move_distance: float = 5.0  ## 移动幅度（往左/往右各偏移多少像素）
@export var move_speed: float = 0.3      ## 移动速度（数值越大来回摇晃越快）

var start_pos: Vector2
var time_passed: float = 0.0

func _ready():
	# 记录船出生的初始位置
	start_pos = position

func _process(delta):
	time_passed += delta
	
	# 使用正弦函数计算 X 轴的偏移量
	# sin() 会在 -1 到 1 之间平滑来回变化
	var offset_x = sin(time_passed * move_speed) * move_distance
	
	# 只更新 X 轴，Y 轴保持初始位置不变
	position.x = start_pos.x + offset_x
