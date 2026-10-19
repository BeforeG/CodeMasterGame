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
我查的是玩家实际使用的 PlayerJumpReworked / PlayerRunJump 状态。结论是：没有分别设置“上升重力”和“下降重力”，跳跃高度和手感主要由起跳力、短暂禁用重力、持续的向上控制速度共同决定。

项目	玩家设置 / 行为
起跳力	场景里玩家的 jumpForce = 172；普通跳的倍率默认 1，所以起跳时加到 Y 方向力项的是 172。脚本默认值是 40，但场景中的 172 覆盖了它。
起跳后的上升控制	跳跃任务持续设置向上控制速度，普通跳公式为 max(175 / jumpDamping - 10, 0)，初值约 165，之后逐渐衰减到 0。它与起跳力是两项独立贡献，实际位移不能只看 172。
上升重力 / 下降重力	玩家移动组件的 gravityValue = -10.5，上升和下降共用这个值；不是上升一套、下降另一套。单跳开始时会暂时禁用重力 8 个物理 tick，之后恢复。跳跃输入松开后也会触发收短跳跃的处理。
最大下降速度	maxGravityForce.y = 350，限制重力力项累积的幅度。它不是对所有运动来源的总速度硬封顶：其他外力也能影响实际下落速度。
这些数值来自 Prologue1.unity 中玩家移动组件和玩家组件的序列化值；跳跃流程由 Fjor.cs 实现，PlayerJump.cs 则提供默认倍率 1 和 minTicks=10。单跳的重力禁用时长由 Fjor.MinTicks 另行设为 8 tick。

补充一点：这里是游戏自定义移动系统的内部数值，不应直接当作 Unity Rigidbody 的重力值或标准 m/s² 来理解。若你想按“按住跳跃”和“轻点跳跃”来复现效果，关键是同时实现这段上升控制速度衰减和松开跳跃键时的截短处理。


extends CharacterBody2D

@export var move_speed := 240.0

# 原项目玩家场景中的参数；这里按 Godot 的速度量使用。
@export var jump_force := 172.0
@export var gravity_acceleration := 656.25
@export var max_fall_speed := 350.0

# 原项目普通跳跃前 8 个物理 tick 暂停重力。
@export var gravity_lock_ticks := 8

# 上升控制速度：175 / damping - 10，逐渐衰减。
@export var lift_start := 175.0
@export var lift_damping_rate := 19.0
@export var lift_cut_ratio := 0.16

var _force_y := 0.0
var _lift_y := 0.0
var _lift_damping := 1.0
var _gravity_ticks_left := 0
var _jump_active := false
var _jump_cut_applied := false


func _physics_process(delta: float) -> void:
	var horizontal := Input.get_axis("move_left", "move_right")
	velocity.x = horizontal * move_speed

	if Input.is_action_just_pressed("jump") and is_on_floor():
		_start_jump()

	if _gravity_ticks_left > 0:
		_gravity_ticks_left -= 1
	else:
		# 原逻辑上升、下降共用重力；只限制下落方向的力项。
		_force_y = minf(
			_force_y + gravity_acceleration * delta,
			max_fall_speed
		)

	if _jump_active:
		_lift_y = -maxf(lift_start / _lift_damping - 10.0, 0.0)
		_lift_damping += delta * lift_damping_rate

		# 重力恢复后，如果跳跃键已经松开，执行一次截短。
		if (
			_gravity_ticks_left == 0
			and not Input.is_action_pressed("jump")
			and not _jump_cut_applied
		):
			if absf(_lift_y) > 20.0:
				_force_y = 0.0
			_force_y += jump_force * lift_cut_ratio
			_jump_cut_applied = true

		if is_zero_approx(_lift_y):
			_jump_active = false
			_lift_y = 0.0

	# 原实现把重力/外力项与受控的向上移动量相加。
	velocity.y = _force_y + _lift_y
	move_and_slide()

	if is_on_floor() and velocity.y >= 0.0:
		_force_y = 0.0
		_lift_y = 0.0
		_jump_active = false


func _start_jump() -> void:
	_force_y = -jump_force
	_lift_y = 0.0
	_lift_damping = 1.0
	_gravity_ticks_left = gravity_lock_ticks
	_jump_active = true
	_jump_cut_applied = false
