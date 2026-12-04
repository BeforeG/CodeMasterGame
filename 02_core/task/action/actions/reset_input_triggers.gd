extends ActionTask
class_name ResetInputTriggers

@export var axis_name:StringName

var axis:VirtualAxis 

func set_data(_agent:Character,_state:BaseState = null) -> void:
	super(_agent, _state)
	if not axis:	
		axis = InputProvider.get_axis(axis_name)
	
func on_execute() -> void:
	super()	
	if axis:
		axis.consume_pressed_trigger()
	end_action(Status.Success)
