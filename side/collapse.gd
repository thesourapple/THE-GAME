extends RefCounted

const Pose := preload("res://side/pose.gd")
const Impact := preload("res://side/impact.gd")
# Local coordinates in pose pixels, +Y up. A fixed step keeps the contact
# and friction response independent of display rate and slow motion.
const DT := 1.0/120.0
const GRAVITY := 304.0
const MAX_STEP := 220.0*DT
enum { HIP, CHEST, HEAD, KNEE_0, FOOT_0, KNEE_1, FOOT_1, ELBOW_0, HAND_0, ELBOW_1, HAND_1 }
const RADIUS := [4.4,4.8,5.1,3.0,2.4,3.0,2.4,2.5,2.4,2.5,2.4]
const FREE := [HEAD,ELBOW_0,HAND_0,ELBOW_1,HAND_1]
const INV_MASS := [0.0,0.0,1.25,0.0,0.0,0.0,0.0,2.2,3.2,2.2,3.2]
const LINKS := [[CHEST,HEAD,7.2],
		[CHEST,ELBOW_0,8.45],[ELBOW_0,HAND_0,8.1],[CHEST,ELBOW_1,8.45],[ELBOW_1,HAND_1,8.1]]

var points := PackedVector2Array()
var velocity := PackedVector2Array()
var initial_lengths := PackedFloat32Array()
var initial_tilt: float
var initial_toes := Vector2.ZERO
var limits: Vector2
var side: float
var age := 0.0
var accumulator := 0.0
var settled := false
var landed := false
var touched := false
var shadow := Vector2(-17,17)
var zone: Impact.Zone
var start: PackedVector2Array
var buckled_leg := -1
var angle: float
var sway: float
var drift: float
var drop_time: float
var tip_time: float

func _init(actor, hit: Impact, bounds: Vector2) -> void:
	zone = hit.zone
	var p = actor.pose
	points = PackedVector2Array([p.hip,p.chest,p.head])
	for pair in [p.legs,p.arms]:
		for limb in pair:
			points.append(limb[1])
			points.append(limb[2])
	initial_tilt = p.tilt
	initial_toes = Vector2(p.legs[0][3],p.legs[1][3])
	var edges: Vector2 = (bounds-Vector2.ONE*actor.position.x)*actor.face
	limits = Vector2(minf(edges.x,edges.y),maxf(edges.x,edges.y))
	# Correct any penetration from the authored crouch before integrating.
	# Doing this after the first step would turn it into launch velocity.
	for i in points.size():
		constrain(i)
	for link in LINKS:
		initial_lengths.append(points[link[0]].distance_to(points[link[1]]))
	var travel: float = clampf(actor.travel*actor.face,-43,43)
	var kick: Vector2 = actor.local_point(hit.direction)
	var leaning: float = p.chest.x-p.hip.x
	# A collapsed leg or the running body's momentum can carry the torso
	# forward even when the first impulse throws the head backwards.
	side = signf(kick.x)
	if zone==Impact.Zone.LEG or zone==Impact.Zone.HEAD:
		side = signf(leaning+travel*0.26+kick.x*(7 if zone==Impact.Zone.HEAD else 1.5))
	if p.hip.y<13 or absf(leaning)>9:
		side = signf(leaning)
	if side==0:
		side = 1
	# A crouched body slides down a nearby wall. Flipping a folded
	# torso upright here would drive the head up through the shoulder.
	if p.hip.y>=14.3 and (limits.y<27 and side>0 or limits.x> -27 and side<0):
		side = -side
	start = points.duplicate()
	angle = atan2(start[CHEST].x-start[HIP].x,start[CHEST].y-start[HIP].y)
	sway = kick.x*(0.23 if zone==Impact.Zone.TORSO else 0.09)
	drift = travel*0.13+kick.x*(3 if zone==Impact.Zone.TORSO else 1.5)
	drop_time = maxf(0.08,sqrt(2.0*maxf(start[HIP].y-4.6,0.0)/GRAVITY))
	if zone==Impact.Zone.LEG:
		buckled_leg = hit.limb
		drop_time *= 0.77
	tip_time = drop_time+clampf(absf(side*PI*0.5-angle)*0.125,0.10,0.32)
	velocity.resize(points.size())
	for i in FREE:
		velocity[i] = Vector2(travel*0.68,0)
	for i in 2:
		velocity[HAND_0+i*2] += Vector2(15-32*i,-9-i*6)
	match zone:
		Impact.Zone.HEAD:
			velocity[HEAD] += kick*94.0
		Impact.Zone.ARM:
			velocity[ELBOW_0+hit.limb*2+hit.link] += kick*84.0
		Impact.Zone.TORSO, Impact.Zone.BLADE:
			velocity[HEAD] -= kick*20.0

