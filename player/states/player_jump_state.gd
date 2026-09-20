extends PlayerAiredState
class_name PlayerJumpState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.set_character_velocity(Vector2(
			player.velocity.x,
		   -player.jump_velocity))
	player.play_animation(&"Jump")

func _physics_update(delta: float) -> void:
	super(delta)
	if (player.velocity.y > 0 && state_machine.current_state.name != &"JumpAttackState"):
		state_machine.change_state(&"FallState")	

func _exit() -> void:
	super()
