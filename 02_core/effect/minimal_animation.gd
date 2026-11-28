extends EffectBase
class_name MinimalAnimation

@export var play_on_ready:bool 
@export var randomize_start_frame:bool = false
@export var animated_sprite:AnimatedSprite2D
@export var animation_name:StringName = &"default"

func _ready() -> void:
	if not animated_sprite:
		animated_sprite = get_child(0) as AnimatedSprite2D
	animated_sprite.animation_finished.connect(stop)
	if play_on_ready:
		play()

func on_play() -> void:
	animated_sprite.show()
	if randomize_start_frame:
		var start_frame:int = randi() % animated_sprite.get_frame()	
		animated_sprite.set_frame_and_progress(start_frame, 0)
	else:
		animated_sprite.set_frame_and_progress(0, 0)
	animated_sprite.play(&"default")

func on_stop() -> void:
	animated_sprite.hide()
	animated_sprite.stop()
