extends ConditionTask
class_name CheckInt

## 属性路径
var property_path:String
var property_owner:Enums.PropertyOwner
var compare_method:Enums.CompareMethod
## 比较值
var value:int

func set_context(agent_ref: Node2D, state_ref: BaseState, data:ConditionData) -> bool:
	if not super(agent_ref, state_ref, data): return false
	property_path = data.property_path
	property_owner = data.property_owner
	compare_method = data.compare_method
	value = data.value
	return true

func on_check() -> bool:
	if not super(): return false
	var property_value:int
	if property_owner == Enums.PropertyOwner.Agent:
		property_value = agent.get(property_path)
	elif property_owner == Enums.PropertyOwner.State:
		property_value = state.get(property_path)
	match compare_method:
		Enums.CompareMethod.EQUAL_TO:              # 等于
			return property_value == value
		Enums.CompareMethod.NOT_EQUAL_TO:          # 不等于
			return property_value != value
		Enums.CompareMethod.GREATER_THAN:          # 大于
			return property_value > value
		Enums.CompareMethod.LESS_THAN:	           # 小于
			return property_value < value
		Enums.CompareMethod.GREATER_THAN_OR_EQUAL: # 大于等于
			return property_value >= value
		Enums.CompareMethod.LESS_THAN_OR_EQUAL:    # 小于等于
			return property_value <= value
	return false
