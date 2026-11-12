extends Node2D
class_name AreaOfEffect

#################################
var is_debug:bool = Global.AreaOfEffect_Debug
##################################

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
var max_results:int = 20                                     #最大攻击目标数

signal on_activated              #激活事件 BeginOverlapDetection 成功时
signal on_deactivated    	     #失活事件 EndOverlapDetection 时
signal on_perfect_blocked_hit    #完美格挡事件 命中结果为 PerfectBlocked 或 Ignored 时
signal on_applied_hit            #命中生效事件 （非完美格挡/非忽略）时

var _called_on_applied_hit:bool = false
var _initial_enable:bool = false

var _cached_targets:HashSet = HashSet.new()      #本次激活内已命中的目标，用于去重
#public Action<IHittable> overlapDetected; 在造成伤害之前调用，给外部一个“发现了目标”的钩子

# —— 替换 Area2D 的物理属性 ——
var query_collision_mask:int = 1
var convex_shapes:Array[ConvexPolygonShape2D] = []

var hit:Hit
var hit_dealer:Character          #命中施加者

var _active:bool = false
var active:bool:
	get:
		return _active	
	set(value):
		_active = value
		visible = value
		
var debug_shapes:Array[Polygon2D] = []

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
	max_results = data.max_results
	
	query_collision_mask = data.collision_mask

	# 凸分解一次，缓存形状，避免每次查询重复分解
	convex_shapes.clear()
	var decomposed:Array[PackedVector2Array] = Geometry2D.decompose_polygon_in_convex(data.points)
	for points in decomposed:
		var shape := ConvexPolygonShape2D.new()
		shape.points = points
		convex_shapes.append(shape)
		
		if is_debug:
			var polygon_2D: = Polygon2D.new()
			polygon_2D.polygon = points
			polygon_2D.color = Color(0.851, 0.0, 0.008, 0.412)
			add_child(polygon_2D)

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
	#await get_tree().process_frame
	end_overlap_detection()

## 关闭检测
func end_overlap_detection() -> void:
	if is_debug: print("end_overlap_detection()")
	if _active:
		on_deactivated.emit()
		_cached_targets.clear_all()
		active = false
		
		
## 开始检测 TODO 需要修改成持续的
func begin_overlap_detection() -> void:
	if is_debug: print("begin_overlap_detection()")
	if _active:
		return
	_called_on_applied_hit = false
	_cached_targets.clear_all()
	on_activated.emit()
	active = true
	
	var space:PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var seen:Dictionary = {}
	for shape in convex_shapes:
		var query: = PhysicsShapeQueryParameters2D.new()
		query.shape = shape
		query.transform = global_transform
		query.collision_mask = query_collision_mask
		query.collide_with_bodies = true
		query.collide_with_areas = false
		var hits := space.intersect_shape(query, max_results)
		for h in hits:
			if not seen.has(h.collider):
				seen[h.collider] = true
				on_detected(h.collider)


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
