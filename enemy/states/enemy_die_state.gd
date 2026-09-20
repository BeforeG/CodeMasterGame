extends EnemyState
class_name EnemyDieState

func _ready() -> void:
	super()
	
func _enter() -> void:
	character.play_animation(&"Die")
	character.set_physics_process(false)

func _physics_update(delta: float) -> void:
	super(delta)

func _exit() -> void:
	pass
