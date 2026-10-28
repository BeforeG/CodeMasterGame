# dialogue_data.gd
class_name NPCData
extends Resource

@export var position:Vector2 = Vector2(0.0, 0.0)
@export var npc_name:String = ""
@export var collision_area_width:float = 68.0
@export var collision_area_offset:Vector2 = Vector2.ZERO
@export var npc_texture:CompressedTexture2D
@export var offset:Vector2 = Vector2.ZERO

@export var hframes:int = 6
@export var lines:Array[DialogueLine] = []

@export var final_lines:Array[DialogueLine] = []
