extends ActionTask
class_name StopForces

var stop_x:bool = true
var stop_y:bool = true
var repeat:bool = false

func set_data(_agent:Character, _data:ActionTaskData) -> void:
	super(_agent, _data)
	stop_x = action_data.stop_x
	stop_y = action_data.stop_y
	repeat = action_data.repeat

func on_execute() -> void:
	super()
	if stop_x:
		agent.movement.stop_forces_x()
	if stop_y:
		agent.movement.stop_forces_y()
	if not repeat:
		end_action(Enums.Status.Success)
