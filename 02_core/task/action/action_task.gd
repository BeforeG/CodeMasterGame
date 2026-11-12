extends RefCounted
class_name ActionTask

#########################
var is_debug:bool = Global.Action_Debug
#########################

var agent:Character
var status:Enums.Status = Enums.Status.Resting
var time_started:float = 0
var latch:bool = false     #作用是允许该动作重新响应当前帧调度
var is_running:bool:       #是否运行
	get: 
		return status and Enums.Status.Running
var is_paused:bool = false #是否被暂停
var is_user_enabled:bool = true

var action_data:ActionTaskData

func set_data(_agent:Character, _data:ActionTaskData) -> void:
	agent = _agent
	action_data = _data

func execute() -> Enums.Status:	
	if not is_user_enabled:
		return Enums.Status.Optional
	if is_paused:
		on_resume()
	is_paused = false
	if status == Enums.Status.Running:
		on_update()
		latch = false
		return status
	if latch:
		latch = false
		return Enums.Status.Failure
		
	#if (!Set(agent, blackboard))
	#{
		#latch = false;
		#return Status.Failure;
	#}
	#timeStarted = base.ownerSystem.elapsedTime;
	status = Enums.Status.Running
	on_execute()
	if status == Enums.Status.Running:
		on_update()
	latch = false
	return status

func end_action(_status:Enums.Status) -> void:
	if status != Enums.Status.Running:
		if not _status: 
			latch = false 
	else:
		latch = true if _status else false
		is_paused = false
		status = Enums.Status.Resting if not _status else _status
		on_stop()

func pause() -> void:
	if status == Enums.Status.Running:
		is_paused = true
		on_pause()

func on_execute() -> void:
	if is_debug :print(action_data.action_class, ":on_execute()")
	pass	
func on_update() -> void:
	if is_debug :print(action_data.action_class, ":on_update()")
	pass
func on_stop() -> void:
	if is_debug and action_data:print(action_data.action_class, ":on_stop()")
	pass
func on_pause() ->void:
	if is_debug :print(action_data.action_class, ":on_pause()")
	pass
func on_resume() ->void:
	if is_debug :print(action_data.action_class, ":on_resume()")
	pass
