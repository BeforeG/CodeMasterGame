extends ActionTask
class_name AnticipateBlock

var continuous:bool = false
var hit_override:Hit = null

func set_data(_agent:Character, _data:ActionTaskData) -> void:
	super(_agent, _data)
	continuous = _data.continuous
	if _data.hit_override_data:
		hit_override = Hit.new()
		hit_override.set_data(_data.hit_override_data)
	
func on_execute() -> void:
	super()
	if continuous:
		agent.anticipate_parry_continious_begin()
		return
	agent.anticipate_parry_quick(hit_override)
	end_action(Enums.Status.Success)

func on_stop() -> void:
	super()
	if continuous and agent.isActiveAndEnabled:
		agent.anticipate_parry_continious_end()
