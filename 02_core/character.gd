## 角色抽象类
extends CharacterBody2D
class_name Character

# 角色参数
@export var max_hp:int = 100
# 基础移动参数
@export_group("基础移动参数")
@export var speed: = 300.0                   #移动速度
@export var max_fall_speed := 900.0          #最大下降速度
@export_range(0.0, 1.0) var friction: = 0.2  #摩擦力
# 重力[默认： 980.0]
#var gravity: int = ProjectSettings.get_setting("physics/2d/default_gravity")
var gravity: float = 1000.0

# 节点初始化
# 精灵图
@warning_ignore("unused_private_class_variable")
@onready var _sprite: Node2D = $Sprite2D
# 动画
#@onready var _animation_player: AnimationPlayer = $AnimationPlayer #废弃
@onready var _animation_tree: AnimationTree = $AnimationTree
@onready var _animation_state_machine: AnimationNodeStateMachinePlayback = _animation_tree.get("parameters/playback")
# 状态机
@onready var state_machine: StateMachine = $StateMachine 
# 生命组件
var health: Health
# 攻击组件
var hit_box: HitBox
# 反击组件
var counter_box: CounterBox
# 受击组件
var hurt_box: HurtBox
# VFX组件
var vfx: BaseVFX

var current_animation: String = ""      # 当前动画名称
var facing_direction:int = 1               # 朝向
var direction: float = 0                # 水平方向向量

var allow_gravity := true               # 是否允许应用重力

var is_knocked: = false                 # 是否被击退
@export var knock_back_power:Vector2 = Vector2(30, 30)#被击退的速度向量
@export var knock_back_duration:float = 0.2 #被击退持续间

@export var heavy_damage_threshold:float = 0.01  # 重击阈值
@export var heavy_knock_back_power:Vector2 = Vector2(60, 50)#被重击的速度向量
@export var heavy_knock_back_duration:float = 0.2 #被重击持续时间

var is_invincible: = false          #是否无敌状态

func _ready() -> void:
	
	health = get_node_or_null("HealthComponent")
	# 攻击组件
	hit_box = get_node_or_null("HitBoxComponent")
	# 受击组件
	hurt_box = get_node_or_null("HurtBoxComponent")
	# VFX组件
	vfx = get_node_or_null("VFX")
	
	# 状态机初始化
	if state_machine:
		state_machine.initialize(self)
	_init_components()
	
## 初始化组件	
func _init_components():
	# 生命组件
	if health:
		health.init_health(max_hp)
		health.damaged.connect(_on_damaged)
		health.died.connect(_on_died)
	# 攻击组件
	if hit_box:
		hit_box.hit.connect(_on_hit)
	# 受击组件
	if hurt_box:
		hurt_box.hurt.connect(_on_hurt) 
		hurt_box.stunned.connect(_on_stunned)
	#	
	counter_box = get_node_or_null("CounterComponent") as CounterBox
	if counter_box:
		counter_box.counter.connect(_on_counter)
		
func _physics_process(delta: float) -> void:
	# 碰撞检测更新状态
	_collision_detection()  
	# 处理当前帧的输入
	_handle_input()
	# 处理状态机当前状态
	state_machine.physics_process(delta)
	## 应用地面摩擦力
	#_apply_ground_friction()
	## 应用重力
	_apply_gravity(delta)
	# 应用最终移动
	move_and_slide()
	
## 应用重力
func _apply_gravity(delta: float) -> void:
	if allow_gravity && not is_on_floor():
		velocity.y = min(velocity.y + gravity * delta, max_fall_speed)	

## 播放动画 ## 废弃 
#func play_animation(anim_name: StringName = &"", 
					#custom_speed: float = 1.0, 
					#from_end: bool = false, 
					#force_restart: bool = false) -> void:
	#_animation_player.play(anim_name, -1, custom_speed, from_end)
	
func play_animation(anim_name: StringName = &"") -> void:
	#if current_animation != anim_name:
		#current_animation = anim_name
	_animation_state_machine.travel(anim_name)
	
## 是否正在移动
func is_moving() -> bool:
	return abs(velocity.x) > 0.1
	
## 设置速度并根据条件设置翻转逻辑
func set_character_velocity(_velocity: Vector2, _flip_based_on_velocity:bool = true) -> void:
	if is_knocked: #如果被击退不设置速度
		return
	set_velocity(_velocity)
	
	if _flip_based_on_velocity : _update_facing_direction()
	
## 设置击退	
func _knockback(knock_back: Vector2, duration: float) -> void:
	if is_knocked: return
	is_knocked = true
	velocity = knock_back
	await get_tree().create_timer(duration).timeout
	velocity = Vector2.ZERO
	is_knocked = false
	
## 延时到下一帧切换状态机状态	
func change_state_delay(state_name) -> void:
	await get_tree().physics_frame
	state_machine.change_state(state_name)
		
## 应用地面摩擦力
func _apply_ground_friction() -> void:
	if is_on_floor() and abs(velocity.x) > 0.1:
		velocity.x *= (1 - friction)

## 碰撞检测更新状态 需要子类自行处理 
func _collision_detection() -> void:
	pass

## 处理控制输入 需要子类自行处理
func _handle_input() ->void:
	pass
	
## 更新朝向 需要子类自行处理
func _update_facing_direction() -> void:
	pass
	
# =========================================================
# 信号回调
# =========================================================

#攻击到目标的回调函数
func _on_hit(_hurtbox: HurtBox) -> void:
	# 命中反馈
	# 比如 hitstop、音效
	pass
	
func _on_counter(_hurtbox: HurtBox) -> void:
	pass

#被攻击到，伤害还未生效
func _on_hurt(_info: DamageInfo) -> void:
	#逻辑决策
	pass

#伤害已经生效
func _on_damaged(_info: DamageInfo) -> void:
	#视觉/音效反馈
	pass

func _on_stunned(_counter_box: CounterBox) -> void:
	pass
	


func _on_died(_info: DamageInfo) -> void:
	pass
