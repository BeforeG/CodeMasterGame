#extends BaseState
#class_name EnemyState
#
#var enemy:Enemy
#
#func _ready():	
#	enemy = character as Enemy
#
#func _physics_update(delta: float) -> void:
#	super(delta)
#	if character.is_stunned:
#		state_machine.change_state("Hit")
#		return
