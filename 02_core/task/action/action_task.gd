extends Resource
class_name ActionTask

#########################
var is_debug:bool = Global.Action_Debug
#########################

## ActionTask中的任务状态	
enum Status {
	Failure = 0,   #失败
	Success = 1,   #成功
	Running = 2,   #运行中
	Resting = 3,   #未启动
	Error   = 4,
	Optional= 5    #可选
}

@export var frame_number:Vector2i = Vector2i(0,0)  

var agent:Character  = null
var state: BaseState = null
var status:Status = Status.Resting
var time_started:float = 0
var latch:bool = false     #作用是允许该动作重新响应当前帧调度
var is_running:bool:       #是否运行
	get: 
		return status and Status.Running
var is_paused:bool = false #是否被暂停
var is_user_enabled:bool = true

func set_data(_agent:Character,_state:BaseState = null) -> void:
	agent = _agent
	state = _state

func execute() -> Status:	
	if not is_user_enabled:
		return Status.Optional
	if is_paused:
		on_resume()
	is_paused = false
	if status == Status.Running:
		on_update()
		latch = false
		return status
	if latch:
		latch = false
		return Status.Failure
		
	#if (!Set(agent, blackboard))
	#{
		#latch = false;
		#return Status.Failure;
	#}
	#timeStarted = base.ownerSystem.elapsedTime;
	status = Status.Running
	on_execute()
	if status == Status.Running:
		on_update()
	latch = false
	return status

func end_action(_status:Status) -> void:
	if status != Status.Running:
		if not _status: 
			latch = false 
	else:
		latch = true if _status else false
		is_paused = false
		status = Status.Resting if not _status else _status
		on_stop()

func pause() -> void:
	if status == Status.Running:
		is_paused = true
		on_pause()

func on_execute() -> void:
	if is_debug :print(get_script().get_global_name(), ":on_execute()")
	pass	
func on_update() -> void:
	if is_debug :print(get_script().get_global_name(), ":on_update()")
	pass
func on_stop() -> void:
	if is_debug:print(get_script().get_global_name(), ":on_stop()")
	pass
func on_pause() ->void:
	if is_debug :print(get_script().get_global_name(), ":on_pause()")
	pass
func on_resume() ->void:
	if is_debug :print(get_script().get_global_name(), ":on_resume()")
	pass
