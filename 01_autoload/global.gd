extends Node

# 预加载res://02_core/actions/
const Actions:Dictionary = {
	"StopForces":preload("uid://cxcf4knttwosh"),
	"PlayerCatchupMelee":preload("uid://c2a3p7pyg8fio"),
	"HitArea":preload("uid://cfj7oa05j32c3"),
	"AnticipateBlock":preload("uid://b7qws0w7ix6na")	
}

# 预加载技能 res://02_core/combat/skill.tscn
const Skill = preload("uid://cd5y5ehgrsvio")
