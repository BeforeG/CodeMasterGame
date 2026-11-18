extends ActionTask
class_name AnticipatePerfectBlock

func set_data(_agent:Character) -> void:
	super(_agent)

func on_execute() -> void:
	super()	
	agent.is_perfect_block_window = true
	
func on_stop() -> void:
	super()
	agent.is_perfect_block_window = false
