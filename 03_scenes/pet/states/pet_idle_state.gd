extends BaseState
class_name PetIdleState

var follow_target:Character = null

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	if follow_target == null:
		follow_target = character.follow_target	
	character.set_character_velocity(Vector2.ZERO)

func _physics_update(delta: float) -> void:
	super(delta)
	if character.distance_to_target() > character.min_distance:
		state_machine.change_state(&"FollowState")
	

func _exit() -> void:
	super()

			
