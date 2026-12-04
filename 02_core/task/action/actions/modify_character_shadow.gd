extends ActionTask
class_name ModifyCharacterShadow

@export var pos_offset:Vector2
@export var size_change:Vector2
@export var restore_on_stop:bool = true
	
func set_data(_agent:Character,_state:BaseState = null) -> void:
	super(_agent, _state)

func on_execute() -> void:
	super()
	agent.shadow.size += size_change
	agent.shadow.position -= pos_offset * agent.facing_direction
		
func on_stop() -> void:	
	super()	
	if restore_on_stop:
		agent.shadow.size = agent.original_shadow_size
		agent.shadow.position = agent.original_shadow_position
