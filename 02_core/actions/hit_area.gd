extends ActionTask
class_name HitArea

var area_of_effect:AreaOfEffect
var type:Enums.HitType

func set_data(_agent:Character, _data:ActionTaskData) -> void:
	super(_agent, _data)
	type = action_data.type
	if agent.skills:
		var skill_node:Node2D = agent.skills.get_node_or_null(action_data.skill_id)
		if skill_node:
			area_of_effect = skill_node.get_node_or_null("AreaOfEffect")
func on_execute() -> void:
	super()
	match type:
		Enums.HitType.Continuous, Enums.HitType.ContinuousDontAutoEnd:
			if not area_of_effect.active:
				area_of_effect.begin_overlap_detection()
		Enums.HitType.Once:
			area_of_effect.detect_overlaps_one_frame();
			end_action(Enums.Status.Success)
		Enums.HitType.ManualEnd:
			area_of_effect.end_overlap_detection();
			end_action(Enums.Status.Success)
			
func on_stop() -> void:
	super()
	if type == Enums.HitType.Continuous:
		area_of_effect.end_overlap_detection();
