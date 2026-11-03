extends Resource
class_name SkillData

var id:int = 0                                 #技能 ID         
var display_name:StringName = &""              #技能显示名称
var description:String = ""                    #技能说明文本
var icon:Texture2D = null                      #技能菜单、HUD 中显示的图标




#技能 ID	ID	技能唯一标识，通常使用 GameObject 名称。
#技能显示名称	localizedDisplayName	技能菜单中显示的本地化名称。
#技能描述	localizedDescription	技能说明文本。
#技能图标	icon	技能菜单、HUD 中显示的图标。
#技能演示视频	demonstrationVideo	技能菜单中播放的演示视频。
#是否为法术	spell	区分普通动作、武器攻击和法术技能。
#是否已解锁	allocated	玩家当前是否已经获得该技能。
#是否可在存档点学习	canLearnAtCheckpoint	控制技能是否能在 Checkpoint 学习。
#是否为基础动作	viewableBasicMove	是否作为基础移动/基础动作显示。
#武器 ID	weaponId	技能属于哪种武器或攻击体系。
#Fury 模式效果	furyModeEffect	Fury/狂暴模式下关联的效果。
#金币价格	price	学习技能需要的普通货币数量。
#技能点价格	priceSkillPoints	学习技能需要消耗的技能点数量。
#前置技能	prerequisites	学习当前技能前必须先解锁的技能。
#排序优先级	sortPriority	技能树或菜单中的排序位置。
#解锁条件 1	condition	技能菜单中的第一条解锁条件文本。
#解锁条件 2	condition2	技能菜单中的第二条解锁条件文本。
