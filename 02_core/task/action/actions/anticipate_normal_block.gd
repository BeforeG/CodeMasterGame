extends ActionTask
class_name AnticipateNormalBlock

func set_data(_agent:Character) -> void:
	super(_agent)

func on_execute() -> void:
	super()	
	agent.is_block_window = true
	
func on_stop() -> void:
	super()
	if agent.is_node_active_in_tree():
		agent.is_block_window = false
