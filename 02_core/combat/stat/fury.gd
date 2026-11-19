extends Stat
class_name Fury

enum ModeEffect {
	None = 0,
	RegenMana = 1,
	Lifesteal = 2,
	IncreaseDamageAttacks = 3,
	RegenWard = 4,
	CannotDie = 5,
	DodgeIfMidAir = 6,
	FireProjectiles = 7,
	StunPotencyAndResistance = 8,
	CastWhenUsingSpell = 9,
	AttackAndMoveSpeed = 10,
	ReachFuryFaster = 11,
	FuryLastsLonger = 12,
	IncreaseDamageSpells = 13
}

@warning_ignore("unused_parameter")
func is_fury_effect_active(effect:ModeEffect) -> bool:
	return false
