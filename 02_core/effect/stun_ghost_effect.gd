extends Node2D
class_name StunGhostEffect

@export var speed:float = 26.0
@export var character:Character

## 眩晕时生成的残影预制体(需为包含 Sprite2D 根节点的 PackedScene)
@export var ghost_prefab: PackedScene
var _last_instance: Sprite2D

func _ready() -> void:
	if not character.stunned.is_connected(on_stun):
		character.stunned.connect(on_stun)
	#if not character.hit_received.is_connected(on_stun.unbind(1)):
		#character.hit_received.connect(on_stun.unbind(1))
	if not character.death.is_connected(on_death):
		character.death.connect(on_death)
		
func on_stun() -> void:
	var direction:int = character.last_hit_received.x_direction if character.last_hit_received else -character.facing_direction
		# 实例化残影并放到场景根节点下(对应 Unity 的 Instantiate 无 parent)
	var ghost: Sprite2D = ghost_prefab.instantiate()
	get_tree().current_scene.add_child(ghost)
	ghost.global_position = character.global_position + Vector2(direction * 4, 0)

	# 复制渲染状态
	ghost.texture = character.sprite.texture
	ghost.offset = character.sprite.offset
	ghost.hframes = character.sprite.hframes
	ghost.vframes = character.sprite.vframes
	ghost.frame = character.sprite.frame
	ghost.scale = character.sprite.scale
	#ghost.flip_h = character.sprite.flip_h
	#ghost.flip_v = character.sprite.flip_v
	ghost.z_index = character.sprite.z_index - 1
	_last_instance = ghost
	
	# 计算位移速度(受击击退越强越快)
	var extra_speed: float = 10.0 if not character.last_hit_received else character.last_hit_received.knockback.x / 4.0
	var total_speed: float = speed + extra_speed
	var target_position: Vector2 = ghost.global_position + Vector2(total_speed * direction, 0)
	#print("on_stun()",character.sprite.scale,"  ",ghost.scale)
	# 并行执行:淡出 + 位移
	var tween := ghost.create_tween()
	tween.set_parallel(true)
	tween.tween_property(ghost, "modulate:a", 0.0, 1.1 - total_speed * 0.002).set_ease(Tween.EASE_OUT)
	tween.tween_property(ghost, "global_position", target_position, 1.0).set_ease(Tween.EASE_OUT)
		
@warning_ignore("unused_parameter")
func on_death(hit:Hit) -> void:
	if is_instance_valid(_last_instance): 
		_last_instance.queue_free()
