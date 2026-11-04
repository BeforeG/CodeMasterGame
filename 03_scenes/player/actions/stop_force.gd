extends ActionTask
class_name StopForces

var stop_x:bool = true
var stop_y:bool = true
var repeat:bool = false

func on_execute() -> void:
	if stop_x:
		agent.movement.stop_forces_x()
	if stop_y:
		agent.movement.stop_forces_y()
	if not repeat:
		end_action(Enums.Status.Success)
