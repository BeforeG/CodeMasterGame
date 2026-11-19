extends ActionTask
class_name AnticipateNormalBlock

func set_data(_agent:Character) -> void:
	super(_agent)

func on_execute() -> void:
	super()	
	agent.is_block_window = true
	
func on_stop() -> void:
	super()
	if agent.can_process():
		agent.is_block_window = false
