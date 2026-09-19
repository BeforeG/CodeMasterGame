extends PlayerState
class_name PlayerDashState

var duration_timer:float = 0;

func _ready() -> void:
	super()
	
func _enter() -> void:
	player.dash_cooldown_timer = player.dash_cooldown_time
	player.velocity.x = player.facing_direction * player.dash_speed
	player.velocity.y = 0
	player._animation_player.play("Dash")
	duration_timer = player.dash_duration
	

func _physics_update(delta: float) -> void:
	cancel_dash_if_needed()
	duration_timer -= delta
	if duration_timer <= 0:
		if player.is_on_floor():
			state_machine.change_state("IdleState")
		else:
			state_machine.change_state("FallState")
			
	player.velocity.x = player.facing_direction * player.dash_speed

func _exit() -> void:
	player.dash_cooldown_timer = player.dash_cooldown_time;
	player.velocity.x = 0
	
func cancel_dash_if_needed() -> void:
	if player.wall_detected:
		if player.is_on_floor():
			state_machine.change_state("IdleState");
		else:
			state_machine.change_state("WallState");
	
