extends Node
class_name BaseVFX

var _original_material:Material

var on_damage_material:Material 
var on_damage_vfx_duration: = 0.2

var sprite: Node2D
var damage_is_playing:bool = false

func _ready() -> void:
	if sprite == null:
		sprite = get_parent().get_node("Sprite2D")
	for child in sprite.get_children(): 
		child.use_parent_material = true
	
	_original_material = sprite.material
	
	on_damage_material  = ShaderMaterial.new()
	on_damage_material.shader = preload("uid://ce3vmuryw6q1b")
	
func play_on_damage_vfx() -> void:
	if damage_is_playing:return
	damage_is_playing = true
	sprite.material = on_damage_material
	await get_tree().create_timer(on_damage_vfx_duration).timeout
	sprite.material = _original_material
	damage_is_playing = false
	
## entity_vfx.gd
#class_name EntityVFX
#extends Node
#
#@export var sprite: Sprite2D
#
#var _flash_time := 0.0
#var _blink_time := 0.0
#var _blink_color := Color.WHITE
#var _blink_toggle := false
#
#func _ready():
	#if sprite == null:
		#sprite = get_parent().get_node("Sprite2D")
#
#func _process(delta):
	#if sprite == null:
		#return
#
	## 闪白：按时间减
	#var flash := 0.0
	#if _flash_time > 0.0:
		#_flash_time -= delta
		#flash = 1.0 if _flash_time > 0.0 else 0.0
#
	## 状态闪烁：按时间减
	#var blink := Color.WHITE
	#if _blink_time > 0.0:
		#_blink_time -= delta
		#_blink_toggle = not _blink_toggle
		#blink = _blink_color * (1.2 if _blink_toggle else 0.9)
		#if _blink_time <= 0.0:
			#blink = Color.WHITE
#
	#sprite.modulate = Color.WHITE.lerp(Color(10, 10, 10), flash)
	#sprite.self_modulate = blink
#
#func play_on_damage_vfx(duration := 0.2):
	#_flash_time = duration
#
#func play_status_vfx(duration: float, color: Color):
	#_blink_time = duration
	#_blink_color = color
	#_blink_toggle = false
