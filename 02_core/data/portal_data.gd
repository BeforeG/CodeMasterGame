class_name PortalData
extends Resource

@export_storage var _unique_id:String = ""
@export_storage var _name:String = ""
@export_storage var _portal_position:Vector2 = Vector2.ZERO

# ---- 只读属性 ----
var unique_id: String:
	get:
		return _unique_id

# ---- 可读写属性 ----
var name:String:
	get:
		return _name
	set(value):
		_name = value

var portal_position:Vector2:
	get:
		return _portal_position
	set(value):
		_portal_position = value

func _init() -> void:
	if unique_id.is_empty():
		unique_id = Global.generate_guid()
