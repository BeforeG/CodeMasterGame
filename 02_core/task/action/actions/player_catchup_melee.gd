extends ActionTask
class_name PlayerCatchupMelee


@export var start_distance:float = 20
@export var max_distance:float = 65
@export var ignore_y:bool = true

func set_data(_agent:Character,_state:BaseState = null) -> void:
	super(_agent, _state)
	
func on_execute() -> void:
	super()
	if ignore_y:
		agent.no_y_catchup = true
	agent.catch_shape_cast.enabled = true
	agent.catchup(start_distance, max_distance)
	agent.catch_shape_cast.enabled = false
	end_action(Status.Success)
		
func on_stop() -> void:	
	super()	
	if ignore_y:
		agent.no_y_catchup = false
		
