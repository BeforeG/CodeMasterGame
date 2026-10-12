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
		var state = child as BaseState
		state.state_machine = self
		state.character = character
		state.id = child.name
		
		state.ready()	
		states[child.name] = state
			
	current_state = start_state
	if not current_state:
		#current_state = get_child(0)#如果没置初始状态就默认第一个状态
		# 获取第一个键对应的值
		current_state = states[states.keys()[0]]
	current_state.enter()
	process_mode = Node.PROCESS_MODE_INHERIT #继承模式
	
func register(id: String, state: BaseState, character: Character) -> void:
	state.state_machine = self
	state.character = character
	state.id = id
	
	state.ready()
	states[id] = state

func update(delta: float) -> void:
	if current_state and current_state.is_active:
		current_state.update(delta)
	
func physics_process(delta: float) -> void:
	if current_state and current_state.is_active:
		current_state.physics_update(delta)
	
func change_state(target_state_name:String) -> void:
	if not can_change_state: return #保护状态保证状态不会切换
	var target_state = states[target_state_name]
	if not target_state:
		return
	current_state.exit()
	pre_state_name = current_state.name
	current_state = target_state
	current_state.enter()
	
	
#extends Node TODO AI给改的，有时间看一下
#class_name StateMachine
#
#@export var start_state: BaseState
#
#var current_state: BaseState = null
#var pre_state_name: StringName = &""
#var states: Dictionary = {}
#
#func _ready() -> void:
	## 收集所有状态
	#for child in get_children():
		#if child is BaseState:
			#states[child.name] = child
#
#func initialize(character: Node) -> void:
	#for state in states.values():
		#state.state_machine = self
		#state.character = character
		#state.setup()
#
	#current_state = start_state if start_state else get_child(0)
	#if current_state == null:
		#push_error("StateMachine 没有可用状态")
		#return
	#current_state.enter()
#
#func update(delta: float) -> void:
	#if current_state and current_state.is_active:
		#current_state.update(delta)
#
#func physics_process(delta: float) -> void:
	#if current_state and current_state.is_active:
		#current_state.physics_update(delta)
#
#func change_state(target_state_name: StringName) -> void:
	#var target_state: BaseState = states.get(target_state_name)
	#if target_state == null:
		#push_warning("状态不存在: %s" % target_state_name)
		#return
	#if target_state == current_state:
		#return
	#current_state.exit()
	#pre_state_name = current_state.name
	#current_state = target_state
	#current_state.enter()
