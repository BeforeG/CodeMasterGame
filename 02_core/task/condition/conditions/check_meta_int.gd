extends ConditionTask
class_name CheckMetaInt

## 属性路径
@export var nameA:String
@export var nameB:String
@export var check_object:ConditionTask.CheckObject
@export var compare_method:ConditionTask.CompareMethod

var _valueA:int
var _valueB:int

func set_context(agent_ref: Node2D, state_ref: Variant) -> bool:
	if not super(agent_ref, state_ref): return false
	return true
	
func on_check() -> bool:
	if not super(): return false
	if check_object == ConditionTask.CheckObject.Agent:
		_valueA = int(agent.get_meta(nameA, -1))
		_valueB = int(agent.get_meta(nameB, -1))
	elif check_object == ConditionTask.CheckObject.State:
		_valueA = int(state.get_meta(nameA, -1))
		_valueB = int(state.get_meta(nameB, -1))
	match compare_method:
		ConditionTask.CompareMethod.EQUAL_TO:              # 等于
			return _valueA == _valueB
		ConditionTask.CompareMethod.NOT_EQUAL_TO:          # 不等于
			return _valueA != _valueB
		ConditionTask.CompareMethod.GREATER_THAN:          # 大于
			return _valueA > _valueB
		ConditionTask.CompareMethod.LESS_THAN:	           # 小于
			return _valueA < _valueB
		ConditionTask.CompareMethod.GREATER_THAN_OR_EQUAL: # 大于等于
			return _valueA >= _valueB
		ConditionTask.CompareMethod.LESS_THAN_OR_EQUAL:    # 小于等于
			return _valueA <= _valueB
	return false
