extends PlayerAiredState
class_name PlayerJumpState

const JUMP_OFFSET_RATIO:float = 0.06          # 原 -10 的等价比例
const PUSH_DOWN_THRESHOLD_RATIO:float = 0.04  # 原 num3 > 20 的等价比例

var _jump_damping:float = 1.0 #起跳时的阻尼系数
var _jump_min_ticks:int = 10      #关闭重力的需要的最小帧数
var _jump_min_ticks_counter:int = _jump_min_ticks
var _jump_multiplier:float = 1.0    #起跳速度系数

var _is_double_jump:bool = false #是否双跳

#状态标志位
var _jump_state_pushing_down:bool = false 

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	_jump_damping = 1.0
	_jump_min_ticks = 12 if _is_double_jump else 10 
	_jump_multiplier = 1.0  
	_jump_min_ticks_counter = _jump_min_ticks
	_is_double_jump = false

	_jump_state_pushing_down = false
	
	if _jump_min_ticks > 0: #需要暂时关闭重力
		player.allow_gravity = false

	#player.set_character_velocity(Vector2(
		#signf(player.direction) * player.speed if player.direction != 0.0 else 0.0,
		#player.jump_velocity * _jump_multiplier))
		
func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
	if _jump_state_pushing_down and player.velocity.y >= 0:
		state_machine.change_state(&"FallState")
		return	

	#计算阻尼
	var num2 = 50.0 if _is_double_jump else 100.0
	var num3: float = maxf(0.0, num2 / _jump_damping - 10.0)
	#print("num3===",num3)
	_jump_damping += delta * (20.0 if _is_double_jump else 19.0);
	if not _jump_state_pushing_down:
		player.velocity.y = min(player.velocity.y + player.gravity * delta, player.max_fall_speed)	
		#player.velocity.y += num3
		
	print(player.velocity.y, "=", not _jump_state_pushing_down, "=",_jump_min_ticks_counter, "=",Input.is_action_pressed(&"Jump"))
		
	if (not _jump_state_pushing_down and _jump_min_ticks_counter <=0 and Input.is_action_pressed(&"Jump")):
		print("===============================")
		# 如果最小帧数后还检测到Jump按键，那么再增加一个跳跃速度，同时开启重力
		player.set_character_velocity(Vector2(
			signf(player.direction) * player.speed if player.direction != 0.0 else 0.0,
			player.jump_velocity * (0.22 if _is_double_jump else 0.16) * _jump_multiplier))
		player.allow_gravity = true	
		_jump_state_pushing_down = true
		
	if _jump_min_ticks_counter > 0: #重力禁用帧数计数器
		_jump_min_ticks_counter -= 1
						
func _exit() -> void:
	super()
	player.velocity.y = 0
	player.allow_gravity = true
