extends Resource

# Shared immutable tuning. Health, pose phase and alert state live on each
# individual Figure. Numeric IDs are stable across checkpoint versions.
@export var id: int
@export var texture: Texture2D
@export_enum("Reaching", "Limping", "Running") var pose: int
@export var speed := 28.0
@export_range(0.0,0.95) var stride_variation := 0.21
@export var sight := 157.0
@export var hearing_asleep := 138.0
@export var reach := 26.0
@export_range(0.1,4.0) var attack_seconds := 0.78
@export var damage := preload("res://combat.gd").HIT

func step(phase: float) -> float:
	return speed*(1.0+stride_variation*sin(phase*TAU+0.35))

func notice_radius(sleeping: bool) -> float:
	return hearing_asleep if sleeping else sight
