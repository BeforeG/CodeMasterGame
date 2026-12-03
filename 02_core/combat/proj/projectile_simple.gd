extends ProjectileBase
class_name ProjectileSimple
## 加速度
var acceleration:float 
## 最大速度
var max_velocity:float
## 是否开启Y轴抖动
var wobble_y:bool
## Y轴抖动振幅
var wobble_y_amplitude:float
## Y轴抖动速率/频率
var wobble_y_speed:float
## 内部计时器
var _timer:float


func move(delta:float) -> void:
	_timer += delta
	#_timer += Time.deltaTime;
	#Vector2 vector = base.Velocity + acceleration * Mathf.Sign(base.transform.localScale.x) * Time.deltaTime * base.LocalForwardVector;
	#base.Velocity = Vector2.ClampMagnitude(vector, maxVelocity);
	#base.Body.transform.position = base.Body.transform.position.PlusY(wobbleY ? (Mathf.Cos(_timer * wobbleYSpeed) * wobbleYAmplitude) : 0f);
