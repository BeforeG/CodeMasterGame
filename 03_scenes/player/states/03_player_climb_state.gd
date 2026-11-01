extends PlayerState
class_name PlayerClimbState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.global_position
	player.movement.set_position(player.global_position + Vector2(0, -32))
	player.movement.stop_forces()
	#player.collision.disabled = true
	
	animation_finished = false

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
	if player.get_current_animation_frame("Wall/ClimbShort") == 1:	
		player.movement.set_position(player.global_position + Vector2(1 * player.facing_direction, 0))
	if player.get_current_animation_frame("Wall/ClimbShort") == 2:	
		player.movement.set_position(player.global_position + Vector2(3 * player.facing_direction, 0))
	if player.get_current_animation_frame("Wall/ClimbShort") == 3:	
		player.movement.set_position(player.global_position + Vector2(2 * player.facing_direction, 0))
	
	if animation_finished:
		state_machine.change_state(&"GroundState")

func _exit() -> void:
	super()
	#player.collision.disabled = false
	animation_finished = false
	player._jump_buffer_timer = 0.0  #TODO 


func on_anim_event(event_name: String) -> void:
	print("PlayerClimbState => on_anim_event:",event_name)
	match event_name:
		"end":
			animation_finished = true
	
