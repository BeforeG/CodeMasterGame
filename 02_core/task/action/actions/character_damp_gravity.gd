extends ActionTask
class_name CharacterDampGravity

var only_if_aerial:bool
var stop_y_forces:bool = true

func set_data(_agent:Character, _data:ActionTaskData) -> void:
	super(_agent, _data)
	only_if_aerial = action_data.only_if_aerial
	stop_y_forces = action_data.stop_y_forces
	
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
