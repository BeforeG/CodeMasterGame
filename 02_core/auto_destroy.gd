extends Node
class_name AutoDestroy

#
#[MinMaxRange(0f, 30f)]
#public MinMaxRange duration = new MinMaxRange(5f, 5f);
#
#public bool activateTimerOnStart = true;
#
#private void Start()
#{
	#if (activateTimerOnStart)
	#{
		#StartCoroutine(Destroy());
	#}
#}
#
#private IEnumerator Destroy()
#{
	#yield return new WaitForSeconds(duration.GetRandomValue());
	#Object.Destroy(base.gameObject);
#}
#
#public void Activate()
#{
	#if (base.gameObject.activeInHierarchy)
	#{
		#StartCoroutine(Destroy());
	#}
#}
#
#public void ActivateImmediately()
#{
	#Object.Destroy(base.gameObject);
#}
#}
