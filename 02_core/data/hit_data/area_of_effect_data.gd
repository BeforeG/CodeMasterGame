extends Resource
class_name AreaOfEffectData

@export var can_hit_beacons:bool = false
@export var deal_attached_hit_automatically:bool = false
@export var start_detecting_automatically:bool = false
@export var extra_grace_if_perfect_blocked_recently:bool = false
@export var delay_before_auto_detect:float = 0
@export var hit_continuously:bool = false
@export var call_on_applied_hit_only_once:bool = false
@export var hit_by_ticks:bool = false
@export var tick_duration:float = 0
@export var faction:Enums.Faction = Enums.Faction.Player
@export var target_layers:int = 0

@export var polygon:PackedVector2Array
