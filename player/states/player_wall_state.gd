extends PlayerState
class_name PlayerWallState

func _ready() -> void:
	super()
	
func _enter() -> void:
	player._animation_player.play("Wall")

func _physics_update(delta: float) -> void:
	if player.jump_pressed:
		state_machine.change_state("WallJumpState");
		return
	if player.down_pressed:
		player.velocity.x = player.direction
		player.velocity.y = player.wall_slide_speed;
	else:
		player.velocity.y = move_toward(player.velocity.y, 0, player.wall_friction * delta)
	if not player.wall_detected:
		state_machine.change_state("FallState");
	if player.is_on_floor():
		player.velocity.x *= -player.facing_direction
		player.update_facing_direction();
		state_machine.change_state("IdleState");
	

#
		#if (Input.getAxisY() > 0){
			#this.player.setVelocity(new Vector2(Input.getAxisX(), this.player.wallSpeed));
		#}
		#else{
			#this.player.setVelocity(new Vector2(Input.getAxisX(), this.player.velocity.y * Math.pow(this.player.wallSlideSlowMultiplier, deltaTime)));
		#}




func _exit() -> void:
	pass
