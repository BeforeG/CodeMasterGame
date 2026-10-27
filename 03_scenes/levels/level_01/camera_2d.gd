extends Camera2D

@export var follow_target: Node2D # 将 Player/CameraTarget 拖到这里
@export var smooth_speed: float = 8.0

var _virtual_position: Vector2 # 存储高精度的虚拟位置

func _ready():
	if follow_target:
		_virtual_position = follow_target.global_position
		global_position = _virtual_position.round() # 初始位置取整

func _physics_process(delta):
	if not follow_target: return

	# 1. 虚拟位置进行帧率无关的平滑插值 (追赶目标)
	var t = 1.0 - exp(-smooth_speed * delta)
	_virtual_position = _virtual_position.lerp(follow_target.global_position, t)

	# 2. 将虚拟位置取整，应用到摄像机实际位置
	global_position = _virtual_position.round()
