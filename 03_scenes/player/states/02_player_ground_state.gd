extends PlayerState
class_name PlayerGroundState

var fixed_movement:bool = false #是否强制使用正方向

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	#player.movement.reset()

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
	if not player.is_on_floor() && player.velocity.y <= 0:
		state_machine.change_state(&"FallState")
		return
	if player.can_jump() and player.wants_to_jump():
		if player.near_wall:
			state_machine.change_state(&"ClimbState")
		else:	
			state_machine.change_state(&"JumpState")
		return

	if player.attack_pressed:
		if player.up_pressed:
			if SkillSystem.can_use(&"Uppercut"):
				state_machine.change_state(&"Attack/Uppercut")
				return
		else:
			if SkillSystem.can_use(&"DefaultCombo1"):
				state_machine.change_state(&"Attack/DefaultCombo1")
				return	
				
	if signf(player.direction) == player.facing_direction and player.touching_wall:
		return
	_calculate_horizontal_movement(1.0 if fixed_movement else player.direction, delta);

	player.movement.set_controlled_movement_x(h_speed)
		
	
	#if player.heavy_attack_pressed:
		#if player.up_pressed:
			#if SkillSystem.can_use(&"DragonRiseAttack"):
				#state_machine.change_state(&"Attack/DragonRiseAttack")
				#return
		#else:
			#if SkillSystem.can_use(&"Attack_3"):
				#state_machine.change_state(&"Attack/Attack_3")
				#return


func _exit() -> void:
	super()
	
