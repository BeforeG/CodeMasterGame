extends ShapeCast2D
class_name AreaOfEffect

@export var can_hit_beacons:bool = false                             #是否允许命中 Faction.CrystalBeacon
@export var deal_attached_hit_automatically:bool = false             #自动造成附加命中
@export var start_detecting_automatically:bool = false               #自动开始检测,是否在 Awake 后自动开始检测
@export var extra_grace_if_perfect_blocked_recently:bool = false     #如果目标是 Fjor 且最近 1 秒完美格挡过，则跳过
@export var delay_before_auto_detect:float = 0                       #自动检测延迟
@export var hit_continuously:bool = false                            #是否持续命中同一目标
@export var call_on_applied_hit_only_once:bool = false               #命中回调只调一次
@export var hit_by_ticks:bool = false                                #按 tick 命中
@export var tick_duration:float = 0                                  #tick 时长
var hit_dealer:Node2D                                                #命中施加者
@export var faction:Enums.Faction = Enums.Faction.Player             #阵营
@export var target_layers:int = 0

signal on_activated              #激活事件 BeginOverlapDetection 成功时
signal on_deactivated    	     #失活事件 EndOverlapDetection 时
signal on_perfect_blocked_hit    #完美格挡事件 命中结果为 PerfectBlocked 或 Ignored 时
signal on_applied_hit            #命中生效事件 （非完美格挡/非忽略）时

var _called_on_applied_hit:bool = false
var _initial_enable:bool = false
var _area:PhysicsShapeQueryParameters2D;
var _cached_targets:Array[Node2D] = []   #本次激活内已命中的目标，用于去重
#private ContactFilter2D _contactFilter;
var _legacy_has_trigger:bool = false
var _legacy_active:bool = false
#public Action<IHittable> overlapDetected; 在造成伤害之前调用，给外部一个“发现了目标”的钩子
var  hit:Hit
var active:bool = false:
	get:
		if not _legacy_has_trigger:
			return _area.enable
		return _legacy_active
		
	set(value):
		if _legacy_has_trigger:
			_legacy_active = value
		else:
			_area.enable = value

func a():	
	var query := PhysicsShapeQueryParameters2D.new()
	ConvexPolygonShape2D.new()

	query.collision_mask = (1 << 1) | (1 << 2) 

func set_hit_dealer(c:Character) -> void:
	if not hit:
		hit = Hit.new()
	hit.dealer = c
	hit_dealer = c
#public void SetHitDealer(Combatant c)
#{
	#if (!Hit)
	#{
		#Hit = GetComponent<Hit>();
	#}
	#Hit.Dealer = c;
	#if ((bool)c && string.IsNullOrEmpty(Hit.originalSource))
	#{
		#Hit.originalSource = c.name;
	#}
	#hitDealer = c;
	#if ((bool)c)
	#{
		#Faction = c.Faction;
	#}
#}

## one_frame检测
func detect_overlaps_one_frame() -> void:
	begin_overlap_detection()	
	finish_after_one_frame()

## one_frame检测结束		
func finish_after_one_frame() -> void:
	await get_tree().process_frame
	end_overlap_detection()

## 关闭检测
func end_overlap_detection() -> void:
	if active:
		on_deactivated.emit()
		_cached_targets.clear()
		active = false
		
## 开始检测
func begin_overlap_detection() -> void:
	if active:
		print_debug("Area of effect is already active!")
		return	
	#if not _area:
		#_area = get_node("%ShapeCast2D")
	var space := get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()	
	#var results := space.intersect_shape(query, 20)
	_called_on_applied_hit = false
	on_activated.emit()
	active = true
	
	_area.max_results = 20         #最大目标结果20
	_area.collision_mask = 3       #扫描掩码
	_area.force_shapecast_update() #开启扫描 
	if not _area.is_colliding():
		return
	for i in _area.get_collision_count():
		var collision_obj:CollisionObject2D = _area.get_collider(i)
		on_detected(collision_obj)	


func on_detected(collision_obj:CollisionObject2D) -> void:
	if not collision_obj or not active: return
	var target:Node2D = collision_obj.get_parent()
	if _cached_targets.has(target):
		return
	_cached_targets.append(target)
	var hit_result: = Enums.HitResult.Ignored
	var component:Hittable = target.get_node_or_null("Hittable")
	if component and component.has_method("receive_hit"):
		if deal_attached_hit_automatically:
			if hit_dealer:
				hit_result = hit_dealer.DealHit(Hit, component)
			else:
				if hit.source:
					hit.apply(target)
				else:
					hit.no_source_apply(self, self, target)
		if hit_result == Enums.HitResult.PerfectBlocked or hit_result == Enums.HitResult.Ignored:
			on_perfect_blocked_hit.emit()
		elif !call_on_applied_hit_only_once || !_called_on_applied_hit:
			on_applied_hit.emit()
			_called_on_applied_hit = true
