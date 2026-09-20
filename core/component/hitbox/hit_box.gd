extends Area2D
class_name HitBox

signal hit #击中反馈信号

@export var damage:int = 1 #基础伤害
@export var hit_multiple:bool = false #是否具有群杀能力

func _ready() -> void:
	area_entered.connect(on_area_entered)
	body_entered.connect(on_body_entered)

# 触发对方的get_hurt函数，传递伤害值
func apply_hit(hurt_box: Area2D):
	if hurt_box.has_method("get_hurt"):
		hurt_box.get_hurt(self)
	set_deferred("monitoring", hit_multiple)

func on_area_entered(area:Area2D) -> void:
	hit.emit()
	apply_hit(area)

@warning_ignore("unused_parameter")	
func on_body_entered(body:Node2D) -> void:
	hit.emit()
