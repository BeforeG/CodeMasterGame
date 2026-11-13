extends SubViewport

@export var main_camera: Camera2D      # 拖入主相机 Camera2D
@export var reflection_camera: Camera2D # 拖入 ReflectionCamera
@export var water_line_y: float = 500.0 # 水面在游戏里的 Y 坐标

func _ready():
	# 共享主场景的渲染世界
	world_2d = get_viewport().world_2d
	# 副相机垂直翻转
	reflection_camera.scale.y = -1 

func _process(_delta):
	if main_camera and reflection_camera:
		# 水平跟随主相机
		reflection_camera.global_position.x = main_camera.global_position.x
		
		# 垂直镜像翻转
		# 主相机往下走多少，副相机就往上走多少
		var offset = main_camera.global_position.y - water_line_y
		reflection_camera.global_position.y = water_line_y - offset
