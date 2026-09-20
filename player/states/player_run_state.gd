extends PlayerGroundState
class_name PlayerRunState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.play_animation(&"Run")

func _physics_update(delta: float) -> void:
	super(delta)
	if(player.direction == 0 || player.wall_detected):
		state_machine.change_state(&"IdleState");
		return
	player.set_character_velocity(Vector2(
		player.direction * player.speed, player.velocity.y))
			
func _exit() -> void:
	super()
			
			
