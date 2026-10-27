extends Node2D

var player:Player
var player_hud:PlayerHUD
var player_hud_control:Control
var npc_in_dialog:bool = false

func _ready() -> void:
	player = get_node_or_null("Player")
	player_hud = get_node_or_null("PlayerHUD")
	player_hud_control = player_hud.get_node("Control")
	
	EventBus.dialog_start.connect(on_dialog_start)
	EventBus.dialog_end.connect(on_dialog_end)
	
	_show_level_title()
	
func on_dialog_start(_player: Node2D, _npc: Node2D) -> void:
	npc_in_dialog = true
	player_hud_control.visible = false
	player.set_process_input(false)#关闭player的控制


func on_dialog_end() -> void:
	npc_in_dialog = false
	player_hud_control.visible = true	
	player.set_process_input(true)#打开player的控制
	
func _input(event: InputEvent) -> void:
	if not npc_in_dialog and event.is_action_pressed(&"ui_cancel"):
		PauseMenu.open_pause_menu()
		
#TODO 这个函数要放到更高一层
func _show_level_title() -> void:
	var tween:Tween = create_tween()
	tween.tween_property(%TitleLabel, "self_modulate", Color(1.0, 1.0, 1.0 ,1.0), 1.0)
	tween.tween_interval(1.0)
	tween.tween_property(%TitleLabel, "self_modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
