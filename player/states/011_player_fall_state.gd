extends PlayerAiredState
class_name PlayerFallState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	#player.play_animation(&"Fall")

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	if player.is_on_floor():
		state_machine.change_state(&"IdleState")
	if player.wall_detected:
		state_machine.change_state(&"WallState")
	if player.wants_to_jump() && player.can_jump():
		state_machine.change_state(&"JumpState")

func _exit() -> void:
	super()


	
