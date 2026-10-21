extends EnemyState
class_name EnemyHurtState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	enemy.play_animation(&"Hurt")

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	if animation_finished:
		state_machine.change_state(&"IdleState")

func _exit() -> void:
	super()
