extends Node
class_name StateMachine

@export var start_state:StringName
## 存储所有注册的状态
@export var states:Dictionary[StringName, BaseState] = {}
## 当前状态
var current_state:BaseState = null
## 上一个状态
var pre_state_name:StringName = &""
## 状态机可以切换状态
var can_change_state:bool = true 
var _states:Dictionary[StringName, BaseState] = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED  #禁用process

func initialize(character:Character) -> void:
	for state_id in states.keys():
		_states[state_id] = states[state_id].duplicate_deep()
		_states[state_id].state_machine = self
		_states[state_id].character = character
		_states[state_id].id = state_id	
		_states[state_id].ready()
		
	current_state = states[start_state] if start_state else states[states.keys()[0]]		
	if not current_state:
		push_error("StateMachine 没有可用状态")
		return
	current_state.enter()
	process_mode = Node.PROCESS_MODE_INHERIT #继承模式
	
#func register(id:StringName, state:BaseState, character:Character) -> void:
#	state.state_machine = self
#	state.character = character
#	state.id = id
#	
#	state.ready()
#	states[id] = state

#func update(delta:float) -> void:
#	if current_state and current_state.is_active:
#		current_state.update(delta)
	
func physics_update(delta:float) -> void:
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
