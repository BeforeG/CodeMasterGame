extends PlayerState
class_name PlayerSkillState

var skill_data:SkillData                         #传入的攻击数据
var last_frame:int = -1                          #上一次的动画帧数
var _play_times:int =  1                         #动画播放次数
var allowed_exit_frame:int = -1                  #允许退出动画的帧数

#var _entry_actions:ActionList                   #入口执行动作
var _action_list:FrameTimedActionList            #帧动作列表
var _conditionlist_list:Array[ConditionList] = []#条件转换列表

var combo:bool = false
var animation_end_timer:float = 0

var interruptable_until_frame:int = 0            #可打断帧数 TODO 

##设置攻击数据
func set_data(data: SkillData):
	skill_data = data
	allowed_exit_frame = skill_data.allowed_exit_frame
	interruptable_until_frame = skill_data.interruptable_until_frame
	
	# 初始化action_list
	_action_list = FrameTimedActionList.new()
	if skill_data.action_list and skill_data.action_list.size() > 0:
		for action_data in skill_data.action_list:
			if Global.Actions.has(action_data.action_class):
				var action_script := Global.Actions[action_data.action_class] as GDScript 
				var action:ActionTask = action_script.new()
				action.set_data(player, action_data)           		
				_action_list.actions.append(action)
				_action_list.frame_numbers.append(action_data.frame_number)
				
	# 初始化conditionlist_list
	if skill_data.conditionlist_list and skill_data.conditionlist_list.size() > 0:
		for condition_list_data in skill_data.conditionlist_list:
			var condition_list = ConditionList.new()
			condition_list.next_state = condition_list_data.next_state
			condition_list.check_mode = condition_list_data.check_mode
			for condition_data in condition_list_data.conditions_data:
				print("id=%s condition_class=%s"%[skill_data.id, condition_data.condition_class])
				var condition_script: = Global.Conditions[condition_data.condition_class] as GDScript  
				var condition:ConditionTask = condition_script.new()
				condition.enable(player, self, condition_data)
				condition_list.add_condition(condition)
			_conditionlist_list.append(condition_list)
			
func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	animation_finished = false
	if not player._animation_state_machine.state_finished.is_connected(_on_state_finished):
		player._animation_state_machine.state_finished.connect(_on_state_finished)
	if skill_data.face_input_on_execute:
		if player.direction > 0.1 || player.direction < 0.1:
			player.face()
		player.movement.set_controlled_movement(Vector2.ZERO)

	last_frame = -1
	if not skill_data.finish_on_anim_end:
		_play_times = 1
	#if (hasEntryActions && entryActions != null)
	#{
		#entryActions.Execute(animationAgent, base.graphBlackboard);
	#}
	_action_list.execute()
	
	animation_end_timer = player.get_animation_length(skill_data.lib_anim_name)
	player.play_animation(skill_data.anim_name)
	
func _physics_update(delta: float) -> void:
	#print(player.velocity)
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	#if (saveElapsedTime.isDefined)
	#{
		#saveElapsedTime.value = base.elapsedTime;
	#}
	###################################################################
	for conditionlist in _conditionlist_list:	
		if conditionlist.check():
			state_machine.change_state(conditionlist.next_state)
			return
	###################################################################	
	
	if animation_finished or animation_end_timer <= 0:
		if skill_data.finish_on_anim_end:
			if player.is_on_floor():
				state_machine.change_state(&"GroundState")
				return
			else:
				state_machine.change_state(&"FallState")
				return
		else:
			#这里暂时没有实现多次执行动画。是不是要再play一次？？TODO
			_play_times += 1
			for i in _action_list.size():
				_action_list.end_sub_action_if_running(i, Enums.Status.Success)
	else:
		var current_frame:int = player.get_current_animation_frame(skill_data.lib_anim_name)
		print("current_frame=>",current_frame)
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
				_action_list.end_sub_action_if_running(i, Enums.Status.Success)

		last_frame = current_frame
		animation_end_timer = max(0, animation_end_timer - delta)

func _exit() -> void:
	super()
	animation_end_timer = 0
	player._animation_state_machine.state_finished.disconnect(_on_state_finished)
	_action_list.end_action(Enums.Status.Success)
	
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

#信号绑定
func _on_state_finished(state_name:StringName) -> void:
	print("_on_state_finished:", state_name)
	if state_name == skill_data.anim_name:
		animation_finished = true
