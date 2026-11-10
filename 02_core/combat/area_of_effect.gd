extends Area2D
class_name AreaOfEffect

var can_hit_beacons:bool = false                             #是否允许命中 Faction.CrystalBeacon
var deal_attached_hit_automatically:bool = true              #自动造成附加命中
var start_detecting_automatically:bool = false               #自动开始检测,是否在 Awake 后自动开始检测
var extra_grace_if_perfect_blocked_recently:bool = false     #如果目标是 Fjor 且最近 1 秒完美格挡过，则跳过
var delay_before_auto_detect:float = 0                       #自动检测延迟
var hit_continuously:bool = false                            #是否持续命中同一目标
var call_on_applied_hit_only_once:bool = false               #命中回调只调一次
var hit_by_ticks:bool = false                                #按 tick 命中
var tick_duration:float = 0                                  #tick 时长
var faction:Enums.Faction = Enums.Faction.Player             #阵营

signal on_activated              #激活事件 BeginOverlapDetection 成功时
signal on_deactivated    	     #失活事件 EndOverlapDetection 时
signal on_perfect_blocked_hit    #完美格挡事件 命中结果为 PerfectBlocked 或 Ignored 时
signal on_applied_hit            #命中生效事件 （非完美格挡/非忽略）时

var _called_on_applied_hit:bool = false
var _initial_enable:bool = false

var _cached_targets:HashSet = HashSet.new()      #本次激活内已命中的目标，用于去重
#private ContactFilter2D _contactFilter;
var _legacy_has_trigger:bool = false
var _legacy_active:bool = false
#public Action<IHittable> overlapDetected; 在造成伤害之前调用，给外部一个“发现了目标”的钩子

var collsion_polygon:CollisionPolygon2D

var hit:Hit
var hit_dealer:Character          #命中施加者
var active:bool = false:
	get:
		if not _legacy_has_trigger:
			return monitoring
		return _legacy_active
		
	set(value):
		if _legacy_has_trigger:
			_legacy_active = value
		else:
			monitoring = value
			visible = value

func set_data(data:AreaOfEffectData) -> void:
	can_hit_beacons = data.can_hit_beacons
	deal_attached_hit_automatically = data.deal_attached_hit_automatically
	start_detecting_automatically = data.start_detecting_automatically
	extra_grace_if_perfect_blocked_recently = data.extra_grace_if_perfect_blocked_recently
	delay_before_auto_detect = data.delay_before_auto_detect
	hit_continuously = data.hit_continuously
	call_on_applied_hit_only_once = data.call_on_applied_hit_only_once
	hit_by_ticks = data.hit_by_ticks
	tick_duration = data.tick_duration
	faction = data.faction
	
	if not collsion_polygon:
		collsion_polygon = CollisionPolygon2D.new()
		collsion_polygon.build_mode = CollisionPolygon2D.BUILD_SOLIDS
		collsion_polygon.polygon = data.points
		add_child(collsion_polygon)
				
	collision_layer = 0
	collision_mask = data.collision_mask
	
	if not hit:
		hit = get_parent().get_node_or_null("Hit")
		
	active = false
	
## 设置伤害源
func set_hit_dealer(c:Character) -> void:
	if not hit:
		hit = get_parent().get_node_or_null("Hit")
	hit.dealer = c
	if c and hit.original_source:
		hit.original_source = c.name
	hit_dealer = c
	if c:faction = c.faction
		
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
		_cached_targets.clear_all()
		active = false
		
## 开始检测
func begin_overlap_detection() -> void:
	if active:
		print_debug("Area of effect is already active!")
		return
	_called_on_applied_hit = false
	on_activated.emit()
	active = true
	await get_tree().physics_frame
	if not has_overlapping_bodies():
		return
	for target in get_overlapping_bodies():
		on_detected(target)	

func on_detected(target:Node2D) -> void:
	if not target or not active: return
	var hit_result: = Enums.HitResult.Ignored
	if target.has_method("receive_hit") and target.faction != faction  \
	   and (target.faction != Enums.Faction.CrystalBeacon or can_hit_beacons) \
	   and (hit_continuously or _cached_targets.add(target)) \
	   and (not extra_grace_if_perfect_blocked_recently  \
		or not target is Player \
		or not target.last_perfect_block_timer < 1.0):
		if deal_attached_hit_automatically:
			if hit_dealer:
				hit_result = hit_dealer.deal_hit(hit, target)
			else:
				if hit.source:
					hit_result = hit.apply(target)
				else:
					hit_result = hit.apply(target, self, self)
		if hit_result == Enums.HitResult.PerfectBlocked or hit_result == Enums.HitResult.Ignored:
			on_perfect_blocked_hit.emit()
		elif not call_on_applied_hit_only_once || not _called_on_applied_hit:
			on_applied_hit.emit()
			_called_on_applied_hit = true
		#print("on_detected=>",target.name, " hit_result:",hit_result)
			
			
class HashSet:
	var _dict: Dictionary = {}
	
	func add(obj: Object) -> bool:
		var is_new := not _dict.has(obj)
		_dict[obj] = true
		return is_new

	func has(obj: Object) -> bool:
		return _dict.has(obj)

	func erase(obj: Object) -> void:
		_dict.erase(obj)

	func size() -> int:
		return _dict.size()

	func get_all() -> Array:
		return _dict.keys()
		
	func clear_all() -> void:
		_dict.clear()
