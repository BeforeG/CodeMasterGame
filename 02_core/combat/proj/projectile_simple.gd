extends ProjectileBase
class_name ProjectileSimple
## 加速度
@export var acceleration:float 
## 最大速度
@export var max_velocity:float
## 是否开启Y轴抖动
@export var wobble_y:bool
## Y轴抖动振幅
@export var wobble_y_amplitude:float
## Y轴抖动速率/频率
@export var wobble_y_speed:float
## 内部计时器
var _timer:float


func move(delta:float) -> void:
	#print("target_object:%s _target_point:%s _diff:%s direction_to_target:%s" % [target_object, _target_point, _diff, direction_to_target])
	_timer += delta
	var vector:Vector2 = velocity + acceleration * sign(-1) * _timer * local_forward_vector 
	velocity = vector.limit_length(max_velocity) #NOTE 限制向量长度函数
	position.y += cos(_timer * wobble_y_speed) * wobble_y_amplitude if wobble_y else 0.0
	#if vector.length() > 0:
		#print(velocity, position)
		
		
	#_timer += Time.deltaTime;
	#Vector2 vector = base.Velocity + acceleration * Mathf.Sign(base.transform.localScale.x) * Time.deltaTime * base.LocalForwardVector;
	#base.Velocity = Vector2.ClampMagnitude(vector, maxVelocity);
	#base.Body.transform.position = base.Body.transform.position.PlusY(wobbleY ? (Mathf.Cos(_timer * wobbleYSpeed) * wobbleYAmplitude) : 0f);
