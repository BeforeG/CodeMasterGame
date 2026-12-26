extends Resource
class_name BaseState

############################################
var is_debug: bool = Global.State_Debug  #是否打印调试信息
############################################

enum TransitionEvaluationMode{
	CheckContinuously = 0,
	CheckAfterStateFinished = 1,
	CheckManually = 2
}

#图面板用
@export_storage var graph_pos: Vector2 = Vector2.ZERO  
@export var tag:StringName 
## 条件转换列表
@export_group("切换判断条件")
@export var conditionlist_list:Array[ConditionList] = []
var _conditionlist_list:Array[ConditionList] = []

var transitionEvaluation:TransitionEvaluationMode = TransitionEvaluationMode.CheckContinuously
var state_machine:StateMachine
var character:Character
var id:StringName

## 当前状态是否活跃
var is_active: bool = false
var _is_ready: bool = false

var animation_finished:bool = false #动画结束标志

func ready() -> void:
	if _is_ready:
		return
	_ready()
	for condition_list in conditionlist_list:
		for condition in condition_list.conditions:
			condition.enable(character, self)
	_is_ready = true
	_debug("ready()")

func dispose() -> void:
	_dispose()
	_is_ready = false

## 进入状态
func enter() -> bool:
	if is_active:
		return false
	is_active = true
	animation_finished = false
	_enter()
	_debug("enter()")
	return true
	
## 退出状态
func exit() -> bool:
	if not is_active:
		return false
	is_active = false
	animation_finished = false
	_exit()
	_debug("exit()")
	return true

## 更新
func update(delta: float) -> void:
	if not is_active:
		return
	_update(delta)

## 物理更新
func physics_update(delta: float) -> void:
	var num:bool = (transitionEvaluation == TransitionEvaluationMode.CheckContinuously)
	var flag:bool = (transitionEvaluation == TransitionEvaluationMode.CheckAfterStateFinished) and not is_active
	if num or flag:
		check_condition();
	if is_active:
		_physics_update(delta)
	#_debug("physics_update()")

## 虚函数 - 准备
func _ready() -> void:
	pass
	
## 虚函数 - 清理
func _dispose() -> void:
	pass

## 虚函数 - 进入状态
func _enter() -> void:
	pass

## 虚函数 - 退出状态
func _exit() -> void:
	pass

## 虚函数 - 更新
func _update(_delta: float) -> void:
	pass

## 虚函数 - 物理更新
func _physics_update(_delta: float) -> void:
	pass

## 动画事件回调（由 Call Method Track 触发）=====
func on_anim_event(_event_name: String) -> void:
	pass

func check_condition() -> bool:
	for conditionlist in _conditionlist_list:
		if conditionlist.conditions.size() == 0:continue	
		if conditionlist.conditions.size() == 0 or conditionlist.check():
			state_machine.change_state(conditionlist.next_state)
			return true
	return false
	
func _debug(debug_str: String) -> void:
	if not is_debug:
		return
	print("[%s]State:%s => %s" % [character.name, id ,debug_str])
