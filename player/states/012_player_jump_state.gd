extends PlayerAiredState
class_name PlayerJumpState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.set_character_velocity(Vector2(
		player.direction * player.speed if player.direction != 0 else 0.0,
		-player.jump_velocity))

	#player.play_animation(&"Air")

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	if player.velocity.y > 0:
		state_machine.change_state(&"FallState")	

func _exit() -> void:
	super()
