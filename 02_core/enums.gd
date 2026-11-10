class_name Enums
extends RefCounted #RefCounted 开销最小

#对话框数据中speaker类型
enum Speaker { NPC, PLAYER }

#技能类型
enum SkillType {Attack, Spell}

#ActionList中任务是顺序还是并行
enum ActionsExecutionMode {Sequence, Parallel}

## ActionTask中的任务状态	
enum Status {
	Failure,   #失败
	Success,   #成功
	Running,   #运行中
	Resting,   #未启动
	Error,
	Optional   #可选
}

## 攻击类型
enum HitType {
	Once = 0,                  #单帧检测
	Continuous = 1,            #持续检测
	ContinuousDontAutoEnd = 2, #持续检测同时不自动关闭
	ManualEnd = 3              #手动关闭
}

## 击中结果        
#Success 成功, Parried 被格挡, Blocked 格挡, PerfectBlocked 完美格挡, Ignored 忽略            
enum HitResult {
	Success = 0,
	Parried = 1,
	Blocked = 2,
	PerfectBlocked = 3,
	Ignored = 4
}
## 阵营
enum Faction {
	Player = 0,
	Enemy = 1,
	Neutral = 2,
	Hazards = 3,
	Destructibles = 4,
	CrystalBeacon = 5
}
## 伤害来源
enum HitSourceType {
	Default = 0,        # 默认（普通伤害来源）
	## 无视格挡/穿透格挡
	BypassBlock = 1,    
	Hazard = 4          # 环境伤害（陷阱、地刺、熔岩这类 hazard 伤害源）
}

## 击退类型
enum KnockbackType {
	Default = 0,        #默认击退
	Light = 1,          #轻击退
	Uppercut = 2,       #上挑击飞
	BringDown = 3,      #坠击下压 / 砸落（空中强制落地）
	Parry = 4           #弹反击退
}

## 击晕类型
enum StunType {
	Default = 0,        #默认
	Heavy = 1           #重晕
}

## 条件检测类型
enum ConditionsCheckMode {
	AllTrueRequired,
	AnyTrueSuffice
}

## 比较方式 
enum CompareMethod {
	## 等于
	EQUAL_TO, 
	## 不等于                
	NOT_EQUAL_TO,
	## 大于           
	GREATER_THAN,
	## 小于             
	LESS_THAN, 
	## 大于等于              
	GREATER_THAN_OR_EQUAL,
	## 小于等于    
	LESS_THAN_OR_EQUAL,
}

## 属性归属
enum PropertyOwner {
	Agent,
	State
}
