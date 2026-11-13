extends ActionTask
class_name PlayerMove

var speed:float = 0
var air_movement_multi_var:float
var multiplier:float = 1.0
var face_movement:bool = true
var once:bool
var account_for_mid_air_limitation:bool
var fixed_movement:bool
var accel_factor:float = 8.0

var movement_x:float

func set_data(_agent:Character, _data:ActionTaskData) -> void:
	super(_agent, _data)
	speed = action_data.speed
	air_movement_multi_var = action_data.air_movement_multi_var
	multiplier = action_data.multiplier
	face_movement = action_data.face_movement
	once = action_data.once
	account_for_mid_air_limitation = action_data.account_for_mid_air_limitation 
	fixed_movement = action_data.fixed_movement
	accel_factor = action_data.accel_factor

func on_execute() -> void:
	super()
	movement_x = agent.movement.controlled_movement.x
	_do()
	if once: end_action(Enums.Status.Success)

func on_update() -> void:
	super()
	_do()

func _do() -> void:
	if not fixed_movement and not GameplayInputHandler.active:
		movement_x = 0
	else:
		_calculate_movement(1 if fixed_movement else InputProvider.horizontal.digital_value)
		if face_movement:
			agent.face()
	agent.movement.set_controlled_movement_x(movement_x)

func _calculate_movement(input:int) -> void:
	if input == 0:
		movement_x = 0
		return
	var num:float = speed * multiplier
	if account_for_mid_air_limitation and air_movement_multi_var < 1.0:
		num *= air_movement_multi_var
	if (movement_x < 0 and input > 0) or (movement_x > 0 and input < 0):
		movement_x = num * input
		return
	var num2:float = (1.0 / Engine.physics_ticks_per_second) * num * (accel_factor / (1.0 + absf(movement_x) / 200))
	movement_x = minf(num, movement_x + num2) if input > 0 else maxf(-num, movement_x - num2)
