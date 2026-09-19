extends Node
class_name StateMachine

@export var start_state:BaseState
## 当前状态
var current_state:BaseState = null
## 上一个状态
var pre_state_name: StringName = &""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED  #禁用process

func initialize(character: Character) -> void:
	for child in get_children(): 
		var state = child as BaseState
		state.state_machine = self
		state.character = character
		state.ready()
			
	current_state = start_state
	if not current_state:
		current_state = get_child(0)#如果没置初始状态就默认第一个状态
	current_state.enter()
	process_mode = Node.PROCESS_MODE_INHERIT #继承模式

func update(delta: float) -> void:
	if current_state and current_state.is_active:
		current_state.update(delta)
	
func physics_process(delta: float) -> void:
	if current_state and current_state.is_active:
		current_state.physics_update(delta)
	
func change_state(target_state_name:String) -> void:
	var target_state = get_node(target_state_name)
	if not target_state:
		return
	current_state.exit()
	pre_state_name = current_state.name
	current_state = target_state
	current_state.enter()
