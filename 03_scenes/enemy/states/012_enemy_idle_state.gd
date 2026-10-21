extends EnemyGroundState
class_name EnemyIdleState

var state_timer:float = 0

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	state_timer = enemy.idle_time
	
	enemy.play_animation(&"Idle")

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	enemy.movement.set_controlled_movement(Vector2.ZERO)
	state_timer -=  delta
	if enemy.target_detected():
		state_machine.change_state(&"BattleState")
		return
	if state_timer < 0:
		state_timer = enemy.idle_time
		enemy.movement.set_controlled_movement_x(-enemy.facing_direction * enemy.movement.speed)
		#state_machine.change_state(&"WalkState")
	
func _exit() -> void:
	super()
