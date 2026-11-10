extends ConditionTask
class_name ConditionList

## 条件验证通过切换的下一个状态
var next_state:StringName
## 条件检测模式
var check_mode:Enums.ConditionsCheckMode

var conditions:Array[ConditionTask] = []

var _all_true_required:bool:
	get:
		return check_mode == Enums.ConditionsCheckMode.AllTrueRequired

func is_user_enabled() -> bool:
	return true

func set_context(_agent_ref: Node, _bb: Variant) -> bool:
	agent = _agent_ref
	return true

func _on_enable() -> void:
	pass

func _on_disable() -> void:
	for condition in conditions:
		condition.disable()

func _on_check() -> bool:
	var num:int = 0
	for condition in conditions:
		if not condition.is_user_enabled():
			num += 1
			continue
		condition.enable(agent, blackboard)
		if condition.check(agent, blackboard):
			if not _all_true_required:
				return true
			num += 1	
		elif _all_true_required:
			return false
	return num == conditions.size()
	
func add_condition(condition:ConditionTask) -> void:
	if condition is ConditionList:
		var condition_list: = condition as ConditionList
		for condition2 in condition_list.conditions:
			add_condition(condition2)
		return
	conditions.append(condition)
	
