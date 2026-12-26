extends ConditionTask
class_name CheckMetaEnum

## 属性路径
@export var name:String
@export var check_object:ConditionTask.CheckObject
@export var enum_value:int = 0

var value:int

func set_context(agent_ref: Node2D, state_ref: Variant) -> bool:
	if not super(agent_ref, state_ref): return false
	return true
	
func on_check() -> bool:
	if not super(): return false
	if check_object == ConditionTask.CheckObject.Agent:
		value = int(agent.get_meta(name, -1))
	elif check_object == ConditionTask.CheckObject.State:
		value = int(state.get_meta(name, -1))
	return value == enum_value
