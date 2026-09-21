## 角色抽象类
extends CharacterBody2D
class_name Character

# 基础移动参数
@export_group("基础移动参数")
@export var speed: = 300.0                   #移动速度
@export var max_fall_speed := 900.0          #最大下降速度
@export_range(0.0, 1.0) var friction: = 0.2  #摩擦力
# 重力[默认： 980.0]
var gravity: int = ProjectSettings.get_setting("physics/2d/default_gravity")


# 动画参数
#@export_group("动画参数")
#@export var base_animation_speed = 1.0
#@export var max_animation_speed = 1.5
#@export var wall_slide_anim_scale = 0.7
#@export_range(0.0, 2.0) var speed_scale_factor = 0.5

# 混合空间参数 暂时没用
#@export_group("Blend Space")
#@export var air_blend_threshold = 1.0

# 节点初始化
# 精灵图
@onready var _sprite: Node2D = $Sprite2D
# 动画
#@onready var _animation_player: AnimationPlayer = $AnimationPlayer #废弃
@onready var _animation_tree: AnimationTree = $AnimationTree
@onready var _animation_state_machine: AnimationNodeStateMachinePlayback = _animation_tree.get("parameters/playback")

# 状态机
@onready var state_machine: StateMachine = $StateMachine

var current_animation: String = ""      # 当前动画名称
var facing_direction: = 1               # 朝向
var direction: float = 0                # 水平方向向量

var is_knocked: = false                 # 是否被击退


func _ready() -> void:
	# 初始化状态机中的所有状态
	if state_machine:
		state_machine.initialize(self)

func _physics_process(delta: float) -> void:
	# 处理当前帧的输入
	_handle_input()
	# 处理状态机当前状态
	state_machine.physics_process(delta)
	## 应用地面摩擦力
	#_apply_ground_friction()
	# 应用最终移动
	move_and_slide()
	# 更新动画参数
	_update_animation_parameters()

## 播放动画 ## 废弃 
#func play_animation(anim_name: StringName = &"", 
					#custom_speed: float = 1.0, 
					#from_end: bool = false, 
					#force_restart: bool = false) -> void:
	#_animation_player.play(anim_name, -1, custom_speed, from_end)
	
func play_animation(anim_name: StringName = &"") -> void:
	if current_animation != anim_name:
		current_animation = anim_name
		_animation_state_machine.travel(anim_name)
	
## 是否正在移动
func is_moving() -> bool:
	return abs(velocity.x) > 0.1
	
## 设置速度		
func set_character_velocity(velocity: Vector2) -> void:
	if is_knocked: #如果被击退不设置速度
		return
	set_velocity(velocity)
	_update_facing_direction()
	
## 延时设置击退状态	
func _knocked_delay(knock_back: Vector2, duration: float) -> void:
	is_knocked = true
	velocity = knock_back
	await get_tree().create_timer(duration).timeout
	velocity = Vector2.ZERO
	is_knocked = false
	
## 延时到下一帧切换状态	
func change_state_delay(state_name) -> void:
	await get_tree().physics_frame
	state_machine.change_state(state_name)
		
## 应用地面摩擦力
func _apply_ground_friction() -> void:
	if is_on_floor() and abs(velocity.x) > 0.1:
		velocity.x *= (1 - friction)

## 当前状态的动画结束后，回调该函数		
func set_current_animation_finished() -> void:
	state_machine.current_state.animation_finished = true
		
## 更新动画参数
func _update_animation_parameters() -> void:
	pass
	## 更新动画速度
	#var speed_scale = base_animation_speed
	#if is_moving():
		## 根据移动速度调整动画速度
		#var speed_factor = abs(velocity.x) / SPEED * speed_scale_factor
		#speed_scale = base_animation_speed + speed_factor * (max_animation_speed - base_animation_speed)
	#elif is_on_wall() and velocity.y > 0:
		## 墙壁滑行时减慢动画
		#speed_scale = wall_slide_anim_scale
	#_animation_tree["parameters/TimeScale/scale"] = speed_scale
	#
	## 更新Move状态的混合位置
	#if current_animation == "Move":
		#var blend_pos = 0.0  # 默认为移动动画
		#if not is_on_floor():
			## 在空中时，根据垂直速度更新混合位置
			#blend_pos = clampf(velocity.y / (JUMP_VELOCITY * air_blend_threshold), -1.0, 1.0)
		#_animation_tree["parameters/StateMachine/Move/blend_position"] = blend_pos

	
## 处理控制输入 需要子类自行处理
func _handle_input() ->void:
	pass
	
## 更新朝向 需要子类自行处理
func _update_facing_direction() -> void:
	pass
