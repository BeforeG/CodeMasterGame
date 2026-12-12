extends PlayerAiredState
class_name PlayerJumpState

var _jump_damping:float = 1.0 #起跳时的阻尼系数
var _jump_min_ticks:int = 10      #关闭重力的需要的最小帧数
var _jump_multiplier:float = 1.0    #起跳速度系数

var _is_double_jump:bool = false #是否双跳

#状态标志位
var _jump_state_pushing_down:bool = false 

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	
	InputProvider.jump.consume_pressed_trigger() #消耗跳跃缓冲
	
	_is_double_jump = false
	_jump_damping = 1.0
	_jump_min_ticks = 10 if _is_double_jump else 8 
	_jump_multiplier = 1.0  
	_jump_state_pushing_down = false

	player.movement.stop_forces_y()
	player.movement.disable_gravity_for_ticks(_jump_min_ticks)
	player.movement.add_force_y(player.jump_force * _jump_multiplier * (0.9 if _is_double_jump else 1.0))
	#player.play_animation(&"Jump")
func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
	#print("动画帧数:",player.get_current_animation_frame(&"Jump/Jump"),\
	#" 动画节点:", player._animation_state_machine.get_current_node(),\
	#" 动画路径:", player._animation_state_machine.get_travel_path(),\
	#)

	#print(player.controlled_movement.y , "," ,
		  #player.external_force.y, "," ,
		  #player.gravity_force.y, "," ,
			#player.velocity.y) 
			
	#if player.is_on_floor():
		#state_machine.change_state(&"IdleState")
	if player.velocity.y >= 0:
		#print("起跳最高高度：" , player.movement.fall_begin_position_y)
		state_machine.change_state(&"FallState")
		return
	
	var num2:float = 155.0 if _is_double_jump else 175.0
	var num3:float = maxf(0.0, num2 / _jump_damping - 10.0)
	#print(player.velocity, "=",-num3)
	player.movement.set_controlled_movement_y(-num3)
	_jump_damping += delta * (20.0 if _is_double_jump else 19.0)
	if (not _jump_state_pushing_down and player.movement.disable_gravity_ticks <=0 and not InputProvider.jump.is_pressed()):
		#print("---------------------------------------")
		var num4:float = 0.22 if _is_double_jump else 0.16
		if num3 > 20: player.movement.stop_forces_y()
		player.movement.add_force_y(player.jump_force * num4)
		player.movement.restore_disabled_gravity() 
		_jump_state_pushing_down = true
		
		
					
func _exit() -> void:
	super()
	player.movement.set_controlled_movement_y(0.0)
	player.movement.restore_disabled_gravity()
