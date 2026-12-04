extends Node

const State_Debug:bool = false
const Action_Debug:bool = false
const Condition_Debug:bool = false
const AreaOfEffect_Debug:bool = false

# 预加载技能场景 res://02_core/combat/skill.tscn
#const Skill = preload("uid://cd5y5ehgrsvio")

func compare_float(a:float, b:float, op:ConditionTask.CompareMethod, threshold:float) -> bool:
	match op:
		ConditionTask.CompareMethod.EQUAL_TO:
			return absf(a - b) <= threshold
		ConditionTask.CompareMethod.NOT_EQUAL_TO:
			return absf(a - b) > threshold
		ConditionTask.CompareMethod.GREATER_THAN:
			return a > b
		ConditionTask.CompareMethod.LESS_THAN:
			return a < b
		ConditionTask.CompareMethod.GREATER_THAN_OR_EQUAL:
			return a >= b
		ConditionTask.CompareMethod.LESS_THAN_OR_EQUAL:
			return a <= b
	return false

func compare_int(a:int, b:int, op:ConditionTask.CompareMethod) -> bool:
	match op:
		ConditionTask.CompareMethod.EQUAL_TO:
			return a == b
		ConditionTask.CompareMethod.NOT_EQUAL_TO:
			return a != b
		ConditionTask.CompareMethod.GREATER_THAN:
			return a > b
		ConditionTask.CompareMethod.LESS_THAN:
			return a < b
		ConditionTask.CompareMethod.GREATER_THAN_OR_EQUAL:
			return a >= b
		ConditionTask.CompareMethod.LESS_THAN_OR_EQUAL:
			return a <= b
	return false
