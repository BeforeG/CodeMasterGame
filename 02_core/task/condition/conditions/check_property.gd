extends ConditionTask
class_name CheckProperty

## 比较方法
@export var compare_method:ConditionTask.CompareMethod
## 目标节点相对路径；留空表示使用 actor 本身
@export var target_path:NodePath
## 要调用的方法名或要读取的属性名
@export var method_name: StringName = &""
## 比较值
@export var check_value:Variant
## 浮点比较容差
@export var float_tolerance: float = 0.05

var target_node:Node = null

func set_context(agent_ref: Node2D, state_ref: BaseState) -> bool:
	if not super(agent_ref, state_ref): return false

	target_node = agent if target_path.is_empty() else agent.get_node_or_null(target_path)
		
	return true

func on_check() -> bool:
	if not super(): return false
	if target_node == null:
		push_warning("CheckProperty: 找不到目标节点 %s" % target_path)
		return false
	if method_name.is_empty():
		push_warning("CheckProperty: method_name 未设置")
		return false
	var actual: Variant
	if target_node.has_method(method_name):
		actual = target_node.call(method_name)
	elif String(method_name) in target_node:
		actual = target_node.get(method_name)
	else:
		push_warning("CheckProperty: 节点 %s 上找不到 '%s'" % [target_node.name, method_name])
		return false
	return _compare(actual)

func _compare(actual: Variant) -> bool:
	# 浮点：带容差比较（对应 OperationTools.Compare(..., 0.05f)）
	if typeof(actual) == TYPE_FLOAT or typeof(check_value) == TYPE_FLOAT:
		return _compare_float(float(actual), float(check_value), compare_method)
	# 整数：精确比较
	if typeof(actual) == TYPE_INT or typeof(check_value) == TYPE_INT:
		return _compare_int(int(actual), int(check_value), compare_method)
	# 其他类型：仅支持相等/不等（对应 ObjectUtils.AnyEquals）
	match compare_method:
		ConditionTask.CompareMethod.EQUAL_TO:
			return actual == check_value
		ConditionTask.CompareMethod.NOT_EQUAL_TO:
			return actual != check_value
		_:
			push_warning("CheckProperty: 类型 %s 不支持比较方式 %s" % [typeof(actual), compare_method])
			return false

func _compare_float(a: float, b: float, op: CompareMethod) -> bool:
	match op:
		ConditionTask.CompareMethod.EQUAL_TO:
			return absf(a - b) <= float_tolerance
		ConditionTask.CompareMethod.NOT_EQUAL_TO:
			return absf(a - b) > float_tolerance
		ConditionTask.CompareMethod.GREATER_THAN:
			return a > b
		ConditionTask.CompareMethod.LESS_THAN:
			return a < b
		ConditionTask.CompareMethod.GREATER_THAN_OR_EQUAL:
			return a >= b
		ConditionTask.CompareMethod.LESS_THAN_OR_EQUAL:
			return a <= b
	return false

func _compare_int(a: int, b: int, op: CompareMethod) -> bool:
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
