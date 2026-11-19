extends ConditionTask
class_name ConditionList

## 条件验证通过切换的下一个状态
@export var next_state:StringName
## 条件检测模式
@export var check_mode:ConditionTask.ConditionsCheckMode
## 条件数据列表
@export var conditions:Array[ConditionTask] = []

var _all_true_required:bool:
	get:
		return check_mode == ConditionTask.ConditionsCheckMode.AllTrueRequired
	
func check() -> bool:
	if not is_user_enabled():
		return false
	var num:int = 0
	for condition in conditions:
		if not condition.is_user_enabled():
			#num += 1
			#continue
			return false
		if condition.check():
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
	
