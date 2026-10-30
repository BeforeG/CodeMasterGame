extends PlayerAiredState
class_name PlayerWallJumpState

var is_jumping:bool = false

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	is_jumping = false
	player.allow_gravity = false #### NOTE 取消重力
	player.velocity.y = 0 #在取消重力时同时取消垂直速度，避免飞天
	player.wall_jump_cooldown_timer = player.wall_jump_cooldown #锁定方向和跳跃输入

func _physics_update(delta: float) -> void:
	if is_jumping: # 如果没有起跳进入到空中状态就不调用AiredState 的super()
		super(delta)
		if not is_active: return #检查super()后是否切换了状态
		
		if player.velocity.y >= 0:
			player.allow_gravity = true #恢复重力
			state_machine.change_state(&"FallState")
			return
		
		if player.is_on_wall() && player.velocity.x != 0:
			player.allow_gravity = true #恢复重力
			state_machine.change_state(&"WallSlideState")
			return
	
	if not is_jumping and player.can_wall_jump:
		player.allow_gravity = true 
		is_jumping = true
		player.set_character_velocity(Vector2(
			-player.wall_jump_velocity.x * player.facing_direction,
			-player.wall_jump_velocity.y
		))

	if player.is_on_floor():
		state_machine.change_state(&"IdleState")
		return

func _exit() -> void:
	super()
	player.allow_gravity = true
	is_jumping = false
