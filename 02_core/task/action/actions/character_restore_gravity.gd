extends ActionTask
class_name CharacterRestoreGravity

func set_data(_agent:Character,_state:BaseState = null) -> void:
	super(_agent, _state)

func on_execute() -> void:
	agent.movement.affected_by_gravity = true
	end_action(Status.Success)