# Project each bone onto its rest length, sharing the correction by mass.
func distance(a: int, b: int, length: float) -> void:
	var delta := points[b]-points[a]
	var d := delta.length()
	if d<0.001:
		return
	var correction: Vector2 = delta*((d-length)/(d*(INV_MASS[a]+INV_MASS[b])))
	points[a] += correction*INV_MASS[a]
	points[b] -= correction*INV_MASS[b]

# Share the angular constraint between all three masses, including the
# pivot. Use the nearest limit even if a folded limb crosses +/- PI.
func hinge(a: int, pivot: int, b: int, low: float, high: float) -> void:
	var u := points[pivot]-points[a]
	var v := points[b]-points[pivot]
	var middle := (low+high)*0.5
	var arc := middle+wrapf(u.angle_to(v)-middle,-PI,PI)
	var correction := (clampf(arc,low,high)-arc)*smoothstep(0,0.075,age)
	if absf(correction)<0.001:
		return
	var ga := Vector2(-u.y,u.x)/maxf(u.length_squared(),0.01)
	var gb := Vector2(-v.y,v.x)/maxf(v.length_squared(),0.01)
	var gp := -ga-gb
	var factor: float = clampf(correction,-0.38,0.38)/maxf(0.0001,
			ga.length_squared()*INV_MASS[a]+gb.length_squared()*INV_MASS[b]+gp.length_squared()*INV_MASS[pivot])
	points[a] += ga*(INV_MASS[a]*factor)
	points[b] += gb*(INV_MASS[b]*factor)
	points[pivot] += gp*(INV_MASS[pivot]*factor)

# Drive the heavy core through the loss of support. Standing and kneeling
# figures start at different heights and have different times to ground.
func thigh_angle(i: int) -> float:
	var buckle := 0.06 if i==buckled_leg else 0.0
	var roll := smoothstep(drop_time*0.46,tip_time-0.025+i*0.035,age+buckle)
	return lerpf(0.67-i*0.25,-1.44-i*0.1,roll)

func spine() -> void:
	var sink := minf(age/drop_time,1.0)
	var turn := minf(age/tip_time,1.0)
	var bow := sin(sink*PI)
	var x := start[HIP].x+drift*(1.0-exp(-age*7.5))-3.5*bow
	x += side*(7.0 if side<0 else 11.0)*smoothstep(drop_time*0.5,tip_time,age)
	if start[HIP].y<14.3:
		var rest_x := clampf(x,limits.x+26 if side<0 else limits.x+5,limits.y-26 if side>0 else limits.y-5)
		x = lerpf(x,rest_x,smoothstep(0,tip_time,age))
	var y := lerpf(start[HIP].y,4.6,0.22*sink+0.78*sink*sink)
	if side>0 and start[HIP].y>=14.3:
		for i in 2:
			y = maxf(y,3.0+11.3*cos(thigh_angle(i)))
	var jolt := smoothstep(0,0.065,age)*(1.0-smoothstep(0.065,0.26,age))
	var roll := lerpf(angle,side*1.55,turn*turn)+sway*jolt
	var rebound := sin(PI*clampf((age-tip_time)/0.115,0,1))
	var axis := Vector2(sin(roll),cos(roll))*lerpf(start[HIP].distance_to(start[CHEST]),13.7,smoothstep(0,0.15,age))
	points[HIP] = Vector2(clampf(x,limits.x+5-minf(0,axis.x),limits.y-5-maxf(0,axis.x)),y)
	points[CHEST] = points[HIP]+axis+Vector2(0,0.8*rebound)
	points[CHEST].y = maxf(points[CHEST].y,RADIUS[CHEST])
	if not touched and age>=tip_time:
		landed = true
		touched = true

