extends PlayerGroundState
class_name PlayerRunState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	#player.play_animation(&"Run")

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	if(player.direction == 0 || player.wall_detected):
		state_machine.change_state(&"IdleState")
		return
	player.set_character_velocity(Vector2(
		player.direction * player.speed, player.velocity.y))
			
func _exit() -> void:
	super()
			
			
