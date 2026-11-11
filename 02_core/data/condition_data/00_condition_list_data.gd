extends Resource
class_name ConditionListData

## 条件验证通过切换的下一个状态
@export var next_state:StringName
## 条件检测模式
@export var check_mode:ConditionTask.ConditionsCheckMode
## 条件数据列表
@export var conditions_data:Array[ConditionData] = []
