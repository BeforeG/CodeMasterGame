class_name SceneData
extends Resource

var guid:String = ""
@export var name:String = ""
@export var region_id:String = ""
@export var portals:Array[PortalData] = []
@export var bound_TL:Vector2 = Vector2(-1, -1)
@export var bound_TR:Vector2 = Vector2(1, 1)
@export var position:Rect2 = Rect2()
@export var screenshot:Texture2D = null
@export var bounds:AABB = AABB()

func _init() -> void:
	if guid.is_empty():
		guid = Global.generate_guid()
		
func get_guid() -> String:
	return guid

func get_portals() -> Array[PortalData]:
	return portals
