extends Control
class_name HealthPoint
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func normal() -> void:
	animated_sprite_2d.play(&"Normal")
	
func broken() -> void:
	animated_sprite_2d.play(&"Broken")
	
func restoring() -> void:
	animated_sprite_2d.play(&"Restoring")
