extends CanvasLayer
#tip 这个CanvasLayer 要 layer=1

var health_points:Array[HealthPoint] = []

@onready var h_flow_container: HFlowContainer = %HFlowContainer
@onready var control: Control = %Control

const HEALTH_POINT = preload("uid://ipmyuqq1rryo")

func _ready() -> void:
	EventBus.dialog_start.connect(on_dialog_start)
	EventBus.dialog_end.connect(on_dialog_end)
	for i in range(5):
		var health_point:HealthPoint = HEALTH_POINT.instantiate()
		h_flow_container.add_child(health_point)
		#health_point.hide()
		health_points.append(health_point)
		
func on_dialog_start(_player: Node2D, _npc: Node2D) -> void:
	visible = false
	control.accept_event()
	#get_viewport().set_input_as_handled()

	
func on_dialog_end() -> void:
	visible = true
	
func _update_max_hp(max_hp:int) -> void:
	for index in roundi(max_hp):
		health_points[index].show()
		health_points[index].normal()
		
func update_hp(current_hp:int, max_hp:int) -> void:
	_update_max_hp(max_hp)
	for index in roundi(max_hp * 0.5):
		_update_heart(index, current_hp)
	
func _update_heart(_index:int, _current_hp:int) -> void:
	pass
