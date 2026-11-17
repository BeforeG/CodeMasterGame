extends RefCounted
class_name HashSet

var _objects_inside: Dictionary = {}
	
func add(obj: Object) -> bool:
	if _objects_inside.has(obj):
		return false
	_objects_inside[obj] = true
	var cb := _on_tree_exiting.bind(obj)
	if not obj.tree_exiting.is_connected(cb):
		obj.tree_exiting.connect(cb)
	return true

func has(obj: Object) -> bool:
	return _objects_inside.has(obj)

func erase(obj: Object) -> void:
	_objects_inside.erase(obj)

func size() -> int:
	return _objects_inside.size()

func get_all() -> Array:
	return _objects_inside.keys()
	
func clear_all() -> void:
	_objects_inside.clear()

func _on_tree_exiting(obj: Object) -> void:
	_objects_inside.erase(obj)
	
