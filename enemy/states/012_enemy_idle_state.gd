extends EnemyGroundState
class_name EnemyIdleState

var state_timer:float = 0

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	state_timer = enemy.idle_time
	enemy.set_character_velocity(Vector2(0, 0))
	enemy.play_animation(&"Idle")

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	state_timer -=  delta
	if state_timer < 0:
		enemy.set_character_velocity(Vector2(-enemy.facing_direction * enemy.speed, 0))
		state_machine.change_state(&"WalkState")
	
func _exit() -> void:
	super()
