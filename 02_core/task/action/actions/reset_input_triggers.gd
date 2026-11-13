extends ActionTask
class_name ResetInputTriggers

var axis:VirtualAxis 

func set_data(_agent:Character, _data:ActionTaskData) -> void:
	super(_agent, _data)
	if not axis:	
		axis = InputProvider.get_axis(action_data.axis_name)
	
func on_execute() -> void:
	super()	
	if axis:
		axis.consume_pressed_trigger()
	end_action(Enums.Status.Success)
