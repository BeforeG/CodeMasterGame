extends EffectBase
class_name GenericEffect

signal effect_play
signal effect_stop

@export var flip_to_hit_direction:bool
@export var multiply_particles_by_hit_damage:bool
@export var unparent_on_play:bool
@export var delay:float
@export var play_on_ready:bool 
@export var auto_disable:bool 
@export var auto_destroy:bool 
@export var auto_destroy_in:float = 3.0
@export var agent:Character

var _particle_system:GPUParticles2D
var process_material:ParticleProcessMaterial
#var _cached_particle_speed:float = 1.0
var _cached_initial_velocity_min:float
var _cached_initial_velocity_max:float

func _ready() -> void:
	if flip_to_hit_direction or multiply_particles_by_hit_damage:
		if not agent: 
			var p1 = get_parent()
			if p1:
				var p2 = p1.get_parent()
				if p2:
					agent = p2 as Character
				if not agent:
					var p3 = p2.get_parent()
					if p3:
						agent = p3 as Character
		
		# 如果没有手动指定粒子系统，则尝试获取
		if not _particle_system:
			_particle_system = get_node_or_null("GPUParticles2D") as GPUParticles2D
			if not _particle_system:
				# 也可以尝试遍历子节点查找
				for child in get_children():
					if child is GPUParticles2D:
						_particle_system = child
						break
		
		if _particle_system:
			process_material = _particle_system.process_material as ParticleProcessMaterial
			_cached_initial_velocity_min = process_material.initial_velocity_min
			_cached_initial_velocity_max = process_material.initial_velocity_max
	if play_on_ready:
		play()
		
func on_play() -> void:
	
	# 对应 base.gameObject.activeSelf 判断
	if not visible: # 或者 if not is_visible_in_tree():
		if auto_disable:
			visible = true
			# 如果禁用了处理逻辑，这里需要恢复
			process_mode = Node.PROCESS_MODE_INHERIT 
		elif not instantiable:
			return

	if unparent_on_play:
		# 将其挂载到当前场景根节点，防止原父节点被销毁时特效一起消失
		reparent(get_tree().current_scene)

	if delay > 0.0:
		_wait_before_play()
	else:
		_do_play()


func _wait_before_play() -> void:
	await get_tree().create_timer(delay).timeout
	if is_instance_valid(self): # 防止在等待期间特效被销毁
		_do_play()
		
func _auto_destroy_or_disable() -> void:
	await get_tree().create_timer(auto_destroy_in).timeout
	if not is_instance_valid(self): return
	
	if auto_disable:
		visible = false
		process_mode = Node.PROCESS_MODE_DISABLED
	elif auto_destroy:
		queue_free()
		
func _do_play() -> void:
	
	if _from_hit:
		_do_play_with_hit()
		return
		
	if agent:
		var last_hit:Hit = agent.last_hit_received
		var facing_dir:int = agent.facing_direction
		var new_x:int = last_hit.dealer.facing_direction if (last_hit and last_hit.dealer) else (last_hit.x_direction * facing_dir)
		direction.x = new_x

	if flip_to_hit_direction:
		var new_scale_x:float = 1.0 if direction.x >= 0 else -1.0
		scale.x = abs(scale.x) * new_scale_x

	if multiply_particles_by_hit_damage and _particle_system and agent:
		var damage:float = agent.last_hit_received.damage if agent.last_hit_received else 1
		var b:float = (sqrt(float(damage)) / 2.0) if agent.last_hit_received else 1.0

		process_material.initial_velocity_min = max(1.0, b) * _cached_initial_velocity_min
		process_material.initial_velocity_max = max(1.0, b) * _cached_initial_velocity_max
		#_particle_system.speed_scale = _cached_particle_speed * max(1.0, b)

	if up_direction != Vector2.ZERO:
		rotation = up_direction.angle() - PI / 2.0
	#print(name," ",agent," _do_play()")
	effect_play.emit()
	
	if auto_destroy or auto_disable:
		_auto_destroy_or_disable()


func _do_play_with_hit() -> void:
	if flip_to_hit_direction:
		var new_scale_x:float = 1.0 if direction.x >= 0 else -1.0
		scale.x = abs(scale.x) * new_scale_x
		
	if multiply_particles_by_hit_damage and _particle_system:
		process_material.initial_velocity_min = max(1.0, multiplier) * _cached_initial_velocity_min
		process_material.initial_velocity_max = max(1.0, multiplier) * _cached_initial_velocity_max
		#_particle_system.speed_scale = _cached_particle_speed * max(1.0, multiplier)
		
	effect_play.emit()

func on_stop() -> void:
	effect_stop.emit()
