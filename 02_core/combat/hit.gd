extends Node
class_name Hit

##
#public HitResult Apply(Transform source, Transform sourceCenter, IHittable target)
#{
	#SourceCenter = sourceCenter;
	#Source = source;
	#Target = target;
	#HitResult num = Target.ReceiveHit(this);
	#if (num == HitResult.Success)
	#{
		#ApplyAllEffects();
	#}
	#return num;
#}
#

func no_source_apply(source:Node2D, source_center:Node2D, target:Node2D) -> Enums.HitResult:
	var result:Enums.HitResult = target.receive_hit(self)
	if result == Enums.HitResult.Success:
		apply_all_effects()
	return result

func apply(target:Node2D) -> Enums.HitResult:
	var result:Enums.HitResult = target.receive_hit(self)
	if result == Enums.HitResult.Success:
		apply_all_effects()
	return result

func apply_all_effects() -> void:
	pass

#private void ApplyAllEffects()
#{
	#_effects = GetComponents<HitEffectBase>();
	#HitEffectBase[] effects = _effects;
	#foreach (HitEffectBase hitEffectBase in effects)
	#{
		#if (hitEffectBase.enabled)
		#{
			#hitEffectBase.Apply(this, Source, Target, SourceCenter);
		#}
	#}
#}
