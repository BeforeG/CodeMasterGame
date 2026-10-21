extends EnemyState
class_name EnemyDieState

func _ready() -> void:
	super()
	
func _enter() -> void:
	state_machine.can_change_state = false
	enemy.play_animation(&"Die")
	enemy.set_physics_process(false)

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态

func _exit() -> void:
	super()
