extends PlayerState
class_name PlayerClimbState

var animation_length:float = 0
var animation_name:StringName
var animation_timer:float = 0

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.movement.set_position(player.climb_area.global_position)
	player.movement.stop_forces()
	player.movement.affected_by_gravity = false
	player.movement.set_controlled_movement(Vector2.ZERO)#默认关闭速度
	
	animation_finished = false
	animation_timer = animation_length

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态

	animation_timer = max(0, animation_timer - delta)
	if animation_finished or animation_timer <= 0:
		state_machine.change_state(&"GroundState")

func _exit() -> void:
	super()
	animation_finished = false
	player.movement.affected_by_gravity = true
	player.jump_buffer_timer = 0.0  #跳跃缓冲计时器归0
	animation_timer = animation_length

func on_anim_event(event_name: String) -> void:
	#print("PlayerClimbState => on_anim_event:",event_name)
	match event_name:
		"end":
			animation_finished = true
	
