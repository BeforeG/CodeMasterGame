extends RefCounted
class_name HashSet

var _objects_inside:Dictionary = {}
	
func add(obj:Variant) -> bool:
	if _objects_inside.has(obj):
		return false
	_objects_inside[obj] = true
	if obj is Node:
		var cb := _on_tree_exiting.bind(obj)
		if not obj.tree_exiting.is_connected(cb):
			obj.tree_exiting.connect(cb)
	return true

func has(obj:Variant) -> bool:
	return _objects_inside.has(obj)

func erase(obj:Variant) -> void:
	_objects_inside.erase(obj)

func size() -> int:
	return _objects_inside.size()

func get_all() -> Array:
	return _objects_inside.keys()
	
func clear_all() -> void:
	_objects_inside.clear()

func _on_tree_exiting(obj: Variant) -> void:
	_objects_inside.erase(obj)
	
