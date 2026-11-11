class_name Axis

# 用 StringName 而非 enum：直接就是 InputMap 的 key，省一层映射
const PRIMARY_ATTACK            := &"primary_attack"
const MODIFIER_SECONDARY_WEAPON := &"modifier_secondary_weapon"
const BLOCK                     := &"block"
const JUMP                      := &"jump"
const DASH                      := &"dash"
const INTERACT                  := &"interact"
const SUBMIT                    := &"submit"
const CANCEL                    := &"cancel"
const CANCEL_UI                 := &"cancel_ui"
const HORIZONTAL                := &"horizontal"
const VERTICAL                  := &"vertical"
const MAP                       := &"map"

const HEAL        := &"heal"
const THUNDERBOLT := &"thunderbolt"
const DRAIN       := &"drain"
const FLAME_RISE  := &"flame_rise"
const BLINK       := &"blink"
const EARTHSHATTER:= &"earthshatter"
const BLADE_ECHO  := &"blade_echo"
const BARRAGE     := &"barrage"
const WARD        := &"ward"
const FISSURE     := &"fissure"
const APOTHEOSIS  := &"apotheosis"
const FIRESTORM   := &"firestorm"

const SKILL_1 := &"skill_1"
const SKILL_2 := &"skill_2"

# 原版 Axis.cs 有 Hook，但 InputProvider 没有对应字段，先保留常量占位
const HOOK := &"hook"
