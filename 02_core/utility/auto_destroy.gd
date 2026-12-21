extends Node
class_name AutoDestroy

@export var min_duration:float = 5.0
@export var max_duration:float = 5.0
@export var activate_timer_on_ready = true
@export var destroy_node:Node

func _ready() -> void:
	if activate_timer_on_ready:
		destroy()
		
func destroy() -> void:
	await get_tree().create_timer(randf_range(min_duration, max_duration)).timeout
	activate_immediately()	

func activate() -> void:
	destroy()

func activate_immediately() -> void:
	if not destroy_node:
		destroy_node = get_parent()
	if is_instance_valid(destroy_node):
		destroy_node.queue_free()
