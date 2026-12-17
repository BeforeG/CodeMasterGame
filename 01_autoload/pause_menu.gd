extends Node2D

@onready var canvas_layer: CanvasLayer = $CanvasLayer

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	canvas_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	
	%Resume.pressed.connect(_on_resume_button_pressed)
	%Setting.pressed.connect(_on_setting_button_pressed)
	%MainMeun.pressed.connect(_on_mainmeun_button_pressed)
	%Quit.pressed.connect(_on_quit_button_pressed)
	
	_hide_pause_menu()
	
##打开暂停菜单	
func open_pause_menu() -> void:
	get_tree().paused = true
	GameplayInputHandler.set_gameplay_input_enabled(false)
	canvas_layer.show()
	%Resume.grab_focus()	

#继续游戏	
func _on_resume_button_pressed() -> void:
	#print("_on_resume_button_pressed")
	_hide_pause_menu()
	
#设置选项	
func _on_setting_button_pressed() -> void:
	pass
	
#主菜单	
func _on_mainmeun_button_pressed() -> void:
	_hide_pause_menu()
	#Transition.switch_to_main_menu()

#退出游戏	
func _on_quit_button_pressed():
	# 退出前最好先恢复游戏树的时间流逝（防止某些引擎底层的清理问题）
	get_tree().paused = false
	get_tree().quit()


func _hide_pause_menu() -> void:
	get_tree().paused = false
	GameplayInputHandler.set_gameplay_input_enabled(true)
	get_viewport().gui_release_focus()
	canvas_layer.hide()

func _unhandled_input(event: InputEvent) -> void:
	if not canvas_layer.visible:
		return
	if event.is_action_pressed(&"cancel"):
		get_viewport().set_input_as_handled()
		_on_resume_button_pressed()
