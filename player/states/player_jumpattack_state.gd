extends PlayerState
class_name PlayerJumpAttackState

var touched_ground: = false

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	touched_ground = false
	player.play_animation(&"Jump_Attack_Start")
	player.set_character_velocity(Vector2(
		player.jump_attack_velocity.x * player.facing_direction, 
		player.jump_attack_velocity.y))

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	player.set_character_velocity(Vector2(
		move_toward(player.velocity.x, 0, player.air_friction * delta),
		min(player.velocity.y + player.gravity * delta, player.max_fall_speed)
	))
	if player.is_on_floor() && not touched_ground:
		touched_ground = true
		player.set_character_velocity(Vector2(0, player.velocity.y))
		player.play_animation(&"Jump_Attack_End")
	if animation_finished && player.is_on_floor():
		state_machine.change_state(&"IdleState")

func _exit() -> void:
	super()
