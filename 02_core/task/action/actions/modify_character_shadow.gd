extends ActionTask
class_name ModifyCharacterShadow

var pos_offset:Vector2
var size_change:Vector2
var restore_on_stop:bool
	
func set_data(_agent:Character, _data:ActionTaskData) -> void:
	super(_agent, _data)
	pos_offset = action_data.pos_offset
	size_change = action_data.size_change
	restore_on_stop = action_data.restore_on_stop

func on_execute() -> void:
	super()
	agent.shadow.size += size_change
	agent.shadow.position -= pos_offset * agent.facing_direction
		
func on_stop() -> void:	
	super()	
	if restore_on_stop:
		agent.shadow.size = agent.original_shadow_size
		agent.shadow.position = agent.original_shadow_position
