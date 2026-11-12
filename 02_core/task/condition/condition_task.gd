extends RefCounted
class_name ConditionTask

#########################
var is_debug:bool = Global.Condition_Debug
#########################

## 条件检测类型
enum ConditionsCheckMode {
	AllTrueRequired,
	AnyTrueSuffice
}

## 比较方式 
enum CompareMethod {
	## 等于
	EQUAL_TO, 
	## 不等于                
	NOT_EQUAL_TO,
	## 大于           
	GREATER_THAN,
	## 小于             
	LESS_THAN, 
	## 大于等于              
	GREATER_THAN_OR_EQUAL,
	## 小于等于    
	LESS_THAN_OR_EQUAL,
}

## 属性归属
enum CheckObject {
	Agent,
	State
}


## 条件翻转
var invert:bool = false
## 开启
var disabled:bool = false
## 异步结果：null 表示"无待消费结果"，true/false 表示有结果
var _pending_result: Variant = null
## 是否已经 Enable（生命周期守卫）
var _is_runtime_enabled: bool = false
## 代际计数：每次 Enable / Disable 递增，让所有挂起的 await 失效
var _generation: int = 0
## 弱类型上下文，泛型版本由子类自行强类型化
var agent: Node2D = null
var state: BaseState = null
var condition_data:ConditionData = null

# ------------------------------------------------------------
# 生命周期函数
# ------------------------------------------------------------
func enable(agent_ref: Node2D, state_ref: BaseState, data:ConditionData) -> void:
	if _is_runtime_enabled:
		return
	if not set_context(agent_ref, state_ref, data):
		return

	agent = agent_ref
	state = state_ref
	_generation += 1
	_is_runtime_enabled = true
	on_enable()

func disable() -> void:
	if not _is_runtime_enabled:
		return

	_is_runtime_enabled = false
	_generation += 1          # 让挂起的 await 全部失效
	_pending_result = null    # 丢弃未消费的异步结果
	on_disable()

func _exit_tree() -> void:
	disable()

# ------------------------------------------------------------
# 同步 Check
# ------------------------------------------------------------
func check() -> bool:
	
	if not is_user_enabled():
		return false
	if not _is_runtime_enabled:
		return false
	
	# 优先消费异步结果
	if _pending_result != null:
		var result: bool = _pending_result
		_pending_result = null
		return not result if invert else result

	# 同步判断
	var sync_result: bool = on_check()
	return not sync_result if invert else sync_result


func check_once(agent_ref: Node, state_ref: BaseState, data:ConditionData) -> bool:
	enable(agent_ref, state_ref, data)
	var result := check()
	disable()
	return result

# ------------------------------------------------------------
# 异步执行入口
# coro_callable 必须是一个返回 bool 的协程函数（内部至少有一个 await）。
# 完成后结果会自动 yield_return，下一次 Check 消费。
# ------------------------------------------------------------
func run_async(coro_callable: Callable) -> void:
	if not _is_runtime_enabled:
		return
	var gen := _generation
	_run_async_internal(coro_callable, gen)   # 不 await，fire-and-forget


func _run_async_internal(coro_callable: Callable, gen: int) -> void:
	# 若 callable 是协程，这里会挂起等待其结束；若是同步函数则立即返回。
	var result = await coro_callable.call()

	# 恢复后的双重校验：节点有效、gen 未变、仍处于 enabled
	if not is_instance_valid(self):
		return
	if gen != _generation or not _is_runtime_enabled:
		return

	if result is bool:
		yield_return(result)
	else:
		push_warning("ConditionTask.run_async: coroutine did not return bool")

func yield_return(value: bool) -> void:
	if not _is_runtime_enabled:
		return
	_pending_result = value

# ------------------------------------------------------------
# 子类可重写的虚方法
# ------------------------------------------------------------
func is_user_enabled() -> bool:
	return not disabled
	
func set_context(agent_ref: Node2D, state_ref: BaseState, data:ConditionData) -> bool:
	agent = agent_ref
	state = state_ref
	condition_data = data
	return true

func on_enable() -> void:
	pass

func on_disable() -> void:
	pass

func on_check() -> bool:
	if is_debug and condition_data:print(condition_data.condition_class, ":on_check()")
	return true
