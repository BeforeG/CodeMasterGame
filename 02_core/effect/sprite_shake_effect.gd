extends EffectBase
class_name SpriteShakeEffect

@export var shake_on_character_stun:bool
@export var play_on_ready:bool
@export var shake_count:int = 9
@export var ticks_between_shakes:int = 2

@export var character:Character
@export var sprite:Sprite2D

func _ready() -> void:
	if shake_on_character_stun:
		character.stunned.connect(on_stun)
	if play_on_ready:
		play()	
	
func on_stun() -> void:
	Shaker.shake(character.sprite, shake_count, ticks_between_shakes)
	
func on_play() -> void:
	if sprite:
		Shaker.shake(sprite, shake_count, ticks_between_shakes)

func on_stop() -> void:
	pass
