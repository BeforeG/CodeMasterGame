extends Node
class_name StateMachine

@export var start_state:BaseState
## 当前状态
var current_state:BaseState = null
## 上一个状态
var pre_state_name: StringName = &""
## 状态机可以切换状态
var can_change_state:bool = true 
## 存储所有注册的状态
var states: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED  #禁用process

func initialize(character: Character) -> void:
	#兼容一下挂载节点的模式
	for child in get_children(): 
		var state:BaseState = child as BaseState
		state.state_machine = self
		state.character = character
		state.id = child.name
		
		state.ready()	
		states[child.name] = state
		
	current_state = start_state if start_state else states[states.keys()[0]]		
	if not current_state:
		push_error("StateMachine 没有可用状态")
		return
	current_state.enter()
	process_mode = Node.PROCESS_MODE_INHERIT #继承模式
	
func register(id: StringName, state: BaseState, character: Character) -> void:
	state.state_machine = self
	state.character = character
	state.id = id
	
	state.ready()
	states[id] = state

func update(delta: float) -> void:
	if current_state and current_state.is_active:
		current_state.update(delta)
	
func physics_update(delta: float) -> void:
	if current_state and current_state.is_active:
		current_state.physics_update(delta)
	
func change_state(target_state_name:StringName) -> void:
	if not can_change_state: return #保护状态保证状态不会切换
	if not states.has(target_state_name):
		push_warning("状态不存在: %s" % target_state_name)
		return
	var target_state:BaseState = states.get(target_state_name)
	if target_state == current_state:
		return
	current_state.exit()
	pre_state_name = current_state.id
	current_state = target_state
	current_state.enter()
