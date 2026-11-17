extends ActionTask
class_name CharacterDampGravity

@export var only_if_aerial:bool = false
@export var stop_y_forces:bool = true

func set_data(_agent:Character) -> void:
	super(_agent)
	
func on_execute() -> void:
	super()
	if not agent.is_on_floor() or not only_if_aerial:
		if stop_y_forces:
			agent.movement.stop_forces_y()
		agent.movement.gravity_damping = true
		
func on_stop() -> void:
	super()
	if not agent.is_on_floor() or not only_if_aerial: 
		agent.movement.gravity_damping = false