# The floor supports the feet on a backward fall, the knees on a
# forward fall. Keep these contacts separate from the free upper body.
func legs() -> void:
	var hip := points[HIP]
	for i in 2:
		var k := KNEE_0+i*2
		var f := k+1
		var hit := i==buckled_leg
		var slip := smoothstep(0.0 if hit else 0.06,tip_time+0.09-0.07*i,age)
		var skid := sin(slip*PI)*(6 if hit else 0)
		if side<0 or (start[HIP].y<14.3 and i==1):
			var reach := 15.0+6.2*i+clampf(start[f].x*0.17,-1.8,1.0)
			if side>0:
				reach = 8.0
			var foot := start[f].lerp(Vector2(hip.x+reach,2.4),slip)
			foot.y += skid
			# Keep the heel ahead as the hips land, away from the IK
			# singularity where ankle and hip occupy the same pixel.
			if side<0 and start[HIP].y>=14.3:
				foot.x = maxf(foot.x,hip.x+lerpf(start[f].x-start[HIP].x,8.0,smoothstep(0,drop_time,age)))
			foot.x = minf(foot.x,limits.y-2.5)
			points[f] = hip+(foot-hip).limit_length(22.62)
			points[k] = Pose.joint(hip,points[f],11.3,11.35,1)
		else:
			var settle := smoothstep(0.0,drop_time*0.62,age)
			var a := lerp_angle((start[k]-start[HIP]).angle()+PI/2,thigh_angle(i),settle)
			var knee := hip+Vector2(sin(a),-cos(a))*11.3
			knee.y = maxf(knee.y,3)
			knee.x = maxf(knee.x,limits.x+3)
			points[k] = knee
			var lift := sin(PI*smoothstep(drop_time*0.7,tip_time+0.24-i*0.07,age))
			var rest := 2.4 if i else 5.5
			var heel := lerpf(start[f].y,rest,settle)+lift*(5.5-2*i)+skid
			var dx := sqrt(maxf(0,11.35*11.35-pow(heel-knee.y,2)))
			var shin := Vector2(-dx,heel-knee.y)
			var turn := lerp_angle((start[f]-start[k]).angle(),shin.angle(),settle)
			var foot := knee+Vector2.from_angle(turn)*11.35
			if foot.x<limits.x+2.5:
				foot.x = limits.x+2.5
				var raised := knee.y+sqrt(maxf(0,11.35*11.35-pow(foot.x-knee.x,2)))
				foot.y = lerpf(foot.y,raised,smoothstep(0.0,0.8,slip))
			points[f] = Vector2(foot.x,maxf(foot.y,2.4))

func constrain(i: int) -> void:
	var r: float = RADIUS[i]
	points[i] = Vector2(clampf(points[i].x,limits.x+r,limits.y-r),maxf(points[i].y,r))

func simulate() -> void:
	age += DT
	var old := points.duplicate()
	var blend := smoothstep(0,0.14,age)
	spine()
	legs()
	for i in range(KNEE_0,ELBOW_0):
		constrain(i)
		points[i] = old[i].move_toward(points[i],MAX_STEP)
	for i in FREE:
		velocity[i].y -= GRAVITY*DT
		if i==HAND_0 and not touched:
			velocity[i].x += side*100.0*DT
		points[i] += velocity[i]*DT
	for iteration in 7:
		for i in LINKS.size():
			var link: Array = LINKS[i]
			distance(link[0],link[1],lerpf(initial_lengths[i],link[2],blend))
		for j in [0,2]:
			hinge(CHEST,ELBOW_0+j,HAND_0+j,-0.22,2.68)
		hinge(HIP,CHEST,HEAD,-0.83,0.71)
		for i in FREE:
			constrain(i)
	# A pinned wrist can switch between two valid elbow configurations.
	# Limit the position correction too, so it cannot teleport on release.
	var peak := 0.0
	for i in FREE:
		var step := (points[i]-old[i]).limit_length(MAX_STEP)
		points[i] = old[i]+step
		var v := step/DT
		if points[i].y<=RADIUS[i]+0.02:
			if i==HEAD and not touched:
				landed = true
				touched = true
			# A short, inelastic contact with the floor.
			v.x *= 0.85
			v.y = maxf(0,-velocity[i].y*0.12) if velocity[i].y< -42 else 0.0
		velocity[i] = v.limit_length(182)*(0.86 if touched else 0.993)
		peak = maxf(peak,v.length_squared())
	if (touched and age>tip_time+0.25 and peak<2.25) or age>=1.55:
		settled = true

func advance(p, dt: float) -> void:
	landed = false
	if settled:
		return
	accumulator += dt
	while accumulator>=DT and not settled:
		accumulator -= DT
		simulate()
	p.hip = points[HIP]
	p.chest = points[CHEST]
	p.head = points[HEAD]
	var neck := points[HEAD]-points[CHEST]
	p.tilt = lerp_angle(initial_tilt,atan2(neck.x,neck.y),smoothstep(0,0.095,age))
	var extent := Vector2(points[HIP].x,points[HIP].x)
	for q in points:
		if q.y<11:
			extent.x = minf(extent.x,q.x-5)
			extent.y = maxf(extent.y,q.x+5)
	shadow = shadow.lerp(extent,1.0-exp(-16*dt))
	for i in 2:
		var shin := points[KNEE_0+i*2]-points[FOOT_0+i*2]
		var toes := clampf(atan2(-shin.x,shin.y),-0.12-0.13*(points[FOOT_0+i*2].y-2.4),1.12+0.28*i)
		p.legs[i] = [p.hip,points[KNEE_0+i*2],points[FOOT_0+i*2],lerp_angle(initial_toes[i],toes,smoothstep(0,0.24,age))]
		p.arms[i] = [p.chest,points[ELBOW_0+i*2],points[HAND_0+i*2]]
