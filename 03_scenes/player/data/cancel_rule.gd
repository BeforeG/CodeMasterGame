extends Resource
class_name CancelRule

@export var target_state: String = ""
@export var input_action: String = ""
@export var require_grounded: bool = false
@export var require_buff: String = ""

func can_cancel(player, _combat_state) -> bool:
	if input_action != "" and not Input.is_action_just_pressed(input_action):
		return false
	if require_grounded and not player.is_on_floor():
		return false
	if require_buff != "" and not player.has_buff(require_buff):
		return false
	return true
