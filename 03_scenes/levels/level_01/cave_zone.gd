extends Area2D

@export var player:Node2D            # 把玩家拖进来
@export var rain_effect: CanvasItem   # 现在把那个 ColorRect 雨拖进来！

var current_tween: Tween

func _ready():
	if not player:
		player = LevelManager.player
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body == player:
		print("进入洞穴：雨停了")
		
		if current_tween and current_tween.is_running():
			current_tween.kill()
			
		current_tween = create_tween()
		# 将雨的透明度在 1.5 秒内平滑降至 0
		current_tween.tween_property(rain_effect, "modulate:a", 0.0, 1.5)
		# 完全透明后，直接隐藏节点（节省性能）
		current_tween.tween_callback(func(): rain_effect.visible = false)

func _on_body_exited(body):
	if body == player:
		print("离开洞穴：雨恢复了")
		
		if current_tween and current_tween.is_running():
			current_tween.kill()
			
		# 先把节点显示出来
		rain_effect.visible = true
		
		current_tween = create_tween()
		# 将雨的透明度在 1.5 秒内平滑升回 1
		current_tween.tween_property(rain_effect, "modulate:a", 1.0, 1.5)
