extends PlayerState
class_name PlayerGroundState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()

func _physics_update(delta: float) -> void:
	super(delta)
	if player.counter_attack_pressed:
		state_machine.change_state(&"CounterAttackState")
		return
	if not player.is_on_floor() && player.velocity.y <= 0:
		state_machine.change_state(&"FallState")
		return
	if player.can_jump() and player.wants_to_jump():
		state_machine.change_state(&"JumpState")
		return	
	if player.attack_pressed:
		state_machine.change_state(&"AttackState")	
		return	


func _exit() -> void:
	super()
