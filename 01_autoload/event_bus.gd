extends Node

## 对话开始信号
@warning_ignore("UNUSED_SIGNAL")
signal dialog_start(player: Node2D, npc: Node2D)
## 对话结束信号
@warning_ignore("UNUSED_SIGNAL")

signal dialog_end
## enemy被眩晕信号
@warning_ignore("UNUSED_SIGNAL")
signal enemy_stunned(character:Character)
## enemy被眩晕信号
@warning_ignore("UNUSED_SIGNAL")
signal player_perfect_blocked

## 摄像机激活信号
@warning_ignore("UNUSED_SIGNAL")
signal camera_activated(camera:Camera2D)
## 敌人死亡信号
@warning_ignore("UNUSED_SIGNAL")
signal enemy_died

## 玩家攻击信号
@warning_ignore("UNUSED_SIGNAL")
signal player_used_attack_event
## 玩家攻击信号
@warning_ignore("UNUSED_SIGNAL")
signal player_died
## 场景加载信号
@warning_ignore("UNUSED_SIGNAL")
signal scene_loaded


## player进入交互点范围
@warning_ignore("UNUSED_SIGNAL")
signal interactable_in_range_event(interactable:Interactable)
## player离开交互点范围
@warning_ignore("UNUSED_SIGNAL")
signal interactable_out_of_range_event(interactable:Interactable)
## 交互点菜单提交
@warning_ignore("UNUSED_SIGNAL")
signal menu_interaction_submit_event(interactable:Interactable)
## 交互点菜单取消
@warning_ignore("UNUSED_SIGNAL")
signal menu_interaction_cancel_event(interactable:Interactable)
## 交互点关闭
@warning_ignore("UNUSED_SIGNAL")
signal interaction_stopped_event(interactable:Interactable)
