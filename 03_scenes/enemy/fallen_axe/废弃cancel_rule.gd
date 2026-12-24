extends Resource
class_name CancelRule

@export var target_state: String = ""
@export var input_action: String = ""
@export var require_grounded: bool = false
@export var require_buff: String = ""

func can_cancel(_player, _combat_state) -> bool:
	return true
