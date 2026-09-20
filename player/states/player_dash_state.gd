extends PlayerState
class_name PlayerDashState

var duration_timer:float = 0;

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.dash_cooldown_timer = player.dash_cooldown_time
	player.set_character_velocity(Vector2(
		player.facing_direction * player.dash_speed,
		0
	))	
	player.play_animation(&"Dash")
	duration_timer = player.dash_duration
	

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	cancel_dash_if_needed()
	duration_timer -= delta
	
	if duration_timer <= 0:
		if player.is_on_floor():
			state_machine.change_state(&"IdleState")
		else:
			state_machine.change_state(&"FallState")
		return
			
	player.set_character_velocity(Vector2(
		player.facing_direction * player.dash_speed,
		0
	))

func _exit() -> void:
	super()
	player.dash_cooldown_timer = player.dash_cooldown_time;
	player.velocity.x = 0
	
func cancel_dash_if_needed() -> void:
	if player.wall_detected:
		if player.is_on_floor():
			state_machine.change_state(&"IdleState");
		else:
			state_machine.change_state(&"WallState");
	
