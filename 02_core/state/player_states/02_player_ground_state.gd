extends PlayerState
class_name PlayerGroundState

var fixed_movement:bool = false #是否强制使用正方向

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.play_animation(&"Ground")

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态

	if not player.is_on_floor() && player.velocity.y <= 0:
		state_machine.change_state(&"FallState")
		return

	if player.can_jump() and player.wants_to_jump():
		state_machine.change_state(&"JumpState")
		player.jump_buffer_timer = 0.0
		return

	if player.has_weapon \
	and InputProvider.consume_released_if_pressed(
			Axis.PRIMARY_ATTACK,
			VirtualAxis.VerticalModifier.NONE,
			VirtualAxis.Mode.PRESS,
			true):
		state_machine.change_state(&"DefaultCombo1")
		return	
				
	if signf(player.direction) == player.facing_direction and player.touching_wall and player.is_facing_wall():
		return
	_calculate_horizontal_movement(1.0 if fixed_movement else player.direction, delta)
	player.face_direction(player.direction)
	player.movement.set_controlled_movement_x(h_speed)
		
func _exit() -> void:
	super()
	
