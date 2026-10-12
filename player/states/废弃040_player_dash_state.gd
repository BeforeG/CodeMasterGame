extends PlayerState
class_name PlayerDashState

var duration_timer:float = 0
#var dash_playback: AnimationNodeStateMachinePlayback

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	#if not dash_playback:
		#dash_playback = player._animation_tree.get("parameters/Dash/playback")
	#if not dash_playback.is_playing():
		#dash_playback.start(&"DashStart")
		#print(dash_playback.get_current_node())

	player.allow_gravity = false #NOTE 重要 冲刺状态要关闭重力
	player.dash_cooldown_timer = player.dash_cooldown_time
	#冲刺状态y轴速度为0		
	player.set_character_velocity(Vector2(player.facing_direction * player.dash_speed, 0))
	duration_timer = player.dash_duration
	
	player.play_animation(&"Dash")
	
	
func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	cancel_dash_if_needed()
	duration_timer -= delta
	
	if duration_timer <= 0:
		if player.is_on_floor():
			state_machine.change_state(&"IdleState")
		else:
			state_machine.change_state(&"FallState")
	
	
	
func _exit() -> void:
	super()
	player.dash_cooldown_timer = player.dash_cooldown_time
	player.velocity.x = 0
	player.allow_gravity = true #NOTE 重要 退出状态打开重力
	player.set_can_move(false)
	player._animation_tree["parameters/Dash/conditions/end"] = true
	
	
	#if player.is_on_floor():
		#player.play_animation(&"Ground")
	#else:
		#player.play_animation(&"JumpAndFall")
	
func cancel_dash_if_needed() -> void:
	if player.wall_detected:
		if player.is_on_floor():
			state_machine.change_state(&"IdleState")
		else:
			state_machine.change_state(&"WallState")
	
