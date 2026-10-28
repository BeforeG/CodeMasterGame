extends Camera2D

var player: Node2D
var _following: bool = false

func _ready() -> void:
	#global_position = player.global_position
	EventBus.dialog_start.connect(on_dialog_start)
	EventBus.dialog_end.connect(on_dialog_end)
	player = get_parent().get_node_or_null("Player")
	#if not player:
		#player = get_tree().get_first_node_in_group("Player")
	if player: _following = true
	global_position = _follow_position()

func _physics_process(_delta: float) -> void:
	if _following:
		global_position = _follow_position()
		#global_position = player.global_position.round()
	#pass

func on_dialog_start(_player:Node2D, npc:Node2D, duration:float = 0.6) -> void:
	_following = false
	var mid := (player.global_position + npc.global_position) * 0.5 + Vector2(0, 75)
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(self, "global_position", mid, duration)
	await t.finished
	
func on_dialog_end(duration: float = 0.6) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(self, "global_position", _follow_position(), duration)
	await t.finished
	_following = true
	
func _follow_position() -> Vector2:
	#return Vector2(player.global_position.x + offset.x, offset.y)
	#return player.global_position + Vector2(0, 75)
	return Vector2(player.global_position.x, 228)
