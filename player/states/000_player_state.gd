extends BaseState
class_name PlayerState

var player: Player

func _ready():
	super()	
	player = character as Player

## 物理更新
func _physics_update(delta: float) -> void:
	super(delta)
	##TODO 从墙上起跳感觉不应该允许冲刺
	if player.dash_pressed && player.can_dash():
		if (player.is_on_floor() 
		and player.up_pressed):
			if SkillSystem.can_use(&"BackDash"):
				state_machine.change_state(&"Attack/BackDash")
		else:
			if SkillSystem.can_use(&"Dash"):			
				state_machine.change_state(&"Attack/Dash")
		
