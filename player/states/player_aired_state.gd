extends PlayerState
class_name PlayerAiredState

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()

func _physics_update(delta: float) -> void:
	super(delta)
	# 空中阻力：线性减速到 0，和帧率无关
	player.set_character_velocity(Vector2(
		move_toward(player.velocity.x, 0, player.air_friction * delta),
		min(player.velocity.y + player.gravity * delta, player.max_fall_speed)
	))
	#if(Input.isMouseDown()){//空中状态可以触发攻击
		#this.stateMachine.change(this.player.jumpAttackState);
	#}

func _exit() -> void:
	super()

			
