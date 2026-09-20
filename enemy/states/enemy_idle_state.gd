extends EnemyState
class_name EnemyIdleState

func _ready() -> void:
	super()
	
func _enter() -> void:
	character.direction = 1
	character.velocity.x = 0
	character.velocity.y = 0
	character.play_animation(&"Idle")

func _physics_update(delta: float) -> void:
	super(delta)
	if not character.is_on_floor():
		# 重力：加速度，要乘 delta
		character.velocity.y = min(character.velocity.y + character.gravity * delta, character.max_fall_speed)
	else:
		character.velocity.y = 0
func _exit() -> void:
	pass
