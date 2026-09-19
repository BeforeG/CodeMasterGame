extends PlayerGroundState
class_name PlayerRunState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player._animation_player.play("Run")

func _physics_update(delta: float) -> void:
	super(delta)
	if(player.direction == 0 || player.wall_detected):
		state_machine.change_state("IdleState");
		return
	player.velocity.x = player.direction * player.speed
	player.update_facing_direction()
			
func _exit() -> void:
	super()
			
			
