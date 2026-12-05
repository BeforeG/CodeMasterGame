@abstract
extends Node
class_name CharacterMovement


const FIXED_DELTA_TIME:float = 0.016
const PIXELS_PER_METER:int = 22
const FIXED_DELTA_TIME_ENEMY:float = 0.016
var FIXED_DELTA_TIME_OPTIMIZED_IF_ENEMY:float

signal grounded
signal grounded
public UltEvent onUngrounded;

[SerializeField]
private CharacterCollisionDetector collision;

[SerializeField]
protected bool affectedByGravity = true;

[Space]
[SerializeField]
private bool _isGrounded;

[SerializeField]
[ReadOnly]
protected Vector2 controlledMovement;

[SerializeField]
protected float characterPushForceBase = 10f;

protected Rigidbody2D body;

protected Animator animator;

protected Vector2 _forceToAddOverTime;

protected float _framesLeftToAddForce;

protected Action _overTimeForceEndedCallback;

private Transform _transform;

public bool dontStopForcesOnGravityDisable;

public static LayerMask Ground { get; set; }

public Rigidbody2D Body => body ?? (body = GetComponent<Rigidbody2D>());

public bool LockPositionX { get; set; }

public bool GravityDamping { get; set; }

public bool CollidingRight => Collision.Right;

public bool CollidingBottomRight => Collision.BelowRight;

public bool CollidingLeft => Collision.Left;

public bool CollidingBottomLeft => Collision.BelowLeft;

public bool CollidingBelow => Collision.Below;

public Vector2 ControlledMovement => controlledMovement;

public bool MovementForcesAndGravityLocked { get; set; }

public float TimeMidAir { get; set; }

public bool AffectedByGravity
{
get
{
	return affectedByGravity;
}
set
{
	if (!MovementForcesAndGravityLocked)
	{
		affectedByGravity = value;
		if (!value && !dontStopForcesOnGravityDisable)
		{
			StopForces();
		}
	}
}
}

public abstract float Gravity { get; set; }

public CharacterCollisionDetector Collision => collision;

public BoxCollider2D BoxCol { get; private set; }

public bool IsGrounded
{
get
{
	return _isGrounded;
}
protected set
{
	if (value)
	{
		onGrounded.Invoke();
	}
	else
	{
		onUngrounded.Invoke();
	}
	_isGrounded = value;
}
}

public abstract Vector2 TotalForce { get; }

public abstract Vector2 TotalVelocity { get; }

public abstract Vector2 AvgVelocity { get; protected set; }

public abstract Vector2 AvgVelocity5Frames { get; protected set; }

public abstract int TicksLeftUntilGravityRestores { get; protected set; }

public abstract void MultiplyTotalForce(float multi);

protected virtual void OnEnable()
{
Init();
}

protected virtual void Init()
{
FIXED_DELTA_TIME_OPTIMIZED_IF_ENEMY = (CompareTag("Player") ? 0.016f : 0.016f);
BoxCol = GetComponent<BoxCollider2D>();
animator = GetComponent<Animator>();
UpdateBoxBounds();
}

public void SetBoxBounds(Vector2 offset, Vector2 size)
{
if ((bool)BoxCol)
{
	BoxCol.offset = offset;
	BoxCol.size = size;
	UpdateBoxBounds();
	Collision.Update(base.transform.position);
}
}

private void UpdateBoxBounds()
{
if ((bool)BoxCol)
{
	collision.ColliderBounds = BoxCol.bounds.ToRect();
}
collision.baseobjdmg = base.name;
}

public abstract void StopForcesX();

public abstract void StopForcesY();

public abstract void StopForces();

public abstract void DisableGravityForTicks(int minTicks);

public abstract void RestoreDisabledGravity();

public abstract void SetCharacterPushDir(Vector2 dir);

public abstract void AddForce(Vector2 force);

public void AddForce(float forceX, float forceY)
{
AddForce(new Vector2(forceX, forceY));
}

public abstract void AddForceX(float force);

public abstract void AddForceY(float force);

public abstract void SetPosition(Vector2 pos);

public abstract void MoveNextPosition(Vector2 translation);

public abstract void AddForceOverTicks(Vector2 force, int frames, Action callback = null);

public abstract void StopAddingForceOverTicks();

public abstract void SetControlledMovement(Vector2 value);

public abstract void SetControlledMovementX(float x);

public abstract void SetControlledMovementY(float y);

public abstract void JumpDownFromOneWay();
}
