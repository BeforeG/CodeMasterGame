extends ConditionTask
class_name CheckHold

@export var axis_name: StringName = &""
@export var check_type:CompareMethod = CompareMethod.GREATER_THAN
@export var value:float
@export_range(0, 0.1) var threshold:float = 0

var axis:VirtualAxis

func set_context(agent_ref: Node2D, state_ref: BaseState) -> bool:
	if not super(agent_ref, state_ref): return false
	if axis_name:
		axis = InputProvider.get_axis(axis_name) 
	return true

func on_check() -> bool:
	if not super(): return false
	if GameplayInputHandler.active:
		return Global.compare_float(axis.time_since_pressed(), value, check_type, threshold);
	return false;
	
