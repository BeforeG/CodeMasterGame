extends Character
class_name Enemy

@export var max_hp: = 100
@export var idle_time:float = 2.0

@onready var hurt_box: HurtBox = $HurtBoxComponent
@onready var health_component: HealthComponent = $HealthComponent

@onready var wall_ray_cast: RayCast2D = %WallRayCast
@onready var ground_ray_cast: RayCast2D = %GroundRayCast
@onready var target_ray_cast: RayCast2D = %TargetRayCast

var wall_detected: = false         #墙体检测
var ground_detected: = false       #地面边缘检测

var target:Object = null                  #攻击目标引用对象

@export var battle_move_speed:float = 100      #追击时移动速度
@export var attack_distance:float = 50         #距离目标多远开始攻击
@export var battle_time_duration:float = 5     #攻击状态保持的持续时间，每次攻击后会刷新重新计时
@export var min_retret_distance:float = 50      #最小后撤距离防止重叠攻击不到
@export var retret_velocity:Vector2 = Vector2(20,10) #后撤速度向量

func _ready() -> void:
	super()
	health_component.init_health(max_hp)

	hurt_box.take_damaged.connect(health_component.take_damaged)
	# 这里受伤是不是应该先通知health，根据health的情况再调用本类的take_damage????
	# hurt_box.take_damaged.connect(on_take_damaged) 先注释掉
	health_component.unit_damaged.connect(_on_take_damaged)
	health_component.unit_die.connect(_on_die)
	
	direction = 1 if randi() % 10 > 5 else -1

func _physics_process(delta: float) -> void:
	raycast_collision_detection() ## TODO先做检测再调用super 但是这里可以在基类设置一个空方法
	super(delta)

# 受伤 
func _on_take_damaged(_hit_box:HitBox) -> void:
	state_machine.change_state(&"HurtState")
	
	
# 死亡  生命组件中的信号连接函数
func _on_die() -> void:
	state_machine.change_state(&"DieState")
	
#射线检测
func raycast_collision_detection() -> void:
	wall_detected = wall_ray_cast.is_colliding()
	ground_detected = ground_ray_cast.is_colliding()
	
func target_detection() -> bool:	
	#get_collider()返回射线相交的第一个物体
	return target_ray_cast.is_colliding() && target_ray_cast.get_collider().name == "Player"
	
func get_target_reference() -> Object:
	if target_detection():
		target = target_ray_cast.get_collider() as Player
	else:
		target = null	
	return target	
	
#override	
func _update_facing_direction() ->void:
	if signf(velocity.x) != 0:
		if(velocity.x > 0 && facing_direction < 0) || (velocity.x < 0 && facing_direction > 0):
			_sprite.scale.x *= -1
			facing_direction *= -1
			wall_ray_cast.target_position.x *= -1
			ground_ray_cast.position.x *= -1
			target_ray_cast.target_position.x *= -1
			
