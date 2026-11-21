extends Node2D

@onready var canvas_layer: CanvasLayer = $CanvasLayer

func _ready():
	await get_tree().process_frame # 等待一帧
	%Resume.pressed.connect(_on_resume_button_pressed)
	%Setting.pressed.connect(_on_setting_button_pressed)
	%MainMeun.pressed.connect(_on_mainmeun_button_pressed)
	%Quit.pressed.connect(_on_quit_button_pressed)
	
	_hide_pause_menu()
	
##打开暂停菜单	
func open_pause_menu() -> void:
	# 暂停游戏树（所有场景都会冻结）
	get_tree().paused = true
	# 焦点设置：默认选中“继续”按钮（解决你之前问的焦点问题）
	%Resume.grab_focus()

	canvas_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	canvas_layer.show()		

#继续游戏	
func _on_resume_button_pressed() -> void:
	#print("_on_resume_button_pressed")
	_hide_pause_menu()
	
#设置选项	
func _on_setting_button_pressed() -> void:
	pass
	
#主菜单	
func _on_mainmeun_button_pressed() -> void:
	canvas_layer.process_mode = Node.PROCESS_MODE_DISABLED
	canvas_layer.hide()
	#get_viewport().gui_release_focus()
	Transition.switch_to_main_menu()
	
#退出游戏	
func _on_quit_button_pressed():
	# 退出前最好先恢复游戏树的时间流逝（防止某些引擎底层的清理问题）
	get_tree().paused = false
	get_tree().quit()

	
func _hide_pause_menu() -> void:
	canvas_layer.process_mode = Node.PROCESS_MODE_DISABLED
	canvas_layer.hide()	
	# 恢复游戏
	get_tree().paused = false
	# 释放焦点，让游戏重新接管键盘输入
	get_viewport().gui_release_focus()

func _unhandled_input(event):
	# 检测是否按下了“上”键（使用内置的 ui_up 动作）
	if InputProvider.consume_released_if_pressed(
			&"ui_up",                       # 动作名（如果是字符串用 "ui_cancel"）
			VirtualAxis.VerticalModifier.NONE, 
			VirtualAxis.Mode.PRESS, 
			true
		):
		get_viewport().set_input_as_handled() # 告诉引擎这个事件已被处理，防止继续传递
		
	# 检测是否按下了“下”键（使用内置的 ui_down 动作）
	elif InputProvider.consume_released_if_pressed(
			&"ui_down",                       # 动作名（如果是字符串用 "ui_cancel"）
			VirtualAxis.VerticalModifier.NONE, 
			VirtualAxis.Mode.PRESS, 
			true
		):
		get_viewport().set_input_as_handled()
