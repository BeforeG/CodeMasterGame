extends Node2D

@onready var canvas_layer: CanvasLayer = $CanvasLayer

func _ready():
	
	await get_tree().process_frame # 等待一帧
	%Play.grab_focus()
	%Play.pressed.connect(_on_play_button_pressed)
	
	
func _on_play_button_pressed() -> void:
	#ui_sound.play()
	
	canvas_layer.process_mode = Node.PROCESS_MODE_DISABLED
	canvas_layer.hide()
	Transition.transition_to("uid://drss27cpc4jlq") #prologue_town.tscn
	
	
func _unhandled_input(event):
	# 检测是否按下了“上”键（使用内置的 ui_up 动作）
	if event.is_action_pressed("ui_up"):
		get_viewport().set_input_as_handled() # 告诉引擎这个事件已被处理，防止继续传递
		
	# 检测是否按下了“下”键（使用内置的 ui_down 动作）
	elif event.is_action_pressed("ui_down"):
		get_viewport().set_input_as_handled()
