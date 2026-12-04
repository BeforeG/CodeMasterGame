extends ActionTask
class_name FaceTarget

enum FaceTargetMode {
	Direction = 0,
	Target = 1,
	Vector_2 = 2
}

@export var mode:FaceTarget.FaceTargetMode
@export var invert:bool = false
@export var repeat:bool = false

func set_data(_agent:Character,_state:BaseState = null) -> void:
	super(_agent, _state)

func on_execute() -> void:
	super()	
	_do()

func on_update() -> void:
	super()	
	_do()

func _do() -> void:
	match mode:
		FaceTargetMode.Target:
			if not agent.target:
				end_action(Status.Success)
				return
			var num:float = agent.target.global_position.x - agent.global_position.x 
			if absf(num) > 0.1:
				agent.direction = int(signf(num))
				agent.face_direction(agent.direction)
	if not repeat:
		end_action(Status.Success)
