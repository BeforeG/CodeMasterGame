class_name Enums
extends RefCounted #RefCounted 开销最小

#对话框数据中speaker类型
enum Speaker { NPC, PLAYER }

#技能类型
enum SkillType {Attack, Spell}

#ActionList中任务是顺序还是并行
enum ActionsExecutionMode{Sequence, Parallel}

#ActionTask中的任务状态
#Optional   可选
#Resting	未启动
#Running	运行中
#Failure	失败
#Success	成功
enum Status{Optional, Resting, Running, Failure, Success}
