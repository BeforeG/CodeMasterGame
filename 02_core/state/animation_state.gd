extends BaseState
class_name AnimationState

## 状态组
@export var state_group:Enums.PlayerStateGroup
@export_group("动画数据")
## 主动画 状态进入后播放的主角色动画
@export var anim_name:StringName = &"" 
## animationPlayer lib 中的动画名称                  
@export var lib_anim_name:StringName = &""              
#var use_alter_anim:bool = false                         #替代动画开关 是否允许根据条件选择另一套动画
#var alter_anim_name:StringName = &""                    #替代动画 满足条件时替换主动画的动画资源
#替代动画条件	altCondition
## 动画重复播放次数	                            
@export var play_times:int = 1
## 动画播放完后是否自动结束当前 FSM 状态                           
@export var finish_on_anim_end:bool = true              
#结束事件	eventOnFinished	动画结束时发送的事件，例如 SETTLE。
@export var face_input_on_execute:bool = false            #进入是否按照水平输入改变角色朝向
@export var save_elapsed_time:bool = false               #是否保存已播放时间

@export_group("动画帧动作")
## 执行模式 动作是并行执行还是顺序执行
@export var execution_mode:ActionList.ActionsExecutionMode = ActionList.ActionsExecutionMode.Parallel    
## 可打断帧
@export var interruptable_until_frame:int = 0  
## 允许离开帧          
@export var allowed_exit_frame:int = 0  
## 入口动作列表	进入状态时执行一次的额外动作                 
@export var enter_action_list:ActionList = ActionList.new()
## 帧动作列表 按动画帧启动和停止的动作集合
@export var action_list:FrameTimedActionList = FrameTimedActionList.new()

var last_frame:int = -1                          #上一次的动画帧数
var _play_times:int =  1                         #动画播放次数

var _action_list:FrameTimedActionList

var animation_end_timer:float = 0

##设置数据
func _ready() -> void:
	# 初始化action_list
	_action_list = FrameTimedActionList.new()
	if action_list and action_list.actions.size() > 0:
		_action_list.actions = action_list.actions.duplicate_deep() #深拷贝
		for action in _action_list.actions:
			action.set_data(character, self)
			_action_list.frame_numbers.append(action.frame_number)
				
	# 初始化conditionlist_list
	if conditionlist_list and conditionlist_list.size() > 0:
		_conditionlist_list = conditionlist_list.duplicate_deep() #深拷贝
		for condition_list in _conditionlist_list:
			for condition in condition_list.conditions:
				condition.enable(character, self)
					
func _enter() -> void:
	super()
	if face_input_on_execute:
		if absf(InputProvider.horizontal.analog_value) > 0.1:
			character.face_direction(InputProvider.horizontal.analog_value)
		character.movement.set_controlled_movement(Vector2.ZERO)

	last_frame = -1
	if not finish_on_anim_end:
		_play_times = 1
	#if (hasEntryActions && entryActions != null)
	#{
		#entryActions.Execute(animationAgent, base.graphBlackboard);
	#}
	_action_list.execute()
	state_machine.set_meta("allowedExitFrame", allowed_exit_frame)
	if character is Player:
		state_machine.set_meta("CurrentStateGroup", state_group)
		LevelManager.player.state_group = state_group
	animation_end_timer = character.get_animation_length(lib_anim_name)
	character.play_animation(anim_name)
	
func _physics_update(delta: float) -> void:
	#if (saveElapsedTime.isDefined)
	#{
	#	saveElapsedTime.value = base.elapsedTime;
	#}
	##################################################################
	## 检查是否动画已经执行完，并且有无条件跳转状态
	for conditionlist in _conditionlist_list:	
		if conditionlist.conditions.size() == 0:
			if animation_finished or animation_end_timer <= 0:
				if finish_on_anim_end:
					state_machine.change_state(conditionlist.next_state)
					return
				else:
					_play_times += 1
					for i in _action_list.actions.size():
						_action_list.end_sub_action_if_running(i, ActionTask.Status.Success)
		#elif conditionlist.check():
		#	state_machine.change_state(conditionlist.next_state)
		#	return
	###################################################################	
	var current_frame:int = character.get_current_animation_frame(lib_anim_name)
	if Global.Action_Debug:
		print("%s[%s]:current_frame=>%d" % [character.name, self.id, current_frame])
	var flag:bool = last_frame != current_frame #上一帧是否跟当前帧一致
	if not flag:
		state_machine.set_meta("CurrentAnimationFrame", current_frame)
	for i in _action_list.actions.size():
		var flag2:bool = _is_one_frame_action(i) #检查是否为单帧执行
		for j in range(last_frame + 1, current_frame):
			if _is_in_range(i, j) or (flag2 and _is_in_point(i, j)):
				_action_list.actions[i].latch = false
				_action_list.execute_sub_action(i)
		if _is_in_range(i, current_frame) or ((flag and flag2) and _is_in_point(i, current_frame)):
			_action_list.actions[i].latch = false
			_action_list.execute_sub_action(i)
		elif flag and not flag2:
			_action_list.end_sub_action_if_running(i, ActionTask.Status.Success)

	last_frame = current_frame
	animation_end_timer = max(0, animation_end_timer - delta)

func _exit() -> void:
	super()
	animation_end_timer = 0
	_action_list.end_action(ActionTask.Status.Success)
	
func _is_one_frame_action(action_id:int) -> bool:
	var int_vector:Vector2i = _action_list.frame_numbers[action_id]
	return 	int_vector.x == int_vector.y	

func _is_in_range(action_id:int, frame:int) -> bool:
	var int_vector:Vector2i = _action_list.frame_numbers[action_id]
	if 	int_vector.x <= frame:
		return int_vector.y > frame
	return false

func _is_in_point(action_id:int, frame:int) -> bool:
	var int_vector:Vector2i = _action_list.frame_numbers[action_id]
	if 	int_vector.x == frame:
		return int_vector.y == frame
	return false
