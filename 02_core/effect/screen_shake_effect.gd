extends EffectBase
class_name ScreenShakeEffect

func on_stop() -> void:
	pass
	
func on_play() -> void:
	pass
#private const float maxMultiplier = 3f;
#
#[SerializeField]
#private bool scaleWithForce = true;
#
#[FormerlySerializedAs("playOnAwake")]
#[SerializeField]
#private bool playOnEnable;
#
#[SerializeField]
#private Screenshake settings;
#
#private void OnEnable()
#{
	#if (playOnEnable)
	#{
		#Play();
	#}
#}
#
#protected override void OnPlay()
#{
	#Screenshake screenshake = settings;
	#if (scaleWithForce)
	#{
		#screenshake.intensityMultiplier *= Mathf.Min(3f, base.Multiplier);
	#}
	#ScreenUtility.Shake(screenshake);
#}
#
#protected override void OnStop()
#{
#}
