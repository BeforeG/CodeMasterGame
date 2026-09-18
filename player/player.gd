extends CharacterBody2D
class_name player


@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	#animation_player.play("Idle");
	pass

func _physics_process(delta: float) -> void:
	pass

func _process(delta: float) -> void:
	pass
	
