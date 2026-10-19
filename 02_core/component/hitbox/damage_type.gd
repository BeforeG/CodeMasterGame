# damage_type.gd
class_name DamageType
extends Resource

## 伤害类型定义。每种伤害类型是一个 .tres 资源。
## 描述"火焰伤害""冰冻伤害"这类信息：颜色、倍率、状态、VFX。

# ===== 标识 =====
@export var id: StringName = &"physical"        # 唯一标识
@export var display_name: String = "物理"        # 显示名

# ===== 视觉 =====
@export var color: Color = Color.WHITE          # 主色（UI、VFX、染色）

# ===== 数值 =====
@export var damage_multiplier: float = 1.0      # 伤害倍率
@export var knockback_multiplier: float = 1.0   # 击退倍率

# ===== 附带效果 =====
#@export var status_effect: StatusEffect         # 附带的状态（燃烧/冰冻/麻痹）
#@export var status_chance: float = 1.0          # 触发概率（0~1）

# ===== 特效 =====
@export var hit_vfx_scene: PackedScene          # 命中特效场景
@export var hit_sound: AudioStream              # 命中音效
