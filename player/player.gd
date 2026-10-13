extends Character #Character类继承CharacterBody2D
class_name Player

# 角色参数设置
# 基础移动参数
@export_group("控制参数")
@export var can_turn_in_air: = true     #空中是否能变向
@export var jump_velocity: = 500.0      #起跳速度
@export var jump_cut_height: = 0.5      #跳跃高度控制系数

@export var coyote_time: = 0.15          #土狼时间窗口
@export var jump_buffer_time := 0.15     #跳跃缓冲

@export var air_friction: = 150.0       #空中阻力（每秒减多少速度）
@export var air_acceleration: = 20000.0       #空中变向加速度

#@export var dash_speed: = 600.0         #冲刺速度
#@export var dash_cooldown_time: = 0.1   #冲刺冷却时间
#@export var dash_duration: = 0.5        #冲刺持续时长

@export var wall_slide_speed: = 500.0   #墙上下滑速度
@export var wall_friction: = 1500.0      #墙面阻力（每秒减多少速度）
@export var wall_jump_velocity: = Vector2(speed, jump_velocity) * 0.8 #墙上起跳速度 TODO 暂时和地面速度一致
@export var wall_jump_cooldown: = 0.4  #离墙锁定输入冷却时间

@export_group("攻击参数")

#@export var combo_reset_time: = 0.8    #攻击间隔超过此值将不能连击
#@export var jump_attack_velocity: = Vector2(200, 100)  #角色下落攻击速度向量 
@export var counter_attack_duration: = 0.2  #弹反状态持续时间

# 角色状态
#var can_double_jump:bool = true #TODO 连跳
var jump_pressed:bool = false
var dash_pressed:bool = false
var down_pressed:bool = false
var up_pressed:bool = false
var attack_pressed:bool = false
var heavy_attack_pressed:bool = false
var block_pressed:bool = false
#var counter_attack_pressed:bool = false

var _coyote_timer:float = 0.0            #土狼时间计时器
var _jump_buffer_timer:float = 0.0       #跳跃缓冲计时器
#var dash_cooldown_timer:float = 0.0      #冲刺冷却计时器 状态机负责重置
var wall_jump_cooldown_timer:float = 0.0 #离墙锁定输入计时器 状态机负责重置
var combo_reset_timer:float = 0.0        #连击计时器  状态机负责重置

var wall_detected:bool = false
var can_move: bool = true	
var can_wall_jump: bool = false


@onready var up_raycast: RayCast2D = %UpRayCast
@onready var down_raycast: RayCast2D = %DownRayCast

const ATTACK_DATA_LIST := [
	preload("uid://bku076aw318jn"),#attack_1
	preload("uid://dhcc2mbmalyt"),#attack_2
	preload("uid://cps7dhb53wxt1"),#attack_3
	preload("uid://d2cqjcoteiytt"), #air_attack
	preload("uid://cx8xybp4a053x"), # air_heavy_attack
	preload("uid://bfmj21y4l8ujd"), #up_attack
	preload("uid://cb21a7i6inr45"), #up_air_attack
	preload("uid://saw2l75mbj3s"), #dash
	preload("uid://qr7t37r2g5id"), #dash_light_attack
	preload("uid://ovtv830mu38f"), #dash_heavy_attack
	preload("uid://be8a7ktm6n5gu"), #batter_attack
	preload("uid://boxd58f6dv8aj"), #dragon_rise_attack
	preload("uid://bsqcm2qevak5c"), #back_dash
	preload("uid://it8idiv8hd20"), #block
]

