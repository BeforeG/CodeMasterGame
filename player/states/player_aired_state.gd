extends PlayerState
class_name PlayerAiredState

func _ready() -> void:
	super()
	
func _enter() -> void:
	pass

func _physics_update(delta: float) -> void:
	# 空中阻力：线性减速到 0，和帧率无关
	player.velocity.x = move_toward(player.velocity.x, 0, player.air_friction * delta)
	# 重力：加速度，要乘 delta
	player.velocity.y = min(player.velocity.y + player.gravity * delta, player.max_fall_speed)
	
			#if(Input.isMouseDown()){//空中状态可以触发攻击
			#this.stateMachine.change(this.player.jumpAttackState);
		#}

func _exit() -> void:
	pass

			
