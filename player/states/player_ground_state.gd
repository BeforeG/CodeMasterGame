extends PlayerState
class_name PlayerGroundState

func _ready() -> void:
	super()
	
func _enter() -> void:
	pass

func _physics_update(delta: float) -> void:

	if not player.is_on_floor() && player.velocity.y <= 0:
		state_machine.change_state("FallState")
		return
	if player.jump_pressed:
		state_machine.change_state("JumpState")
		return	
	if player.attack_pressed:
		state_machine.change_state("AttackState")

	
			#//this.player.velocity.y< 0 防止动画切换跳帧
		#if (this.player.velocity.y <= 0 && cha)
			#this.stateMachine.change(this.player.fallState);


func _exit() -> void:
	pass
