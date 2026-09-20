extends EnemyState
class_name EnemyHurtState

func _ready() -> void:
	super()
	
func _enter() -> void:
	character.play_animation(&"Hurt")

func _physics_update(delta: float) -> void:
	super(delta)
	if animation_finished:
		state_machine.change_state(&"IdleState")

func _exit() -> void:
	animation_finished = false
