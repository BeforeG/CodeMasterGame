extends PlayerState
class_name PlayerWallState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.allow_gravity = false #NOTE 重要 墙上状态要关闭重力
	player.play_animation(&"Wall")

##TODO 按左右键 有bug
func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	if player.jump_pressed:
		state_machine.change_state(&"WallJumpState");
		return
	if player.down_pressed:
		player.set_character_velocity(Vector2(
			player.direction,
			player.wall_slide_speed
		))
	else:
		player.set_character_velocity(Vector2(
			player.direction,
			move_toward(player.velocity.y, 0, player.wall_friction * delta)
		))
	if not player.wall_detected:
		state_machine.change_state(&"FallState");
	if player.is_on_floor():
		player.set_character_velocity(Vector2(-player.facing_direction, 0))
		state_machine.change_state(&"IdleState");
	
		#if (Input.getAxisY() > 0){
			#this.player.setVelocity(new Vector2(Input.getAxisX(), this.player.wallSpeed));
		#}
		#else{
			#this.player.setVelocity(new Vector2(Input.getAxisX(), this.player.velocity.y * Math.pow(this.player.wallSlideSlowMultiplier, deltaTime)));
		#}

func _exit() -> void:
	super()
	player.allow_gravity = true #NOTE 重要 退出状态打开重力
