extends Node

const State_Debug:bool = true
const Action_Debug:bool = false
const Condition_Debug:bool = false
const AreaOfEffect_Debug:bool = false

## 预加载res://02_core/task/action/actions/
#const Actions:Dictionary = {
	#"StopForces":preload("uid://cxcf4knttwosh"),
	#"PlayerCatchupMelee":preload("uid://c2a3p7pyg8fio"),
	#"HitArea":preload("uid://cfj7oa05j32c3"),
	#"AnticipateBlock":preload("uid://b7qws0w7ix6na"),
	#"PlayerDirInputPush":preload("uid://ba1tu6bct0v3l"),
	#"ModifyCharacterShadow":preload("uid://dv4v7nhdfnldk"),
	#"PlayerMove":preload("uid://ddbgtbapc73mc"),
	#"CharacterDampGravity":preload("uid://c5fhq0mf1w1a"),
	#"ResetInputTriggers":preload("uid://cak04f3n407tm"),
	#"AddForce":preload("uid://ccj0jdk0wngb1"),
	#"FaceTarget":preload("uid://dmuprpm51x72m"),
		#
#}
#
##res://02_core/task/condition/conditions/ 
#const Conditions:Dictionary = {
	#"CheckInt":preload("uid://baaek7l16j8y6"),
	#"CheckExpression":preload("uid://c6w4ad7qagil8"),
	#"ConsumeReleasedIfPressed":preload("uid://dqrgajygm4lq6"),
	#"CheckSignal":preload("uid://cvw4coyjch1x7"),
	#"CheckProperty":preload("uid://bsrouvo6b6jma"),
	#
#}

# 预加载技能场景 res://02_core/combat/skill.tscn
const Skill = preload("uid://cd5y5ehgrsvio")
