extends Resource
class_name AreaOfEffectData

##是否允许命中 Faction.CrystalBeacon
@export var can_hit_beacons:bool = false
##自动造成附加命中
@export var deal_attached_hit_automatically:bool = true
##自动开始检测,是否在 Awake 后自动开始检测
@export var start_detecting_automatically:bool = false
##如果目标是 Fjor 且最近 1 秒完美格挡过，则跳过
@export var extra_grace_if_perfect_blocked_recently:bool = false
##自动检测延迟
@export var delay_before_auto_detect:float = 0
##是否持续命中同一目标
@export var hit_continuously:bool = false
##命中回调只调一次
@export var call_on_applied_hit_only_once:bool = false
##按 tick 命中
@export var hit_by_ticks:bool = false
##tick 时长
@export var tick_duration:float = 0
##阵营
@export var faction:Enums.Faction = Enums.Faction.Player
@export_flags_2d_physics var collision_mask:int = 0

@export var points:PackedVector2Array
@export var max_results:int = 20
