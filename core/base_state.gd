## 抽象状态基类
extends Node
class_name BaseState

var state_machine:StateMachine
var character:Character

var is_debug: bool = false  #是否打印调试信息

## 当前状态是否活跃
var is_active: bool = false
var _is_ready: bool = false

var animation_finished:bool = false #动画结束标志

func ready() -> void:
	if _is_ready:
		return
	_ready()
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
	if not is_active:
		return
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

	
func _debug(debug_str: String) -> void:
	if not is_debug:
		return
	print("[State] " + name + ": " + debug_str)