func _ready() -> void:
	state_machine.register(&"IdleState", PlayerIdleState.new(), self)
	state_machine.register(&"RunState", PlayerRunState.new(), self)
	state_machine.register(&"FallState", PlayerFallState.new(), self)
	state_machine.register(&"JumpState", PlayerJumpState.new(), self)
	#state_machine.register(&"DashState", PlayerDashState.new(), self) #Dash状态用技能取代了
	state_machine.register(&"WallState", PlayerWallState.new(), self)
	state_machine.register(&"WallJumpState", PlayerWallJumpState.new(), self)
	state_machine.register(&"CrouchState", PlayerCrouchState.new(), self)
	
	# 注册所有攻击
	for attack_data in ATTACK_DATA_LIST:
		var state := PlayerCombatState.new()
		state.setup(attack_data)   #装载技能数据
		state_machine.register(&"Attack/" + attack_data.id, state, self)
		
		SkillSystem.register(attack_data)

	super()

func _physics_process(delta: float) -> void:
	# 更新player特有的计数器
	_update_timer(delta)
	super(delta)
	
	
func _update_timer(delta: float) -> void:
	# 1. 更新土狼计时器
	if is_on_floor():
		_coyote_timer = coyote_time
	else:
		_coyote_timer -= delta
		if _coyote_timer < 0:
			_coyote_timer = 0

	# 2. 更新跳跃缓冲计时器
	#if Input.is_action_just_pressed(&"Jump"): 
	if jump_pressed:
		_jump_buffer_timer = jump_buffer_time
	else:
		_jump_buffer_timer -= delta
		if _jump_buffer_timer < 0:
			_jump_buffer_timer = 0
			
	# 3. 更新冲刺cd计时器	
	#if dash_cooldown_timer > 0:
		#dash_cooldown_timer -= delta
	
	# 4. 更新连击计时器
	if combo_reset_timer > 0:
		combo_reset_timer -= delta 
	
	# 5. 更新离墙锁定输入计时器
	if wall_jump_cooldown_timer > 0:
		wall_jump_cooldown_timer -= delta 
	
#是否可以使用连击
func can_combo() -> bool:
	return combo_reset_timer > 0

#设置是否可以移动	
func set_can_move(value:bool) -> void:
	can_move  = value
	if not value:
		velocity.x = 0     # 锁定移动时立刻清空水平速度
		
#设置是否可以在墙上跳跃 用来起跳动画
func set_can_wall_jump(value:bool) -> void:	
	can_wall_jump  = value

#是否可以冲刺
func can_dash() -> bool:
	#return ((dash_cooldown_timer <= 0.0) 
		#and (not wall_detected) 
		#and (not state_machine.current_state.name == "DashState"))
	return (not wall_detected 
		and (not state_machine.current_state.name == &"Attack/Dash")
		and (not state_machine.current_state.name == &"Attack/BackDash")
		and (not state_machine.current_state.name == &"WallJumpState"))

#可以跳跃	
func can_jump() -> bool:
	return is_on_floor() or _coyote_timer > 0

#想要跳跃
func wants_to_jump() -> bool:
	return _jump_buffer_timer > 0
	
#给攻击状态中转做的桥接，动画无法直接调用状态中的函数
func on_anim_event(event_name: String) -> void:
	var state:BaseState = state_machine.current_state
	if state.has_method("on_anim_event"):
		state.on_anim_event(event_name)	

#override
func _collision_detection() -> void:
	wall_detected = up_raycast.is_colliding() and down_raycast.is_colliding()
	
#override
func _handle_input() ->void:
	if not can_move or wall_jump_cooldown_timer > 0: 
		direction = 0
		jump_pressed = false
	else:
		direction = Input.get_axis(&"Left", &"Right")
		jump_pressed = Input.is_action_just_pressed(&"Jump")
	#判断当前帧
	dash_pressed = Input.is_action_just_pressed(&"Dash") 
	attack_pressed = Input.is_action_just_pressed(&"Attack")
	heavy_attack_pressed = Input.is_action_just_pressed(&"HeavyAttack")  
	#判断持续按压
	#attack_pressed = Input.is_action_pressed(&"Attack") 
	block_pressed = Input.is_action_pressed(&"Block") 
	down_pressed = Input.is_action_pressed(&"Down") 
	up_pressed = Input.is_action_pressed(&"Up") 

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
	

	
	
