extends RefCounted
class_name ActionTask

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

func set_data(_data:ActionTaskData) -> void:
	action_data = _data

func execute(_agent:Character) -> Enums.Status:
	agent = _agent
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
	status = Enums.Status.Running;
	on_execute()
	if status == Enums.Status.Running:
		on_update()
	latch = false
	return status

func end_action(_status:Enums.Status) -> void:
	if status != Enums.Status.Running:
		if not status: 
			latch = false 
	else:
		latch = true if status else false
		is_paused = false
		status = Enums.Status.Resting if not _status else _status
		on_stop()

func pause() -> void:
	if status == Enums.Status.Running:
		is_paused = true
		on_pause()

func on_execute() -> void:
	print(action_data.action_class)	
func on_update() -> void:
	pass
func on_stop() -> void:
	pass
func on_pause() ->void:
	pass
func on_resume() ->void:
	pass
