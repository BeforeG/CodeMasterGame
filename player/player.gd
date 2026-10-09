extends Character #Character类继承CharacterBody2D
class_name Player

# 角色参数设置
# 基础移动参数
@export_group("Movement")
@export var can_turn_in_air: = true     #空中是否能变向
@export var jump_velocity: = 450.0      #起跳速度
@export var jump_cut_height: = 0.5      #跳跃高度控制系数
@export var coyote_time: = 0.1          #土狼时间窗口
@export var air_friction: = 100.0       #空中阻力（每秒减多少速度）
@export var air_acceleration: = 20000            #空中变向加速度

@export var dash_speed: = 600.0         #冲刺速度
@export var dash_cooldown_time: = 0.1   #冲刺冷却时间
@export var dash_duration: = 0.3        #冲刺持续时长

@export var wall_slide_speed: = 250.0   # 墙上下滑速度
@export var wall_friction: = 250.0      # 墙面阻力（每秒减多少速度）
@export var wall_jump_velocity: = Vector2(200.0, 400.0) #墙上起跳速度

@export var attack_velocity: = [Vector2(50, 50), Vector2(0, 0), Vector2(50, 150)] #角色攻击速度向量
@export var attack_velocity_duration: = 0.3 #角色攻击初速度持续时间
@export var combo_reset_time: = 0.8    #攻击间隔超过此值将不能连击
var combo_reset_timer: = combo_reset_time #连击计时器 

@export var jump_attack_velocity: = Vector2(200, 100)  #角色跳跃攻击速度向量 

@export var counter_attack_duration: = 0.2  #弹反状态持续时间

# 角色状态
var can_double_jump: = true
var jump_pressed: = false
var dash_pressed: = false
var down_pressed: = false
var attack_pressed: = false
var counter_attack_pressed: = false

var facingRight: = true  #角色初始是否朝右

var dash_cooldown_timer: = 0.0

var wall_detected: = false

@onready var up_raycast: RayCast2D = %UpRayCast
@onready var down_raycast: RayCast2D = %DownRayCast

func _ready() -> void:
	super()

func _physics_process(delta: float) -> void:
	dash_cooldown_timer -= delta   #冲刺cd计时器计时
	combo_reset_timer -= delta     #连击计时器计时
	super(delta)
	
#是否可以使用连击
func can_combo() -> bool:
	return combo_reset_timer > 0

#是否可以冲刺
func can_dash() -> bool:
	return (dash_cooldown_timer <= 0.0) && (not wall_detected) && (not state_machine.current_state.name == "DashState")
	
#override
func _collision_detection() -> void:
	wall_detected = up_raycast.is_colliding() && down_raycast.is_colliding()
	
#override
func _handle_input() ->void:
	direction = Input.get_axis(&"Left", &"Right")
	#判断当前帧
	jump_pressed = Input.is_action_just_pressed(&"Jump")
	dash_pressed = Input.is_action_just_pressed(&"Dash") 
	counter_attack_pressed = Input.is_action_just_pressed(&"CounterAttack") 
	#判断持续按压
	attack_pressed = Input.is_action_pressed(&"Attack") 
	down_pressed = Input.is_action_pressed(&"Down") #持续下降

#override	
#根据速度方向和sprite朝向更新人物方向，在调用之前必须先更新速度
func _update_facing_direction() -> void:
	if signf(velocity.x) != 0:
		if(velocity.x > 0 && facing_direction < 0) || (velocity.x < 0 && facing_direction > 0):
			_sprite.scale.x *= -1
			facing_direction *= -1
			up_raycast.target_position.x *= -1
			down_raycast.target_position.x *= -1
			hit_box.scale.x *= -1
			counter_box.scale.x *= -1

#override
func _on_take_damaged(_hit_box:HitBox) -> void:
	var target = _hit_box.owner
	var knock_direction = 1 if target.global_position.x < global_position.x else -1
	_knockback(Vector2(knock_back_power.x * knock_direction, -knock_back_power.y), knock_back_duration)
	vfx.play_on_damage_vfx()
	
# =========================================================
# 信号回调
# =========================================================

#攻击到目标的回调函数
func _on_hit(_hurtbox: HurtBox) -> void:
	super(_hurtbox)
	#print("player_on_hit:", _hurtbox)
	# 命中反馈
	# 比如 hitstop、音效
	pass
	
func _on_counter(_hurtbox: HurtBox) -> void:

	
	#缓动  TODO
	#var tween = create_tween()
	#var _default_scale := 1.0
	#var duration: float = 1
	#var target_scale: float = 0.3
	#var ease_time: float = 0.1
	#tween.tween_method(_set_time_scale, Engine.time_scale, target_scale, ease_time)
	#tween.tween_interval(duration)
	#tween.tween_method(_set_time_scale, target_scale, _default_scale, ease_time)
	
	if state_machine.current_state.name == "CounterAttackState":
		state_machine.current_state.counter_successed = true

func _set_time_scale(v: float):
	Engine.time_scale = v		
	
#被攻击到，伤害还未生效
func _on_hurt(_info: DamageInfo) -> void:
	#逻辑决策受伤逻辑
	super(_info)

#伤害已经生效
func _on_damaged(_info: DamageInfo) -> void:
	#视觉/音效反馈
	super(_info)

func _on_stunned(_counter_box: CounterBox) -> void:
	pass

func _on_died(_info: DamageInfo) -> void:
	pass
	

	
	
