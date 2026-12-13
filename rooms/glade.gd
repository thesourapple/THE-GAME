extends Resource

@export var title: String
@export var start: Vector2
@export var exit: Vector2
@export var initial: PackedVector2Array
# Left upper, left lower, right upper, right lower.
@export var edges: PackedVector2Array
@export var waves: PackedInt32Array
@export var tint := Color.WHITE

# Four 45-degree cuts, clockwise from the upper-left. The outline is
# convex, so a segment between two valid points stays inside the clearing.
var left := 22
var right := 618
var cuts := Vector4.ZERO
var exit_side := Vector2.ZERO

func span(y: float) -> Vector2:
	var top := y-52
	var bottom := 301-y
	return Vector2(left+maxf(0,maxf(cuts.x-top,cuts.w-bottom)),
		right-maxf(0,maxf(cuts.y-top,cuts.z-bottom)))

func constrain(p: Vector2) -> Vector2:
	p=p.clamp(Vector2(left,52),Vector2(right,301))
	var limits := span(p.y)
	var dx := clampf(p.x,limits.x,limits.y)-p.x
	if dx!=0:
		p.x+=dx*0.5
		p.y+=absf(dx)*0.5*(1 if p.y<176 else -1)
	return p

# The closest border defines the outward normal of the gate.
func outward() -> Vector2:
	if exit_side!=Vector2.ZERO:return exit_side
	var distances := [exit.x,640-exit.x,exit.y,326-exit.y]
	return [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN][distances.find(distances.min())]

@export var pines: PackedVector2Array
@export var rocks: PackedVector2Array
@export var stumps: PackedVector2Array
