extends Character #Character类继承CharacterBody2D
class_name Player

# 角色参数设置
# 基础移动参数
@export_group("Movement")
@export var can_turn_in_air: = true     #空中是否能变向
@export var jump_velocity: = 450.0      #起跳速度
@export var jump_cut_height := 0.5      #跳跃高度控制系数
@export var coyote_time := 0.1          #土狼时间窗口
@export var air_friction := 100.0       #空中阻力（每秒减多少速度）
@export var air_acceleration: = 20000            #空中变向加速度

@export var dash_speed := 600.0         #冲刺速度
@export var dash_cooldown_time := 0.1   #冲刺冷却时间
@export var dash_duration := 0.3        #冲刺持续时长

@export var wall_slide_speed: = 250.0   # 墙上下滑速度
@export var wall_friction := 250.0      # 墙面阻力（每秒减多少速度）
@export var wall_jump_velocity: = Vector2(200.0, 400.0) #墙上起跳速度

@export var attack_velocity = [Vector2(50, 50), Vector2(0, 0), Vector2(50, 150)] #角色攻击速度向量
@export var attack_velocity_duration = 0.3 #角色攻击初速度持续时间
@export var combo_reset_time: = 0.8    #攻击间隔超过此值将不能连击
var combo_reset_timer := combo_reset_time #连击计时器 

@export var jump_attack_velocity = Vector2(200, 100)  #角色跳跃攻击速度向量 

# 攻击组件
@onready var hit_box: HitBox = $HitBoxComponent

## 玩家正常时应与层2和层3碰撞（二进制110，十进制6）
#var normal_mask = (1 << 1) | (1 << 2)
## 按下"下"键时，玩家应与层2碰撞，忽略层3（二进制100，十进制4）
#var pass_through_mask = 1 << 1

# 角色状态
var can_double_jump: = true
var jump_pressed: = false
var dash_pressed: = false
var down_pressed: = false
var attack_pressed: = false

var facingRight: = true  #角色初始是否朝右

var dash_cooldown_timer := 0.0

var wall_detected: = false

@onready var up_raycast: RayCast2D = %UpRayCast
@onready var down_raycast: RayCast2D = %DownRayCast

func _ready() -> void:
	super()
	hit_box.monitoring = false    # 默认关，攻击帧才开
	hit_box.monitorable = false   # Hitbox 不需要被别人检测，关掉省性能
	
	#hurt_box.monitoring = false    # Hurtbox 不主动检测别人
	#hurt_box.monitorable = true    # 但能被 Hitbox 检测到

func _physics_process(delta: float) -> void:
	dash_cooldown_timer -= delta   #冲刺cd计时器计时
	combo_reset_timer -= delta     #连击计时器计时
	raycast_collision_detection()  #检测射线更新状态
	super(delta)
	
# 处理控制输入
func _handle_input() ->void:
	direction = Input.get_axis(&"Left", &"Right")
	#判断当前帧
	jump_pressed = Input.is_action_just_pressed(&"Jump")
	dash_pressed = Input.is_action_just_pressed(&"Dash") 
	attack_pressed = Input.is_action_just_pressed(&"Attack") 
	#判断持续按压
	down_pressed = Input.is_action_pressed(&"Down") #持续下降

#是否可以使用连击
func can_combo() -> bool:
	return combo_reset_timer > 0

#是否可以冲刺
func can_dash() -> bool:
	return (dash_cooldown_timer <= 0.0) && (not wall_detected) && (not state_machine.current_state.name == "DashState")
	
#射线检测是否遇到墙面
func raycast_collision_detection() -> void:
	wall_detected = up_raycast.is_colliding() && down_raycast.is_colliding()
	
#根据速度方向和sprite朝向更新人物方向，在调用之前必须先更新速度
func _update_facing_direction() -> void:
	if signf(velocity.x) != 0:
		if(velocity.x > 0 && facing_direction < 0) || (velocity.x < 0 && facing_direction > 0):
			_sprite.scale.x *= -1
			facing_direction *= -1
			up_raycast.target_position.x *= -1
			down_raycast.target_position.x *= -1
			hit_box.scale.x *= -1


	

	
	
