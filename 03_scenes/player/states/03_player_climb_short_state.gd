extends PlayerClimbState
class_name PlayerClimbShortState

func _ready() -> void:
	super()
	animation_name = &"Wall/ClimbShort"
	var animation:Animation = player.animation_player.get_animation(animation_name)
	animation_length = animation.length
	
func _enter() -> void:
	super()

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
	if player.get_current_animation_frame(animation_name) == 1:	
		player.movement.set_position_x(player.global_position.x + 1 * player.facing_direction)
	elif player.get_current_animation_frame(animation_name) == 2:	
		player.movement.set_position_x(player.global_position.x + 3 * player.facing_direction)
	elif player.get_current_animation_frame(animation_name) == 3:	
		player.movement.set_position_x(player.global_position.x + 2 * player.facing_direction)

func _exit() -> void:
	super()

	
