extends ActionTask
class_name AnticipatePerfectBlock

func set_data(_agent:Character,_state:BaseState = null) -> void:
	super(_agent, _state)

func on_execute() -> void:
	super()	
	agent.is_perfect_block_window = true
	
func on_stop() -> void:
	super()
	agent.is_perfect_block_window = false
