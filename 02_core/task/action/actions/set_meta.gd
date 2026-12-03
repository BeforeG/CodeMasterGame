extends ActionTask
class_name SetMeta

@export var meta_name:String
@export var property_path:String
var state:BaseState

func set_data(_agent:Character) -> void:
	super(_agent)
	
func on_execute() -> void:
	super()	
	state = agent.state_machine.current_state
	state.set_meta(meta_name, agent.get(property_path))
	end_action(Status.Success)
