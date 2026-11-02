10.12
1、（完成）需要新增一个技能 接在上挑攻击后面 作为连击技 - 已经调整了原来的技能，在jump动画加了控制位
2、(完成) 修正落地动画   
4、(完成)下墙后的人物朝向不对，可能跟新的下蹲状态有关
BaseState 把 name 改成 id 了，var id:StringName ，状态机 里面pre_state_name 找不到了
5、(完成) 加个后跳 和 冲刺 后续技能重新设计
6、(完成) 有时间修一下所有sprite的锚点
8、(完成)蹲 -》 跑 人物有bug 滑步 下蹲好容易出BUG 
10、（完成）尝试把下蹲起身动作拆出来 跟land一样处理
3、(完成)做格挡动画 无限时长的都做成一个新状态，有限时长或者技能（可以通过动画帧总长控制时长，都做成数据加载状态）
格挡有时长
7、(完成)技能管理器

12  （完成）animationtree里面用不了  block_pressed and velocity.x == 0 and is_on_floor()
and SkillSystem.can_use(&"Block") 

增加了一个桥接类 ，挂载animationTree之前
extends Node
class_name AnimationTreeBridge

@export var animation_tree: AnimationTree

func _physics_process(_delta: float) -> void:
	animation_tree.set("parameters/conditions/can_block", SkillSystem.can_use(&"Block"))
	
9、walljump 人物又挂墙了 好像是从下面滑下来 切换到run状态了 
11、现在起身直接按方向键 会晃一帧 可能是动画先近来了，但是状态机不同步先进去idle在run，没有转身	


10.13
1、是不是墙上起跳也可以做成技能，用动画控制速度，然后去掉player中的控制标志 can_wall_jump  = value
2、 PlayerCombatState 有时间补一个全技能超时退出，防止卡动画  #TODO 防止技能动画能正确设置状态退出
3、格挡是不是做成继承 PlayerCombatState 的子状态 ，里面的状态比较复杂
4、D:\==素材==\00巨神的遗址\NewPlayer\Sprites\Addon2\ChargedAtks
ChargedHeavyAtk 充能攻击 里面的动作都很COOOOOOL
5、落地滑脚
6、D:\==素材==\00巨神的遗址\UI\Battle_UI_New  UI界面目录

10.14 
JumpLoop

10.15
===================================================================
Sprite 播放顺序
起跳与进入下落 — ANIM_PlayerJumpReworked.anim
SPR_Plr_JumpRework_1 → _2 → _3 → SPR_Plr_FallBeginRework_0 → _1 → _2 → _3 → _4 → _5 → _6 → _7 → _8
采样率 19 fps，非循环；FallBeginRework_8 还在约 1.474 秒处重复作为保持帧，不是新 Sprite。

空中下落 — ANIM_PlayerFallReworked.anim
SPR_Plr_FallRework_0 → _1 → _2 → _3，20 fps 循环，直到落地。

普通落地 — ANIM_PlayerLandReworked.anim
SPR_Plr_LandRework_0 → _1 → _2 → _3 → _4 → _5，20 fps，非循环。较高或较重的落地可能走其他落地状态。

状态和条件能在场景中的玩家状态机序列化数据里核对：CatacombsPostStatue.unity。其中，无水平输入的跳跃分支进入 PlayerJumpReworked；该动画自身已经包含 FallBeginRework_0–8，所以普通原地跳不需要再额外插入 ANIM_PlayerFallBeginReworked。之后进入循环下落，落地时走普通重制落地状态。动画状态调用 PlayClip 的逻辑见 AnimationState.cs。

旧的 ANIM_PlayerJump.anim 则是 SPR_PlayerJumpBegin_0 加 SPR_PlayerJumpLoop_0/_1 交替；它对应状态机里的另一条状态路径，不是上述普通站立跳跃入口。
========================================================================
11.2
1、土狼时间在fall状态没生效
