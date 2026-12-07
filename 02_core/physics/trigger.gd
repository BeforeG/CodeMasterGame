extends Area2D
class_name Trigger
#@onready var collision_shape: CollisionShape2D = $CollisionShape2D

enum TriggerTargets {
	Player = 0,
	Enemy = 1,
	Character = 2,
	SpecificObject = 3,
	LayerMask = 4,
	Tag = 5
}
@export var react_to:TriggerTargets 
@export var tag:StringName = ""
@export var specific_object:Node2D = null

#### 信号 ####
signal first_enter(other:Node2D)
signal first_exit(other:Node2D)
signal every_enter(other:Node2D)
signal every_exit(other:Node2D)

## 进入次数 
var _entered_times:int = 0
## 退出次数
var _exited_times:int = 0
## 
var _objects_inside:HashSet = HashSet.new()
## 最近一次进入时间
var _last_entered_time:float = 0
## 是否有目标进入
var target_inside:bool:
	get:
		return _objects_inside.size() > 0
## 目标进入持续时间
var target_inside_time:float:
	get:
		if not target_inside:
			return 0
		return Time.get_ticks_msec() - _last_entered_time	

func _ready() -> void:
	body_entered.connect(on_trigger_entered)
	body_exited.connect(on_trigger_exited)
	#area_entered.connect(on_trigger_entered)
	#area_exited.connect(on_trigger_exited)
	
func set_enabled() -> void:
	set_deferred("monitoring", true)
	
func on_trigger_entered(other:Node2D) -> void:
	#if collision_shape.disabled:
		#return	
	match react_to:
		TriggerTargets.Player:
			if other is Player:
				_count_entered(other)
		TriggerTargets.Enemy:
			if other is Enemy:
				_count_entered(other)
		TriggerTargets.Character:
			if other is Character:
				_count_entered(other)
		TriggerTargets.SpecificObject:
			if other == specific_object or specific_object.is_ancestor_of(other):
				_count_entered(specific_object)
		TriggerTargets.LayerMask:
			if other is CollisionObject2D:
				if (other.collision_layer & collision_mask) != 0:
					_count_entered(other)
			elif other is TileMapLayer:
					_count_entered(other)
		TriggerTargets.Tag:
			if other.is_in_group(tag):
				_count_entered(other)

func _count_entered(other:Node2D) -> void:
	_objects_inside.add(other)
	if _objects_inside.size() == 1:
		_last_entered_time = Time.get_ticks_msec()
	if _entered_times == 0:
		first_enter.emit(other)
	_entered_times += 1
	on_entered(other)
	every_enter.emit(other)

func on_trigger_exited(other:Node2D) -> void:
	#if collision_shape.disabled:
		#return	

	match react_to:
		TriggerTargets.Player:
			if other is Player:
				_count_exited(other)
		TriggerTargets.Enemy:
			if other is Enemy:
				_count_exited(other)
		TriggerTargets.Character:
			if other is Character:
				_count_exited(other)
		TriggerTargets.SpecificObject:
			if other == specific_object:
				_count_exited(specific_object)
		TriggerTargets.LayerMask:
			if other is CollisionObject2D:
				if (other.collision_layer & collision_mask) != 0:
					_count_exited(other)
			elif other is TileMapLayer:
				_count_entered(other)
		TriggerTargets.Tag:
			if other.is_in_group(tag):
				_count_exited(other)
	
func _count_exited(other:Node2D) -> void:
	_objects_inside.erase(other)
	if _exited_times == 0:
		first_exit.emit(other)
	_exited_times += 1
	on_exited(other)
	every_exit.emit(other)

@warning_ignore("unused_parameter")	
func on_entered(other:Node2D)-> void:pass
@warning_ignore("unused_parameter")
func on_exited(other:Node2D)-> void:pass
