extends Node

var poison_hit:Hit
var active_scene_id:String
var player:Player
var is_main_menu:bool = false
static var DBG_OverrideDamage:int = -1

static var LayerDamageable:int 
static var LayerProjectile:int

const PlAYER_SCENE = preload("uid://1q2k28bo4uxo") #加载player场景

func _ready() -> void:
	player = PlAYER_SCENE.instantiate() as Player
	#_player = GameObject.FindWithTag("Player")?.GetComponent<Fjor>();
	LayerDamageable = 1 << 9
	LayerProjectile = 1 << 18
