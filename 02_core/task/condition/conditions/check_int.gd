extends ConditionTask
class_name CheckInt

## 属性路径
var property_path:String
var check_object:ConditionTask.CheckObject
var compare_method:ConditionTask.CompareMethod
## 比较值
var value:int

func set_context(agent_ref: Node2D, state_ref: BaseState, data:ConditionData) -> bool:
	if not super(agent_ref, state_ref, data): return false
	property_path = data.property_path
	check_object = data.check_object
	compare_method = data.compare_method
	value = data.value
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
