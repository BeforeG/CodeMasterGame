extends Node
class_name ConcurrentState

@export var condition_list:ConditionList = ConditionList.new() 
@export var action_list:ActionList = ActionList.new()  
@export var repeat_state_actions:bool = false

var character:Character
var _was_running_last_frame:bool = false
var _is_running:bool = false

func enable(c: Character, bb:Variant = null) -> void:
	character = c
	for condition in condition_list.conditions:
		condition.enable(character, bb)
	for action in action_list.actions:
		action.set_data(character, null)
	action_list.execute()
	_was_running_last_frame = false
	_is_running = false

func disable() -> void:
	if condition_list:
		condition_list.disable()
	if action_list:
		action_list.end_action(ActionTask.Status.Success)
	_was_running_last_frame = false
	_is_running = false

func pause() -> void:
	if action_list:
		action_list.pause()

func update() -> void:
	if not condition_list or not action_list:
		return
	if condition_list.check():
		_was_running_last_frame = true
		_is_running = true
		
		for action in action_list.actions:			
			action.execute()
		
		#if status != ActionTask.Status.Running and not repeat_state_actions:
		#	_is_running = false
		#	_was_running_last_frame = false
	elif _was_running_last_frame:
		# 条件由真转假 → 结束动作（对应 NodeCanvas 的 _wasRunningLastFrame 分支）
		action_list.end_action(ActionTask.Status.Success)
		_is_running = false
		_was_running_last_frame = false
