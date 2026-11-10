extends PlayerState
class_name PlayerWallClingState

var _in_recovery:bool = false
var _vert_multiplier:float 

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	_in_recovery = false
	animation_finished = false
	
	_vert_multiplier = clampf(Input.get_axis(&"Up",&"Down"), 0, 1.0)
	player.movement.time_mid_air = 0.0
	player.movement.reset_fall_begin_y()
	player.since_wall_cling_timer = 0.0
	player.movement.stop_forces()
	player.movement.gravity_damping = true
	#player.stick_to_nearby_wall() #执行贴墙函数  TODO 先关闭，打开有抖动

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状

	if not _in_recovery: return #前面2帧不接收输入防止误触
	_vert_multiplier = lerpf(_vert_multiplier, clampf(Input.get_axis(&"Up",&"Down"), 0, 1.0), delta * 20.0)
	player.movement.set_controlled_movement(Vector2(0.0, _vert_multiplier * player.wall_slide_speed))
	
	#if player.jump_pressed:
		#state_machine.change_state(&"WallClimbState")
	
	if animation_finished:
		state_machine.change_state(&"WallSlideState")
		#按跳跃键 + 摇杆向上（且头顶没撞墙）：进入 PlayerWallClimb (向上爬墙)。
#
	#按跳跃键 + 没推向上（或者不满足向上爬的条件）：进入 PlayerWallRunJump (向后空翻/蹬墙跳)。
#
	#什么都不按（或按向下）：动画结束或者判定帧到了，进入 PlayerWallSlide (向下滑落)。
#
	#松开方向/离开墙面/落地：进入 FALL (下落状态) 或 LAND (落地状态)。
	
func _exit() -> void:
	super()
	_in_recovery = false
	animation_finished = false
	

# ===== 动画事件回调（由 Call Method Track 触发）=====
func on_anim_event(event_name: String) -> void:
	#print("PlayerWallClingState => on_anim_event:",event_name)
	match event_name:
		"recovery":
			_in_recovery = true
		"end":
			animation_finished = true
