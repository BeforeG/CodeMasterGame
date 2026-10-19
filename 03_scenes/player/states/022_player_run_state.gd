extends PlayerGroundState
class_name PlayerRunState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	if(player.direction == 0 || player.wall_detected):
		state_machine.change_state(&"IdleState")
		return
	#print(player.direction,"==",signf(player.direction))
	player.set_character_velocity(Vector2(
		signf(player.direction) * player.speed, player.velocity.y))
			
func _exit() -> void:
	super()
			
			
