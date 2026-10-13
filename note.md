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
9、walljump 人物又挂墙了 好像是从下面滑下来 切换到run状态了 
11、现在起身直接按方向键 会晃一帧
12  animationtree里面用不了  block_pressed and velocity.x == 0 and is_on_floor()
and SkillSystem.can_use(&"Block") 

10.13
1、是不是墙上起跳也可以做成技能，用动画控制速度，然后去掉player中的控制标志 can_wall_jump  = value
