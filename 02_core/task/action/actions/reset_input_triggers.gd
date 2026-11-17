extends ActionTask
class_name ResetInputTriggers

@export var axis_name:StringName

var axis:VirtualAxis 

func set_data(_agent:Character) -> void:
	super(_agent)
	if not axis:	
		axis = InputProvider.get_axis(axis_name)
	
func on_execute() -> void:
	super()	
	if axis:
		axis.consume_pressed_trigger()
	end_action(Status.Success)
