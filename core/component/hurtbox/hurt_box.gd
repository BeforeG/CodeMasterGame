extends Area2D
class_name HurtBox

signal take_damaged(hit_box:HitBox)

func get_hurt(hit_box:HitBox) -> void:
	take_damaged.emit(hit_box)
	
