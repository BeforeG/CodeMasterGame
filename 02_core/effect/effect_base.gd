@abstract
extends Node2D
class_name EffectBase

## 可以被实例化
@export var instantiable:bool = false
## 是否继承缩放
@export var inherit_scale:bool = true
## 是否继承旋转
@export var inherit_rotation:bool = true
## 父节点实例 ??
@export var instance_parent:Node2D
## 
var _from_hit:bool
## 方向
var direction:Vector2 = Vector2.ZERO
## 向上方向
var up_direction:Vector2 = Vector2.ZERO
## 倍率
var multiplier:float = 1.0

var should_make_instance:bool:
	get:
		if self is ScreenShakeEffect:
			return false
		return instantiable

func play_from_hit(hit:Hit) -> void:
	direction = Vector2(hit.x_direction, 1.0)
	multiplier = sqrt(hit.damage) * 0.5
	_from_hit = true
	play()

@warning_ignore("unused_parameter")
func play(hit:Hit = null) -> void:
	if should_make_instance:
		_make_instance().on_play()
	else:
		on_play()
	
func _make_instance() -> EffectBase:
	# 使用 DUPLICATE_USE_INSTANTIATION 更贴近预制体实例化行为
	var effect_base: EffectBase = duplicate(DUPLICATE_USE_INSTANTIATION) as EffectBase
	if effect_base == null:
		push_error("Failed to duplicate EffectBase")
		return null
	# 2. 确定父节点并添加到场景树，同时处理初始变换
	if instance_parent:
		# 有父节点：保持世界变换不变
		var original_global_transform:Transform2D = self.global_transform
		instance_parent.add_child(effect_base)
		effect_base.global_transform = original_global_transform
	else:
		# 无父节点：添加到当前场景根节点，位置为原对象世界位置
		var scene_root:Node = get_tree().current_scene
		if scene_root == null:
			scene_root = get_tree().root
		scene_root.add_child(effect_base)
		effect_base.global_position = self.global_position
		effect_base.global_rotation = 0

	if not effect_base.visible:
		effect_base.visible = true

	if inherit_scale:
		effect_base.global_scale = self.global_scale

	if inherit_rotation:
		if instance_parent:
			effect_base.rotation = self.rotation          # 局部旋转
		else:
			effect_base.global_rotation = self.global_rotation  # 世界旋转

	effect_base.direction = direction
	effect_base.up_direction = up_direction
	effect_base.multiplier = multiplier

	return effect_base

func play_at_position(pos:Vector2) -> void:
	var effect_base:EffectBase = _make_instance() if should_make_instance else self
	effect_base.global_position = pos
	effect_base.on_play()

func play_at_Node2D(node:Node2D) -> void:
	var effect_base:EffectBase = _make_instance() if should_make_instance else self
	effect_base.global_position = node.global_position
	effect_base.on_play()


func stop() -> void:
	on_stop()

@abstract
func on_stop() -> void
	
@abstract
func on_play() -> void
