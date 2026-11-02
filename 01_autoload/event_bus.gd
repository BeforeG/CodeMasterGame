extends Node


# 对话开始
@warning_ignore("UNUSED_SIGNAL")
signal dialog_start(player: Node2D, npc: Node2D)

# 对话结束
@warning_ignore("UNUSED_SIGNAL")
signal dialog_end

#触发攀爬区域信号
@warning_ignore("UNUSED_SIGNAL")
signal climb_area_entered(climb_area:ClimbArea)
