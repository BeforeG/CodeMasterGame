extends Character
class_name Enemy

@export var idle_time:float = 1.0

@onready var wall_ray_cast: RayCast2D = %WallRayCast
@onready var ground_ray_cast: RayCast2D = %GroundRayCast
@onready var target_ray_cast: RayCast2D = %TargetRayCast

var wall_detected: = false         #墙体检测
var ground_detected: = false       #地面边缘检测

var target:Object = null                  #攻击目标引用对象
var target_name:StringName = &"Player"    #用来判断目标实体对象

@export var battle_move_speed:float = 100      #追击时移动速度
@export var attack_distance:float = 50         #距离目标多远开始攻击
@export var battle_time_duration:float = 5     #攻击状态保持的持续时间，每次攻击后会刷新重新计时
@export var min_retret_distance:float = 30     #最小后撤距离防止重叠攻击不到
@export var retret_velocity:Vector2 = Vector2(80,50) #后撤速度向量

@export var stunned_duration:float = 0.5                #击晕时间
@export var stunned_velocity:Vector2 = Vector2(50,300) #击晕速度向量
var can_be_stunned:bool = false   #可以被击晕

var faction:Enums.Faction = Enums.Faction.Enemy

const ATTACK_DATA_LIST := [
	preload("uid://bt3cds2ixxm3e"),#ATTACK_1
	preload("uid://f5wlrmrqwf81"), #ATTACK_2
	preload("uid://bpnyo0ejqwif2"),#SPIN
]                     

func _ready() -> void:
	super()
	center = %Center
	direction = 1 if randi() % 10 > 5 else -1
	
	for attack_data in ATTACK_DATA_LIST:
		var state := EnemyCombatState.new()
		state.setup(attack_data)   #装载技能数据
		state_machine.register(&"Attack/" + attack_data.id, state, self)

func _physics_process(delta: float) -> void:
	super(delta)
	
#目标检测	
func target_detected() -> bool:	
	#get_collider()返回射线相交的第一个物体 ## TODO 这里用名称做校验，不确定有没有更好的方案
	return target_ray_cast.is_colliding() && target_ray_cast.get_collider().name == target_name

#如果检测到目标返回目标对象	
func get_target_reference() -> Object:
	if target == null && target_detected():
		target = target_ray_cast.get_collider() as Player	
	return target	
	
#可以被反击的窗口控制
func enable_counter_window(enable:bool) -> void:
	can_be_stunned = enable
	label.text = "1" if can_be_stunned else "0"

#override
func _collision_detection() -> void:
	wall_detected = wall_ray_cast.is_colliding()
	ground_detected = ground_ray_cast.is_colliding()
	
#override	
func _update_facing_direction() ->void:
	if signf(velocity.x) != 0:
		if(velocity.x > 0 && facing_direction < 0) || (velocity.x < 0 && facing_direction > 0):
			_sprite.scale.x *= -1
			facing_direction *= -1
			wall_ray_cast.target_position.x *= -1
			ground_ray_cast.position.x *= -1
			target_ray_cast.target_position.x *= -1
			#hit_box.scale.x *= -1
			
