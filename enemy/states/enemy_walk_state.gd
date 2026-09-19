extends BaseState
class_name EnemyWalkState

func _ready() -> void:
	super()
	
func _enter() -> void:
	character.direction = 1
	character._animation_player.play("Walk")

func _physics_update(delta: float) -> void:
	super(delta)
	character.velocity.x = character.direction * character.speed
	if not character.is_on_floor():
		# 重力：加速度，要乘 delta
		character.velocity.y = min(character.velocity.y + character.gravity * delta, character.max_fall_speed)
	character.update_facing_direction()

func _exit() -> void:
	pass

			
