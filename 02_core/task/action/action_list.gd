extends ActionTask
class_name ActionList

#ActionList中任务是顺序还是并行
enum ActionsExecutionMode {Sequence, Parallel}

#执行模式：顺序或者并行
@export var execution_mode:ActionsExecutionMode = ActionsExecutionMode.Parallel
#任务列表
@export var actions:Array[ActionTask] = [] 
#初始任务列表
var initial_active_actions:Array[ActionTask] = []
#当前执行的任务序号
var current_action_index:int = 0
#任务完成状态列表
var finished_indeces:Array[bool] = []

func on_init() -> void:
	if initial_active_actions.size() == 0:
		initial_active_actions = actions.filter(func(a): return a.is_user_enabled)
	finished_indeces.resize(actions.size())
	
func execute() -> Status:
	if is_debug:print("================ActionList on_execute()================")
	current_action_index = 0
	finished_indeces.resize(actions.size())
	finished_indeces.fill(false)
	status = Status.Running
	return status

func on_update() -> void:
	if is_debug:print("================ActionList on_update()================")
	if actions.size() == 0:
		end_action(Status.Success)
		return
	match execution_mode:
		#并行任务
		ActionsExecutionMode.Parallel: 
			for i in actions.size():
				if finished_indeces[i]:continue
				if not actions[i].is_user_enabled:
					finished_indeces[i] = true
					continue
				match actions[i].execute():
					Status.Failure:
						end_action(Status.Failure)
						return
					Status.Success:
						finished_indeces[i] = true
			var flag:bool = true
			for i in finished_indeces.size():
				flag = flag and finished_indeces[i]	
			if flag:
				end_action(Status.Success)
		#顺序任务		
		ActionsExecutionMode.Sequence:		
			for i in range(current_action_index, actions.size()):
				if actions[i].is_user_enabled:
					match actions[i].execute():
						Status.Failure:
							end_action(Status.Failure)
							return
						Status.Running:
							current_action_index = i
							return
			end_action(Status.Success)
			
func on_stop() -> void:			
	if is_debug:print("================ActionList on_stop()================")
	for action in actions:
		if action.is_user_enabled:
			action.end_action(Status.Success)
