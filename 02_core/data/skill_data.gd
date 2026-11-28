extends Resource
class_name SkillData

@export_group("基础数据")
@export var id:StringName = &""                                 #技能 ID         
@export var display_name:StringName = &""                       #技能显示名称
@export var skill_type:Enums.SkillType = Enums.SkillType.Attack #技能类型
@export var allocated:bool = true                               #是否解锁

@export_group("动画数据")
@export var anim_name:StringName = &""                   #主动画 状态进入后播放的主角色动画
@export var lib_anim_name:StringName = &""                 #animationPlayer lib 中的动画名称
#var use_alter_anim:bool = false                          #替代动画开关 是否允许根据条件选择另一套动画
#var alter_anim_name:StringName = &""                     #替代动画 满足条件时替换主动画的动画资源
#替代动画条件	altCondition	                             #决定使用主动画还是替代动画的黑板变量。
@export var play_times:int = 1                           #动画重复播放次数，通常为 1。
@export var finish_on_anim_end:bool = true               #动画播放完后是否自动结束当前 FSM 状态
#结束事件	eventOnFinished	动画结束时发送的事件，例如 SETTLE。
@export var face_input_on_execute:bool = true            #进入技能时是否按照水平输入改变角色朝向
@export var save_elapsed_time:bool = false               #是否保存已播放时间

@export_group("动画帧动作")
# 执行模式 动作是并行执行还是顺序执行
@export var execution_mode:ActionList.ActionsExecutionMode = ActionList.ActionsExecutionMode.Parallel    
# 可打断帧
@export var interruptable_until_frame:int = 0  
# 允许离开帧          
@export var allowed_exit_frame:int = 0                   
#@export var enter_action_list:Array[ActionTaskData] = [] #入口动作列表	进入状态时执行一次的额外动作
# 帧动作列表 按动画帧启动和停止的动作集合
@export var action_list:Array[ActionTask] = []      

#@export_group("伤害数据")
#@export var area_of_effect_data:AreaOfEffectData
#@export var hit_data:HitData

@export_group("切换判断条件")
@export var conditionlist_list:Array[ConditionList] = []
