@tool
class_name SceneData
extends Resource

@export_storage var guid:String = ""
@export_storage var name:String = ""
@export var region_id:String = ""
@export_storage var portals:Array[PortalData] = []
@export_storage var bound_tl:Vector2 = Vector2(-1, -1)
@export_storage var bound_br:Vector2 = Vector2(1, 1)
@export_storage var position:Rect2 = Rect2()
@export_storage var screenshot:Texture2D = null
@export_storage var bounds:AABB = AABB()

func _init() -> void:
	if guid.is_empty():
		guid = Global.generate_guid()
		
func get_guid() -> String:
	return guid

func get_portals() -> Array[PortalData]:
	return portals
