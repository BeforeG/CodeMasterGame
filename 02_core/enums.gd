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
enum Status{
	Failure,
	Success,
	Running,
	Resting,
	Error,
	Optional
}

#攻击类型
#类型	                OnExecute()	是否立即结束动作	OnStop() 自动关闭
#Once	                单帧检测	     是	             不需要
#Continuous	            开始持续检测	 否	             是
#ContinuousDontAutoEnd	开始持续检测	 否	             否
#ManualEnd	            关闭检测	     是	             不需要
enum HitType{
	Once = 0,
	Continuous = 1,
	ContinuousDontAutoEnd = 2,
	ManualEnd = 3
}

#击中结果        
#Success 成功, Parried 被格挡, Blocked 格挡, PerfectBlocked 完美格挡, Ignored 忽略            
enum HitResult	{
	Success = 0,
	Parried = 1,
	Blocked = 2,
	PerfectBlocked = 3,
	Ignored = 4
}

#阵营
enum Faction{
	Player = 0,
	Enemy = 1,
	Neutral = 2,
	Hazards = 3,
	Destructibles = 4,
	CrystalBeacon = 5
}
