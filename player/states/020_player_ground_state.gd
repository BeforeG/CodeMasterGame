extends PlayerState
class_name PlayerGroundState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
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
		if player.up_pressed:
			state_machine.change_state(&"Attack/UpAttack")
		else:
			state_machine.change_state(&"Attack/Attack_1")
		return	
	if player.heavy_attack_pressed:
		if player.up_pressed:
			state_machine.change_state(&"Attack/DragonRiseAttack")
			return
		else:
			state_machine.change_state(&"Attack/Attack_3")
			return


func _exit() -> void:
	super()
