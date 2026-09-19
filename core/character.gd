## 角色抽象类
extends CharacterBody2D
class_name Character

# 基础移动参数
@export_group("基础移动参数")
@export var speed: = 300.0                   #移动速度
@export var max_fall_speed := 900.0
@export_range(0.0, 1.0) var friction: = 0.2 #摩擦力
# 重力[默认： 980.0]
var gravity: int = ProjectSettings.get_setting("physics/2d/default_gravity")

# 动画参数 暂时没用
#@export_group("Animation")
#@export var base_animation_speed = 1.0
#@export var max_animation_speed = 1.5
#@export var wall_slide_anim_scale = 0.7
#@export_range(0.0, 1.0) var speed_scale_factor = 0.5

# 混合空间参数 暂时没用
#@export_group("Blend Space")
#@export var air_blend_threshold = 1.0

# 节点初始化
# 精灵图
@onready var _sprite: Node2D = $Sprite2D
# 动画
@onready var _animation_player: AnimationPlayer = $AnimationPlayer
# 状态机
@onready var state_machine: StateMachine = $StateMachine

# 当前动画名称
var current_animation: String = ""
var facing_direction: = 1       #朝向
# 水平方向向量
var direction: float = 0

func _ready() -> void:
	# 初始化状态机
	if state_machine:
		state_machine.initialize(self)


func _physics_process(delta: float) -> void:
	# 处理每一帧的输入
	_handle_input()
	
	state_machine.physics_process(delta)

	# 应用地面摩擦力
	_apply_ground_friction()
	# 应用最终移动
	move_and_slide()
	# 更新动画参数
	_update_animation_parameters()

## 播放动画
@warning_ignore("unused_parameter")
func play_animation(anim_name: String, force_restart: bool = false) -> void:
	pass
	
## 是否正在移动
func is_moving() -> bool:
	return abs(velocity.x) > 0.1
		
## 应用重力
func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

## 更新朝向
func update_facing_direction() -> void:
	pass
			

## 应用地面摩擦力
func _apply_ground_friction() -> void:
	if is_on_floor() and abs(velocity.x) > 0.1:
		velocity.x *= (1 - friction)
		
## 更新动画参数 NOTE 这里先不执行
func _update_animation_parameters() -> void:
	##TODO
	pass
	
# 处理控制输入
func _handle_input() ->void:
	pass
