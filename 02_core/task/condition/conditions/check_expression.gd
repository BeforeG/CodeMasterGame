extends ConditionTask
class_name CheckExpression

var expression_string: String = ""
var check_object:ConditionTask.CheckObject
## 缓存 Expression 实例，避免每次检查都重新创建
var _expression: Expression 

func set_context(agent_ref: Node2D, state_ref: BaseState, data:ConditionData) -> bool:
	if not super(agent_ref, state_ref, data): return false
	expression_string = data.expression_string
	_expression = Expression.new()
	var error: int =_expression.parse(expression_string)
	if error != OK:
		_expression = null
	return true

func on_check() -> bool:
	if not super(): return false
	if _expression == null: return false
	var result: Variant 
	if check_object == ConditionTask.CheckObject.Agent:
		result = _expression.execute([], agent)
	elif check_object == ConditionTask.CheckObject.State:
		result = _expression.execute([], state)
		
	# 检查执行是否出错
	if _expression.has_execute_failed():
		push_error("ExpressionCondition: 表达式执行失败 - %s" % _expression.get_error_text())
		return false
	# 确保返回结果是布尔值
	if not result is bool:
		push_error("ExpressionCondition: 表达式结果不是布尔值，而是 %s" % type_string(typeof(result)))
		return false

	return result

	
