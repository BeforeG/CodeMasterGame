extends PlayerClimbState
class_name PlayerClimbHighState

func _ready() -> void:
	super()
	animation_name = &"Wall/ClimbHigh"
	var animation:Animation = player.animation_player.get_animation(animation_name)
	animation_length = animation.length
	
func _enter() -> void:
	super()

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	#print(player.global_position.x, player.velocity)
	if player.get_current_animation_frame(animation_name) == 3:	
		player.movement.set_position_x(player.global_position.x + 1 * player.facing_direction)
	if player.get_current_animation_frame(animation_name) == 4:	
		player.movement.set_position_x(player.global_position.x + 3 * player.facing_direction)
	if player.get_current_animation_frame(animation_name) == 5:	
		player.movement.set_position_x(player.global_position.x + 2 * player.facing_direction)	

func _exit() -> void:
	super()

	
