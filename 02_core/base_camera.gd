extends Camera2D

@export var player: Node2D
var _following: bool = true

func _ready() -> void:
	#global_position = player.global_position
	EventBus.dialog_start.connect(on_dialog_start)
	EventBus.dialog_end.connect(on_dialog_end)
	global_position = player.global_position + Vector2(0, -30)

func _physics_process(_delta: float) -> void:
	if _following:
		global_position = Vector2(player.global_position.x, global_position.y)
		##global_position = player.global_position.round()
	#pass
	

func on_dialog_start(_player:Node2D, npc:Node2D, duration:float = 0.6) -> void:
	_following = false
	var mid := (player.global_position + npc.global_position) * 0.5
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(self, "global_position", mid, duration)
	await t.finished
	
func on_dialog_end(duration: float = 0.6) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(self, "global_position", player.global_position, duration)
	await t.finished
	_following = true
