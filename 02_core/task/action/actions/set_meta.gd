extends ActionTask
class_name SetMeta

@export var meta_name:String
@export var property_path:String

func set_data(_agent:Character,_state:BaseState = null) -> void:
	super(_agent, _state)
	
func on_execute() -> void:
	super()	
	state.set_meta(meta_name, agent.get_indexed(property_path))
	end_action(Status.Success)
