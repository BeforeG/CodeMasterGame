class_name Enums
extends RefCounted #RefCounted 开销最小

#对话框数据中speaker类型
enum Speaker { NPC, PLAYER }

#技能类型
enum SkillType {Attack, Spell}

## 攻击类型
enum HitType {
	Once = 0,                  #单帧检测
	Continuous = 1,            #持续检测
	ContinuousDontAutoEnd = 2, #持续检测同时不自动关闭
	ManualEnd = 3              #手动关闭
}

## 击中结果                  
enum HitResult {
	## 成功
	Success = 0,
	## 被弹反
	Parried = 1,
	## 被格挡
	Blocked = 2,
	## 被完美格挡
	PerfectBlocked = 3,
	## 忽略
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
	## 默认击退
	Default = 0,        
	## 轻击退
	Light = 1,          
	## 上挑击飞
	Uppercut = 2,       
	## 坠击下压 / 砸落（空中强制落地）
	BringDown = 3,
	## 弹反击退      
	Parry = 4           
}

## 击晕类型
enum StunType {
	Default = 0,        #默认
	Heavy = 1           #重晕
}

## 玩家状态组
enum PlayerStateGroup
{
	Grounded = 0,
	Aerial = 1,
	Jumping = 2,
	Action = 3,
	Priority = 4
}
