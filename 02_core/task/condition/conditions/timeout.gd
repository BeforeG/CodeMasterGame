extends ConditionTask
class_name Timeout

## 属性路径
@export var timeout:float = 1.0
var _enter_time:float

func set_context(agent_ref: Node2D, state_ref: BaseState) -> bool:
	if not super(agent_ref, state_ref): return false
	_enter_time = Time.get_ticks_msec()
	return true

func on_check() -> bool:
	if not super(): return false	
	return Time.get_ticks_msec() - _enter_time >= timeout * 1000
