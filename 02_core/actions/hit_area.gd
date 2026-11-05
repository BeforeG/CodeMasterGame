extends ActionTask
class_name HitArea

var area_of_effect:AreaOfEffect
var type:Enums.HitType

func set_data(_data:ActionTaskData) -> void:
	super(_data)
	type = action_data.type

func on_execute() -> void:
	super()
	match type:
		Enums.HitType.Continuous, Enums.HitType.ContinuousDontAutoEnd:
			if not area_of_effect.active:
				area_of_effect.BeginOverlapDetection()
		Enums.HitType.Once:
			area_of_effect.DetectOverlapsOneFrame();
			end_action(Enums.Status.Success)
		Enums.HitType.ManualEnd:
			area_of_effect.EndOverlapDetection();
			end_action(Enums.Status.Success)
			
func on_stop() -> void:
	if type == Enums.HitType.Continuous:
		area_of_effect.EndOverlapDetection();
