extends BaseState
class_name PlayerState

var player: Player

func _ready():	
	player = character as Player

## 物理更新
func physics_update(delta: float) -> void:
	if not is_active:
		return
	##TODO 从墙上起跳感觉不应该允许冲刺
	if player.dash_pressed && player.can_dash():
		state_machine.change_state(&"DashState")
	_physics_update(delta)
