extends EnemyState
class_name AnimationState

var anim_data:AnimationStateData                         #传入数据
var last_frame:int = -1                          #上一次的动画帧数
var _play_times:int =  1                         #动画播放次数
var allowed_exit_frame:int = -1                  #允许退出动画的帧数

#var _entry_actions:ActionList                   #入口执行动作
var _action_list:FrameTimedActionList            #帧动作列表
var _conditionlist_list:Array[ConditionList] = []#条件转换列表

var combo:bool = false
var animation_end_timer:float = 0

var interruptable_until_frame:int = 0            #可打断帧数 TODO 

##设置数据
func set_data(data: AnimationStateData):
	anim_data = data
	allowed_exit_frame = anim_data.allowed_exit_frame
	interruptable_until_frame = anim_data.interruptable_until_frame
	
	# 初始化action_list
	_action_list = FrameTimedActionList.new()
	if anim_data.action_list and anim_data.action_list.size() > 0:
		_action_list.actions = anim_data.action_list.duplicate_deep() #深拷贝
		for action in _action_list.actions:
			action.set_data(character)           		
			_action_list.frame_numbers.append(action.frame_number)
				
	# 初始化conditionlist_list
	if anim_data.conditionlist_list and anim_data.conditionlist_list.size() > 0:
		_conditionlist_list = anim_data.conditionlist_list.duplicate_deep() #深拷贝
		for condition_list in _conditionlist_list:
			for condition in condition_list.conditions:
				condition.enable(character, self)
			
func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	if anim_data.face_input_on_execute:
		if absf(InputProvider.horizontal.analog_value) > 0.1:
			character.face_direction(InputProvider.horizontal.analog_value)
		character.movement.set_controlled_movement(Vector2.ZERO)

	last_frame = -1
	if not anim_data.finish_on_anim_end:
		_play_times = 1
	#if (hasEntryActions && entryActions != null)
	#{
		#entryActions.Execute(animationAgent, base.graphBlackboard);
	#}
	_action_list.execute()
	
	animation_end_timer = character.get_animation_length(anim_data.lib_anim_name)
	character.play_animation(anim_data.anim_name)
	
func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	#if (saveElapsedTime.isDefined)
	#{
		#saveElapsedTime.value = base.elapsedTime;
	#}
	###################################################################
	for conditionlist in _conditionlist_list:	
		if conditionlist.conditions.size() == 0:
			if animation_finished or animation_end_timer <= 0:
				if anim_data.finish_on_anim_end:
					state_machine.change_state(conditionlist.next_state)
					return
				else:
					_play_times += 1
					for i in _action_list.actions.size():
						_action_list.end_sub_action_if_running(i, ActionTask.Status.Success)
		elif conditionlist.check():
			state_machine.change_state(conditionlist.next_state)
			return
	###################################################################	
	var current_frame:int = character.get_current_animation_frame(anim_data.lib_anim_name)
	if Global.Action_Debug:
		print("%s[%s]:current_frame=>%d" % [character.name, self.id, current_frame])
	var flag:bool = last_frame != current_frame #上一帧是否跟当前帧一致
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
