extends GPUParticles2D

@export var target: Node2D  # 拖入你的玩家或摄像机
@onready var camera_2d: Camera2D = $"../Camera2D"


func _process(_delta):
	if target:
		global_position = target.global_position
