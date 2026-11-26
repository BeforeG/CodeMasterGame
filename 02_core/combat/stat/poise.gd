extends Stat
class_name Poise



#private StatChangeOverTimeSettings baseRegen;
#
#[SerializeField]
#private StatChangeOverTimeSettings extraRegenOnStun;
#
#private const int instantGainOnStun = 1000;
#
#protected override void Start()
#{
	#base.Start();
	#base.Depleted += OnDepleted;
	#baseRegen.InstantiateFor(this);
	#if (maxValue <= 0)
	#{
		#Debug.LogError("Make sure max Poise is at least 1!", base.gameObject);
		#maxValue = 1;
	#}
#}
#
#private void OnDepleted()
#{
	#Restore(1000);
	#extraRegenOnStun.InstantiateFor(this);
#}
