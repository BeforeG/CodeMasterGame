extends ConditionTask
class_name CheckSignal

## 信号名
@export var signal_name:StringName

var _satisfied:bool = false
var _conn: Callable = Callable()
var _signal_has_arg: bool = false
var obj:Object = null

func set_context(agent_ref: Node2D, state_ref: BaseState) -> bool:
	if not super(agent_ref, state_ref): return false

	if not is_instance_valid(agent) or not agent.has_signal(signal_name):
		return false
		
	# 探测信号参数个数
	for s in agent.get_signal_list():
		if s.name == signal_name:
			_signal_has_arg = s.args.size() > 0
			break
		
	_conn = Callable(self, "_on_raised")
	var sig:Signal = agent.get(signal_name)
	if not sig.is_connected(_conn):
		sig.connect(_conn)
	return true

func on_check() -> bool:
	if _satisfied:
		_satisfied = false
		return true
	return false
	
#兼容带参信号
func _on_raised(_obj:Object = null) -> void: 
	obj = _obj
	if _signal_has_arg:
		_satisfied = (_obj != null)
	else:
		_satisfied = true	

#销毁时断开，不依赖基类钩子
#func _notification(what: int) -> void:        
#	if what == NOTIFICATION_PREDELETE:
#		_disconnect_signal()
		
func _disconnect_signal() -> void:
	if _conn.is_valid() and is_instance_valid(agent) and agent.has_signal(signal_name):
		var sig: Signal = agent.get(signal_name)
		if sig.is_connected(_conn):
			sig.disconnect(_conn)
	_conn = Callable()
