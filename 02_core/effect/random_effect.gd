extends EffectBase
class_name RandomEffect

signal effect_play
signal effect_stop

@export var delay:float
@export var play_on_ready:bool 

var _effects:Array[EffectBase] = []

func _ready() -> void:
	for child in get_children():
		if child is EffectBase:
			_effects.append(child)

func on_play() -> void:
	if is_instance_valid(self):
		if delay > 0.0:
			_wait_before_play()
		else:
			_do_play()

func _wait_before_play() -> void:
	await get_tree().create_timer(delay).timeout
	if is_instance_valid(self): # 防止在等待期间特效被销毁
		_do_play()

func _do_play() -> void:
	var num:int = randi() % _effects.size()
	_effects[num].play()
	effect_play.emit()
	
func on_stop() -> void:
	effect_stop.emit()
