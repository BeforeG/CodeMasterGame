extends ActionTask
class_name AnticipateNormalBlock

func set_data(_agent:Character,_state:BaseState = null) -> void:
	super(_agent, _state)

func on_execute() -> void:
	super()	
	agent.is_block_window = true
	
func on_stop() -> void:
	super()
	if agent.can_process():
		agent.is_block_window = false
