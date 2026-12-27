extends RefCounted

# Only the root moves between drawings. Each exposure contains a registration
# time at which its authored offset is exact. No accumulated integration error.
var times := PackedFloat64Array()
var points := PackedVector2Array()
var slopes := PackedVector2Array()

func _init(clip: Array, climbing: bool = false) -> void:
	var start := 0
	for i in clip.size():
		var pose: Array = clip[i]
		var duration: int = pose[1]
		var at := (duration-1)*0.5
		if i == 0: at = maxf(0, duration-4)
		if i == clip.size()-1: at = minf(duration-1, 4)
		if climbing:
			# The reaching hand stays at the top rung until the grip changes.
			at = duration-1 if i == clip.size()-2 else minf(5,duration-1)
		times.append(start+at)
		points.append(Vector2(pose[2],pose[3] if pose.size()>3 else 0))
		start += duration
	slopes.resize(points.size())
	if climbing: return
	for i in range(1,points.size()-1):
		var incoming := (points[i]-points[i-1])/(times[i]-times[i-1])
		var outgoing := (points[i+1]-points[i])/(times[i+1]-times[i])
		slopes[i] = Vector2(tangent(incoming.x,outgoing.x),tangent(incoming.y,outgoing.y))

# The harmonic mean keeps a continuous stride, but brakes at a turn or hold.
static func tangent(a: float,b: float) -> float:
	return 2.0*a*b/(a+b) if a*b>0 else 0.0

func sample(beat: int,tick: float) -> Vector2:
	var i := beat if tick >= times[beat] else beat-1
	if i<0: return points[0]
	if i+1>=times.size(): return points[-1]
	var span := times[i+1]-times[i]
	var u := (tick-times[i])/span
	var base := points[i].lerp(points[i+1],u*u*(3.0-2.0*u))
	return base + span*u*(1.0-u)*((1.0-u)*slopes[i]-u*slopes[i+1])
