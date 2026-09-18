extends Node
class_name StateMachine

@export var start_state:State


var current_state:State = null
var pre_state:State = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED  #禁用process
	pass

func initialize(character: Character) -> void:
	for child in get_children(): 
		var state = child as State
		state.state_machine = self
		state.character = character
		state.ready()
			
	current_state = start_state
	if not current_state:
		current_state = get_child(0)
	current_state.enter()
	process_mode = Node.PROCESS_MODE_INHERIT #继承模式

@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	current_state.update()
	pass
	
func _physics_process(delta: float) -> void:
	current_state.physics_update(delta)
	pass
	
func change_state(target_state:String) -> void:
	var next_state_node = get_node(target_state)
	if not next_state_node or next_state_node == current_state:
		return
	current_state.exit()
	pre_state = current_state
	current_state = next_state_node
	current_state.enter()
