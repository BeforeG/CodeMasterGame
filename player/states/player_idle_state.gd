extends PlayerGroundState
class_name PlayerIdleState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.velocity.x = 0
	player.velocity.y = 0
	
	player._animation_player.play("Idle")

func _physics_update(delta: float) -> void:
	super(delta)
	if player.direction == player.facing_direction && player.wall_detected:
		return
	if player.direction != 0:
		player.velocity.x = player.direction * player.speed
		player.update_facing_direction() 
		state_machine.change_state("RunState");
	

func _exit() -> void:
	super()
