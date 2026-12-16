extends Node

@onready var effect: ColorRect = %Effect
var scenes:Dictionary[StringName, Node2D] = {}

func _ready() -> void:
	#隐藏鼠标
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)   #设置鼠标为隐藏模式
	effect.mouse_filter = Control.MOUSE_FILTER_STOP 
	
	scenes[&"main_menu"] = preload("uid://btpelgpwa4i3s").instantiate()
	scenes[&"prologue_town"] = preload("uid://drss27cpc4jlq").instantiate()
	scenes[&"prologue_1"] = preload("uid://bu0amhp5r06wp").instantiate()
	
func switch_to_main_menu() -> void:
	var tween:Tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(effect.material,"shader_parameter/progress", 1.0 , 1.0)
	await tween.finished
	
	get_tree().root.remove_child(get_tree().current_scene)
	get_tree().root.add_child(scenes[&"main_menu"])
	get_tree().current_scene = scenes[&"main_menu"]
	get_tree().paused = false  
	
	tween = create_tween() 
	tween.tween_property(effect.material,"shader_parameter/progress", 0.0 , 1.0)
	
func switch_to(scene_name:StringName) -> void:
	var player = get_tree().current_scene.get_node_or_null("PlayerNode/Player")
	if player:
		player.reparent(get_tree().root)
	
	var tween:Tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS) #强制忽略暂停状态
	tween.tween_property(effect.material,"shader_parameter/progress", 1.0 , 1.0)
	await tween.finished
	get_tree().root.remove_child(get_tree().current_scene)
	if "is_transtioning" in scenes[scene_name]:
		scenes[scene_name].is_transtioning = false
	get_tree().root.add_child(scenes[scene_name])
	get_tree().current_scene = scenes[scene_name]
	if player:	
		player.restore() #重置player状态
		player.global_position = get_tree().current_scene.get_node("TransitionMarker").global_position
		#var player_node:Node2D = get_tree().current_scene.get_node("PlayerNode").get_node_or_null("Player")
		#if player_node:
		#	get_tree().current_scene.get_node("PlayerNode").remove_child(player_node)
		#	player_node.queue_free()
		#player.reparent(get_tree().current_scene.get_node("PlayerNode"))
	#if get_tree().current_scene.has_method("set_camera"):
	#	get_tree().current_scene.set_camera_target()
	
	get_tree().paused = false #恢复暂停状态
	
	tween = create_tween() #创建一个新动画，刚才的动画已经完成
	tween.tween_property(effect.material,"shader_parameter/progress", 0.0 , 1.0)
	
func show_transition_out() -> Tween:
	var tween:Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(effect.material,"shader_parameter/progress", 1.0 , 1.0)
	return tween
	
func show_transition_in() -> Tween:
	var tween:Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(effect.material,"shader_parameter/progress", 0.0 , 1.0)
	return tween
