extends Node
class_name AnimationTreeBridge

@export var animation_tree: AnimationTree

func _physics_process(_delta: float) -> void:
	animation_tree.set("parameters/conditions/can_block", SkillSystem.can_use(&"Block"))
