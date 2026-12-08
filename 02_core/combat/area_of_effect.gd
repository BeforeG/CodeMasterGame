extends Node2D
class_name AreaOfEffect

#################################
var is_debug:bool = Global.AreaOfEffect_Debug
##################################

##是否允许命中 Faction.CrystalBeacon
@export var can_hit_beacons:bool = false
##自动造成附加命中
@export var deal_attached_hit_automatically:bool = true
##自动开始检测,是否在 ready 后自动开始检测
@export var start_detecting_automatically:bool = false
## 如果目标是 Player 且最近 1 秒完美格挡过，则跳过
@export var extra_grace_if_perfect_blocked_recently:bool = false
## 自动检测延迟
@export var delay_before_auto_detect:float = 0
## 是否持续命中同一目标
@export var hit_continuously:bool = false
## 命中回调只调一次
@export var call_on_applied_hit_only_once:bool = false
## 按 tick 命中
@export var hit_by_ticks:bool = false
## tick 时长
@export var tick_duration:float = 0
## 命中施加者
@export var hit_dealer:Character          
## 阵营
@export var faction:Enums.Faction = Enums.Faction.Player
## 掩码
@export_flags_2d_physics var collision_layer:int = 0
## 掩码
@export_flags_2d_physics var collision_mask:int = 0
## 最大攻击目标数
@export var max_results:int = 20
## 形状
@export var points:PackedVector2Array
## 指定形状
@export var collision_shape:CollisionShape2D

signal activated              #激活事件 BeginOverlapDetection 成功时
signal deactivated    	      #失活事件 EndOverlapDetection 时
signal perfect_blocked_hit    #完美格挡事件 命中结果为 PerfectBlocked 或 Ignored 时
signal applied_hit            #命中生效事件 （非完美格挡/非忽略）时

var _called_on_applied_hit:bool = false
#var _initial_enable:bool = false

var _cached_targets:HashSet = HashSet.new()      #本次激活内已命中的目标，用于去重
#public Action<IHittable> overlapDetected; 在造成伤害之前调用，给外部一个“发现了目标”的钩子

var convex_shapes:Array[Shape2D] = []
var hit:Hit
var area2D:Area2D
var _active:bool = false
var active:bool:
	get:
		return _active	
	set(value):
		_active = value
		visible = value
		
var debug_shapes:Array[Polygon2D] = []

func _ready() -> void:
	# 凸分解一次，缓存形状，避免每次查询重复分解
	convex_shapes.clear()
	if points.size() > 0:
		var decomposed:Array[PackedVector2Array] = Geometry2D.decompose_polygon_in_convex(points)
		for decompose_points in decomposed:
			var shape := ConvexPolygonShape2D.new()
			shape.points = decompose_points
			convex_shapes.append(shape)
			
			if is_debug:
				var polygon_2D: = Polygon2D.new()
				polygon_2D.polygon = decompose_points
				polygon_2D.color = Color(0.851, 0.0, 0.008, 0.412)
				add_child(polygon_2D)
	elif collision_shape:
		convex_shapes.append(collision_shape.shape)
	if not hit:
		hit = get_parent().get_node_or_null("Hit")
	active = false
	
	if start_detecting_automatically:
		if delay_before_auto_detect > 0:
			await get_tree().create_timer(delay_before_auto_detect).timeout
		begin_overlap_detection.call_deferred()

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
	if is_debug: print("[%s]detect_overlaps_one_frame(%s)" % [hit_dealer.name, active])
	if active:
		return
	_called_on_applied_hit = false
	_cached_targets.clear_all()
	activated.emit()
	active = true
	var space:PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var seen:Dictionary = {}
	for shape in convex_shapes: ##TODO 可以改成先初始化好
		var query: = PhysicsShapeQueryParameters2D.new()
		query.shape = shape
		query.transform = global_transform
		query.collision_mask = collision_mask
		query.collide_with_bodies = true
		query.collide_with_areas = false
		for h in space.intersect_shape(query, max_results):
			if not seen.has(h.collider):
				seen[h.collider] = true
				on_detected(h.collider)			
	end_overlap_detection()

## 开始持续的检测
func begin_overlap_detection() -> void:
	if is_debug: print("[%s]begin_overlap_detection(%s)" % [hit_dealer.name, active])
	if active:
		return
	_called_on_applied_hit = false
	_cached_targets.clear_all()
	activated.emit()
	active = true
	if not area2D:
		area2D = Area2D.new()
		area2D.name = "OverlapArea"
		area2D.monitorable = false        # 自己是检测方，不需要被别人检测
		area2D.collision_layer = 0        # 自己不属于任何层
		area2D.collision_mask = collision_mask

		# 把之前分解好的 shape 全部挂上去（一个 Area2D 可以有多个 CollisionShape2D）
		for shape in convex_shapes:
			var cs := CollisionShape2D.new()
			cs.shape = shape
			cs.debug_color = Color(0.851, 0.0, 0.008, 0.412)
			area2D.add_child(cs)

		# ---- 进出信号：用于缓存 target，进入/退出时能及时响应 ----
		area2D.body_entered.connect(on_detected)
		add_child(area2D)
		
	#area2D.monitoring = true 
	area2D.set_deferred("monitoring", true) 
	#_apply_hit_to_overlapping.call_deferred() 
	
#func _apply_hit_to_overlapping() -> void: ##TODO 是不是也可以改成即时调用
	#print("_apply_hit_to_overlapping")
	#if not is_instance_valid(area2D):
		#return
	## 目标可能是 PhysicsBody2D（CharacterBody2D / RigidBody2D）
	#for body in area2D.get_overlapping_bodies():
		#on_detected(body)
			
## 关闭检测
func end_overlap_detection() -> void:
	if is_debug: print("[%s]end_overlap_detection(%s)" % [hit_dealer.name, active])
	if active:
		deactivated.emit()
		_cached_targets.clear_all()
		active = false
		if area2D:
			area2D.set_deferred("monitoring", false) 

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
				# 如果hit_dealer不为空，由hit_dealer调用deal_hit
				hit_result = hit_dealer.deal_hit(hit, target)
			else:
				# 如果hit_dealer为空，由hit用target的receive_hit
				if hit.source:
					hit_result = hit.apply(target)
				else:
					hit_result = hit.apply(target, self, self)
		if hit_result == Enums.HitResult.PerfectBlocked or hit_result == Enums.HitResult.Ignored:
			perfect_blocked_hit.emit()
		elif not call_on_applied_hit_only_once || not _called_on_applied_hit:
			applied_hit.emit()
			_called_on_applied_hit = true
		if is_debug: print("[%s]on_detected=>hit_result:[%s]" % [target.name, hit_result])
			
			
