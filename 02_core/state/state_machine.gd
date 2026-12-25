extends Node
class_name StateMachine

@export var start_state:StringName
## 存储所有注册的状态
@export var states:Dictionary[StringName, BaseState] = {}
@export var conditionlist_list:Array[ConditionList] = []
@export var concurrent_states: Array[ConcurrentState] = []
## 当前状态
var current_state:BaseState = null
## 上一个状态
var pre_state_name:StringName = &""
## 状态机可以切换状态
var can_change_state:bool = true 
var _states:Dictionary[StringName, BaseState] = {}
var _conditionlist_list:Array[ConditionList] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED  #禁用process

func initialize(character:Character) -> void:
	for state_id in states.keys():
		_states[state_id] = states[state_id].duplicate_deep()
		_states[state_id].state_machine = self
		_states[state_id].character = character
		_states[state_id].id = state_id	
		_states[state_id].ready()
		
	# 初始化conditionlist_list
	if conditionlist_list and conditionlist_list.size() > 0:
		_conditionlist_list = conditionlist_list.duplicate_deep() #深拷贝
		for condition_list in _conditionlist_list:
			for condition in condition_list.conditions:
				condition.enable(character, self)	
		
	current_state = _states[start_state] if start_state else _states[states.keys()[0]]		
	if not current_state:
		push_error("StateMachine 没有可用状态")
		return
	current_state.enter()
	
	 #启用并发状态
	for concurrent in concurrent_states:
		concurrent.enable(character, self)
	
	process_mode = Node.PROCESS_MODE_INHERIT #继承模式
	
func register(id:StringName, state:BaseState, character:Character) -> void:
	state.state_machine = self
	state.character = character
	state.id = id
	
	state.ready()
	states[id] = state

#func update(delta:float) -> void:
#	if current_state and current_state.is_active:
#		current_state.update(delta)
	
func physics_update(delta:float) -> void:
	#并发状态先做更新
	for concurrent in concurrent_states:
		concurrent.update()
		
	if check_condition():
		return
	if current_state and current_state.is_active:
		current_state.physics_update(delta)
	
func change_state(target_state_name:StringName) -> void:
	if not can_change_state: return #保护状态保证状态不会切换
	if not _states.has(target_state_name):
		push_warning("状态不存在: %s" % target_state_name)
		return
	var target_state:BaseState = _states.get(target_state_name)
	if target_state == current_state:
		return
	current_state.exit()
	pre_state_name = current_state.id
	current_state = target_state
	current_state.enter()
	
func check_condition() -> bool:
	for conditionlist in _conditionlist_list:	
		if conditionlist.check():
			change_state(conditionlist.next_state)
			return true
	return false
	
func stop() -> void:
	for concurrent in concurrent_states:
		concurrent.disable()
	if current_state:
		current_state.exit()
		current_state = null
	process_mode = Node.PROCESS_MODE_DISABLED

func pause() -> void:
	for concurrent in concurrent_states:
		concurrent.pause()
	set_physics_process(false)

func resume() -> void:
	set_physics_process(true)
