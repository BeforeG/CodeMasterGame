#extends Node2D
#
#var player_hud:PlayerHUD
#var player_hud_control:Control
#
#var is_transtioning:bool = false    
#
#@onready var player_marker: Marker2D = $PlayerMarker
#@onready var player_node: Node2D = $PlayerNode
#@onready var enemy_node: Node2D = $EnemyNode
#
#@onready var camera: Camera2D = $Camera2D
#
#@export var enemy_scene:PackedScene
#
#func _ready() -> void:
#	_show_level_title()
#	player_hud = get_node_or_null("PlayerHUD")
#	player_hud_control = player_hud.get_node("Control")
#	
#	var player_instance = LevelManager.player
#	#var player_instance = PlAYER_SCENE.instantiate() as Player
#	player_instance.global_position = player_marker.global_position
#	if player_node:
#		if player_instance.get_parent():
#			player_instance.reparent(player_node)
#		else:			
#			player_node.add_child(player_instance)
#
#	
#	camera.set_target($CameraFollowProxy)
#		
#	if enemy_scene and enemy_node:
#		for i in range(10):
#			var enemy:Character = enemy_scene.instantiate()
#			enemy_node.add_child(enemy)
#			enemy.global_position = Vector2(110,136)
#			enemy.play_spawn_fx()
#			await get_tree().create_timer(10).timeout
#				
#func _physics_process(_delta: float) -> void:
#	pass
#						
#func _show_level_title() -> void: #TODO 这个函数要放到更高一层
#	var tween:Tween = create_tween()
#	tween.tween_property(%TitleLabel, "self_modulate", Color(1.0, 1.0, 1.0 ,1.0), 1.0)
#	tween.tween_interval(1.0)
#	tween.tween_property(%TitleLabel, "self_modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
#	
