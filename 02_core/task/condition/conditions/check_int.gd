extends ConditionTask
class_name CheckInt

## 属性路径
@export var property_path:String
@export var check_object:ConditionTask.CheckObject
@export var compare_method:ConditionTask.CompareMethod
## 比较值
@export var value:int

func set_context(agent_ref: Node2D, state_ref: BaseState) -> bool:
	if not super(agent_ref, state_ref): return false
	return true

func on_check() -> bool:
	if not super(): return false
	var property_value:int
	if check_object == ConditionTask.CheckObject.Agent:
		property_value = agent.get(property_path)
	elif check_object == ConditionTask.CheckObject.State:
		property_value = state.get(property_path)
	match compare_method:
		ConditionTask.CompareMethod.EQUAL_TO:              # 等于
			return property_value == value
		ConditionTask.CompareMethod.NOT_EQUAL_TO:          # 不等于
			return property_value != value
		ConditionTask.CompareMethod.GREATER_THAN:          # 大于
			return property_value > value
		ConditionTask.CompareMethod.LESS_THAN:	           # 小于
			return property_value < value
		ConditionTask.CompareMethod.GREATER_THAN_OR_EQUAL: # 大于等于
			return property_value >= value
		ConditionTask.CompareMethod.LESS_THAN_OR_EQUAL:    # 小于等于
			return property_value <= value
	return false
