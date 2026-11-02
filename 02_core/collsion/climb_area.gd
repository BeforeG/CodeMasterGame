extends Area2D
class_name ClimbArea

func _ready() -> void:
	body_entered.connect(on_body_entered)
	body_exited.connect(on_body_exited)
	
func on_body_entered(body:Node2D) -> void:
	if body is Player and "climb_area" in body:
		body.climb_area = self
		
func on_body_exited(body:Node2D) -> void:
	if body is Player and "climb_area" in body and body.climb_area == self:
		body.climb_area = null
