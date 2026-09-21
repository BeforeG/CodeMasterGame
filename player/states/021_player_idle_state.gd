extends PlayerGroundState
class_name PlayerIdleState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.set_character_velocity(Vector2(0,0))
	player.play_animation(&"Idle")

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	if player.direction == player.facing_direction && player.wall_detected:
		return
	if player.direction != 0:
		player.set_character_velocity(Vector2(
			player.direction * player.speed,
			player.velocity.y))
		state_machine.change_state(&"RunState");
	
func _exit() -> void:
	super()
