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
	
	if player.can_jump() and player.wants_to_jump():
		state_machine.change_state(&"JumpState")
		player.coyote_timer = 0.0
		player.jump_buffer_timer = 0.0
		return
	if player.is_on_floor():
		state_machine.change_state(&"GroundState")
		return

func _exit() -> void:
	super()


	
