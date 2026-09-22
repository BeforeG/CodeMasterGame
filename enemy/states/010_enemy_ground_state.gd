extends EnemyState
class_name EnemyGroundState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()

func _physics_update(delta: float) -> void:
	super(delta)
	if enemy.target_detection():
		state_machine.change_state(&"BattleState")

func _exit() -> void:
	super()

			
