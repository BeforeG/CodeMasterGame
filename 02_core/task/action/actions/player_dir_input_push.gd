extends ActionTask
class_name PlayerDirInputPush

func set_data(_agent:Character) -> void:
	super(_agent)
	
func on_execute() -> void:
	super()
	var translation:Vector2 = Vector2(agent.direction * 5.0 , 0)
	agent.movement.set_position(agent.global_position + translation)
	end_action(ActionTask.Status.Success)
		
