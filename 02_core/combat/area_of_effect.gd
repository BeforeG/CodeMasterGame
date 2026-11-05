extends Node2D
class_name AreaOfEffect

var _called_on_applied_hit:bool = false
var callOnAppliedHitOnlyOnce:bool = false
var _calledOnAppliedHit:bool = false

signal on_activated      #组件被激活信号
signal on_deactivated    #组件检测完毕信号
signal on_perfect_blocked_hit #完美格挡
signal on_applied_hit         #伤害应用

var active:bool = false           #组件是否被激活
var hit_by_ticks:bool = true 
var _cached_targets:Array[Node2D] = [] #被击中的目标
var hit_dealer:Character 

var hit:Hit

var deal_attached_hit_automatically:bool = true

@onready var _area: ShapeCast2D = %ShapeCast2D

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
	if not _area:
		_area = get_node("%ShapeCast2D")
		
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
		elif !callOnAppliedHitOnlyOnce || !_calledOnAppliedHit:
			on_applied_hit.emit()
			_called_on_applied_hit = true
