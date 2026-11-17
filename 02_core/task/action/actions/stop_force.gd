extends ActionTask
class_name StopForces

@export var stop_x:bool = true
@export var stop_y:bool = true
@export var repeat:bool = false

func set_data(_agent:Character) -> void:
	super(_agent)

func on_execute() -> void:
	super()
	if stop_x:
		agent.movement.stop_forces_x()
	if stop_y:
		agent.movement.stop_forces_y()
	if not repeat:
		end_action(Status.Success)
