extends BaseState
class_name PlayerState

var player: Player
var multiplier:float = 1.0             #水平速度 系数
var accel_factor:float = 8.0           #内部加速系数，固定为 8
var account_for_air_limitation = true  #是否开启空中减速
var air_movement_multiplier = 1.0      #空中减速系数

var h_speed:float = 0

func _ready():
	super()	
	player = character as Player

## 物理更新
func _physics_update(delta: float) -> void:
	super(delta)
	
	if player.has_weapon \
	and InputProvider.consume_released_if_pressed(
		Axis.BLOCK,
		VirtualAxis.VerticalModifier.NONE,
		VirtualAxis.Mode.PRESS,
		true):
			state_machine.change_state(&"Block")
	
	###TODO 从墙上起跳感觉不应该允许冲刺
	#if player.dash_pressed && player.can_dash():
		#if player.is_on_floor():
			#if SkillSystem.can_use(&"Roll"):
				#state_machine.change_state(&"Attack/Roll")
		#else:
			#if SkillSystem.can_use(&"Dash"):			
				#state_machine.change_state(&"Attack/Dash")

# 计算水平运动
func _calculate_horizontal_movement(input:float, delta: float) -> void:
	if is_zero_approx(input):
		h_speed = 0.0
		return
		
	var num:float = player.movement.speed * multiplier
	if account_for_air_limitation and air_movement_multiplier < 1.0:
		num *= air_movement_multiplier
	
	if (h_speed < 0 and input > 0) or (h_speed > 0 and input < 0):
		h_speed = num * input
		return
	
	var num2:float = num * (accel_factor / (1.0 + abs(h_speed) / 200.0)) * delta	
	h_speed = minf(num, h_speed + num2) if input > 0 else maxf(-num, h_speed - num2)
	return	
