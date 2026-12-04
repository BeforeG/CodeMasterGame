extends ActionTask
class_name AnticipateBlock

@export var continuous:bool = false
@export var hit_override_name:String

var hit_override:Hit = null

func set_data(_agent:Character,_state:BaseState = null) -> void:
	super(_agent, _state)
	if hit_override_name:
		hit_override = agent.get_node("Skills").get_node_or_null(hit_override_name).get_node("Hit") as Hit
	
func on_execute() -> void:
	super()
	if continuous:
		agent.anticipate_parry_continuous_begin()
		return
	agent.anticipate_parry_quick(hit_override)
	end_action(Status.Success)

func on_stop() -> void:
	super()
	if continuous and agent.is_node_active_in_tree():
		agent.anticipate_parry_continuous_end()
