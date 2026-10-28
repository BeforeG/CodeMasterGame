extends Node2D


@onready var player: Player = $Player
var player_hud:PlayerHUD
var player_hud_control:Control

@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	_show_level_title()
	_create_player()

#TODO 这个函数要放到更高一层
func _show_level_title() -> void:
	var tween:Tween = create_tween()
	tween.tween_property(%TitleLabel, "self_modulate", Color(1.0, 1.0, 1.0 ,1.0), 1.0)
	tween.tween_interval(1.0)
	tween.tween_property(%TitleLabel, "self_modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)	

func _create_player() -> void:
	#var player_instance = PlAYER_SCENE.instantiate() as Player
	#player_instance.global_position = player_marker.global_position
	#if player_node:
		#player_node.add_child(player_instance)
	#else:
		#add_child(player_instance)
	#player = player_instance
	player_hud = get_node_or_null("PlayerHUD")
	player_hud_control = player_hud.get_node("Control")
	camera.set_target(player)
