extends Character
class_name Pet

@export var follow_target:Character
@export var min_distance:float = 100

func _ready() -> void:
	state_machine.register(&"IdleState", PetIdleState.new(), self)
	state_machine.register(&"FollowState", PetFollowState.new(), self)
	super()
	
	
func _update_facing_direction() -> void:
	if signf(velocity.x) != 0:
		if(velocity.x > 0 && facing_direction < 0) || (velocity.x < 0 && facing_direction > 0):
			_sprite.scale.x *= -1
			facing_direction *= -1
	
func direction_to_target() -> float:
	if follow_target == null:
		return 0

	var dx := follow_target.global_position.x - global_position.x
	if absf(dx) > min_distance:
		direction = signf(dx)
	return direction
		
#根据目标位置计算距离
func distance_to_target() -> float:
	if follow_target == null:
		return INF #返回正无穷
	else:
		return abs(follow_target.global_position.x - global_position.x)
	
