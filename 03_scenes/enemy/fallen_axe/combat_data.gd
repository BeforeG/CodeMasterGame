extends Resource
class_name CombatData

@export var id: String = ""                          # 技能唯一 ID
@export var anim_name: String = ""                   # 对应动画名
@export var total_duration: float = 3.0              # 技能总时长
@export var super_armor: bool = false                # 是否霸体
@export var cooldown: float = 0.0                    # 冷却时间
@export var cooldown_after_release: bool = true      # 释放后立即计时
@export var combo_chain: Array[String] = []          # 连击链，填后续技能 ID


@export var cancel_rules: Array[CancelRule] = []
