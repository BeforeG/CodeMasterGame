extends Resource
class_name CombatData

@export var id: String = ""   #技能的唯一ID
@export var anim_name: String = "" #对应的动画名称
@export var total_duration: float = 3.0 #总时长
@export var cooldown: float = 0.0       #冷却时间
@export var super_armor: bool = false
@export var cancel_rules: Array[CancelRule] = []
@export var combo_chain: Array[String] = [] #连击链 填写后续的技能ID
