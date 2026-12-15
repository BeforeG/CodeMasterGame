extends Resource
class_name Screenshake
## 持续时间
@export_range(0, 30.0, 0.01) var duration:float
## 强度倍率：0~15，步进0.1
@export_range(0, 15.0, 0.01) var intensity_multiplier:float
## 频率倍率：0~60，步进0.1（越高抖动越快）
@export_range(0, 60.0, 0.01) var frequency_multiplier:float
## 强度曲线
@export var intensity_curve:Curve
## 频率曲线
@export var frequency_curve:Curve
