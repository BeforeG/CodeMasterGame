extends Node

var poison_hit:Hit
var active_scene_id:String
var player:Player
static var DBG_OverrideDamage:int = -1

static var LayerDamageable:int 

func _ready() -> void:
	LayerDamageable = 1 << 10
