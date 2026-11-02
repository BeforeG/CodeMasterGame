extends PlayerState
class_name PlayerClimbShortState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.movement.set_position_y(player.climb_area.global_position.y)
	player.movement.stop_forces()
	player.movement.lock_position_x = true #锁定横向运动
	#player.collision.disabled = true
	
	animation_finished = false

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
	if player.get_current_animation_frame("Wall/ClimbShort") == 1:	
		player.movement.set_position_x(player.global_position.x + 1 * player.facing_direction)
	if player.get_current_animation_frame("Wall/ClimbShort") == 2:	
		player.movement.set_position_x(player.global_position.x + 3 * player.facing_direction)
	if player.get_current_animation_frame("Wall/ClimbShort") == 3:	
		player.movement.set_position_x(player.global_position.x + 2 * player.facing_direction)
	
	if animation_finished:
		state_machine.change_state(&"GroundState")

func _exit() -> void:
	super()
	#player.collision.disabled = false
	animation_finished = false
	player.movement.lock_position_x = false #解锁横向运动
	player._jump_buffer_timer = 0.0  #TODO 


func on_anim_event(event_name: String) -> void:
	#print("PlayerClimbState => on_anim_event:",event_name)
	match event_name:
		"end":
			animation_finished = true
	
