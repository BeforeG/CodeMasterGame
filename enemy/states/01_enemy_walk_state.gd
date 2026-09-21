extends EnemyState
class_name EnemyWalkState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	enemy.play_animation(&"Walk")

func _physics_update(delta: float) -> void:
	super(delta)
	if enemy.wall_detected || (not enemy.ground_detected && enemy.is_on_floor()):
		state_machine.change_state(&"IdleState")
		return
	enemy.set_character_velocity(Vector2(
		enemy.facing_direction * enemy.speed * enemy.speed_scale,
		min(enemy.velocity.y + enemy.gravity * delta, enemy.max_fall_speed)
	))	

func _exit() -> void:
	super()

			
