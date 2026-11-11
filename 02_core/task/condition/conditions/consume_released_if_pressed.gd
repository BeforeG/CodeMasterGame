extends ConditionTask
class_name ConsumeReleasedIfPressed

#var axis: StringName = Axis.PRIMARY_ATTACK
#var modifier: VirtualAxis.VerticalModifier = VirtualAxis.VerticalModifier.NONE
#var mode: VirtualAxis.Mode = VirtualAxis.Mode.PRESS
#var consume: bool = true
#
#func on_check() -> bool:
	#if not super(): return false
	#return InputProvider.consume_released_if_pressed(
		#Axis.PRIMARY_ATTACK,
		#VirtualAxis.VerticalModifier.NONE,
		#VirtualAxis.Mode.PRESS,
		#true)
 
