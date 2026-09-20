extends EnemyState
class_name EnemyDieState

func _ready() -> void:
	super()
	
func _enter() -> void:
	enemy.play_animation(&"Die")
	enemy.set_physics_process(false)

func _physics_update(delta: float) -> void:
	super(delta)

func _exit() -> void:
	super()
