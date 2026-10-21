extends EnemyState
class_name EnemyStunnedState

var stunned_timer:float = 0

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	enemy.enable_counter_window(false)
	
	stunned_timer = enemy.stunned_duration
	enemy.play_animation(&"Stunned")
	enemy.set_character_velocity(Vector2(
		enemy.stunned_velocity.x * -enemy.facing_direction,
		-enemy.stunned_velocity.y
	),false)

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	stunned_timer -= delta
	if stunned_timer < 0 and enemy.is_on_floor() :
		state_machine.change_state(&"IdleState")

func _exit() -> void:
	super()
