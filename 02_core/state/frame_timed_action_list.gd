extends ActionList
class_name FrameTimedActionList

var frame_numbers:Array[Vector2i] = []

func execute_sub_action(id:int) -> void:
	actions[id].execute(agent)

func end_sub_action_if_running(id:int, _status:Enums.Status) -> void:
	actions[id].end_action(_status)
