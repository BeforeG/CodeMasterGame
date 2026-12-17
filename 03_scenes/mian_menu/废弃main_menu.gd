#extends Node2D
#
#@onready var canvas_layer: CanvasLayer = $CanvasLayer
#
#func _ready():
#	
#	await get_tree().process_frame # 等待一帧
#	%Play.grab_focus()
#	%Play.pressed.connect(_on_play_button_pressed)
#	
#	
#func _on_play_button_pressed() -> void:
#	#ui_sound.play()
#	
#	canvas_layer.process_mode = Node.PROCESS_MODE_DISABLED
#	canvas_layer.hide()
#	Transition.switch_to(&"prologue_town") #prologue_town.tscn
#	
