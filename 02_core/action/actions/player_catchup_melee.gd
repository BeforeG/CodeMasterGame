extends ActionTask
class_name PlayerCatchupMelee

var start_distance:float = 0.0
var max_distance:float = 0.0
var ignore_y:bool = false

func set_data(_agent:Character, _data:ActionTaskData) -> void:
	super(_agent, _data)
	start_distance = action_data.start_distance
	max_distance = action_data.max_distance
	ignore_y = action_data.ignore_y
	
func on_execute() -> void:
	super()
	if ignore_y:
		agent.no_y_catchup = true
	agent.catch_shape_cast.enabled = true
	agent.catchup(start_distance, max_distance)
	agent.catch_shape_cast.enabled = false
	end_action(Enums.Status.Success)
		
func on_stop() -> void:	
	super()	
	if ignore_y:
		agent.no_y_catchup = false
		
