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
