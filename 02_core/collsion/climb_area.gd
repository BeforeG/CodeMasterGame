extends Area2D
class_name ClimbArea


func _ready() -> void:
	body_entered.connect(on_body_entered)
	
func on_body_entered(body:Node2D) -> void:
	if body is Player:
		EventBus.climb_area_entered.emit(self)
