extends PlayerAiredState
class_name PlayerWallJumpState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.play_animation(&"Jump");
	player.set_character_velocity(Vector2(
		-player.wall_jump_velocity.x * player.facing_direction,
		-player.wall_jump_velocity.y
	))

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态	
		
	if player.velocity.y >= 0:
		state_machine.change_state(&"FallState")
	if player.wall_detected:
		state_machine.change_state(&"WallState")

func _exit() -> void:
	super()
