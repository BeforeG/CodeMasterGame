extends ConditionTask
class_name ConsumeReleasedIfPressed

@export var axis: StringName = &""
@export var modifier: VirtualAxis.VerticalModifier = VirtualAxis.VerticalModifier.NONE
@export var mode: VirtualAxis.Mode = VirtualAxis.Mode.PRESS
@export var consume: bool = true

func on_check() -> bool:
	if not super(): return false
	return InputProvider.consume_released_if_pressed(
		axis,
		modifier,
		mode,
		consume)
		

 
