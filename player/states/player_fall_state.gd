extends PlayerAiredState
class_name PlayerFallState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player._animation_player.play("Fall")

	
func _physics_update(delta: float) -> void:
	super(delta)
	if player.is_on_floor():
		state_machine.change_state("IdleState")
	if player.wall_detected:
		state_machine.change_state("WallState")
			#this.stateMachine.change(this.player.wallSlideState); 

func _exit() -> void:
	super()


	
