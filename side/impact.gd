extends RefCounted

const Pose := preload("res://side/pose.gd")

# Collision points and trajectories stay in world coordinates. Bones use
# the same two indices as Pose.arms/legs (far, near) and (upper, lower).
enum Zone { HEAD, TORSO, ARM, LEG, BLADE }

var zone: Zone
var point: Vector2
var direction: Vector2
var limb: int
var link: int
var age := 0.0
var start_face: int
var start_pose: Pose

func _init(part: Zone, at: Vector2, travel: Vector2, side := -1, bone := -1) -> void:
	zone = part
	point = at
	direction = travel.normalized()
	limb = side
	link = bone

static func trace(e, a: Vector2, b: Vector2, aim := Vector2.INF):
	var ray := b-a
	if ray.is_zero_approx():
		return null
	var head: Vector2 = e.point(e.pose.head)
	var skull := Geometry2D.get_closest_point_to_segment(head,a,b)
	var chest: Vector2 = e.point(e.pose.chest)
	var hip: Vector2 = e.point(e.pose.hip)
	var body := Geometry2D.get_closest_points_between_segments(a,b,chest,hip)
	var through_head := skull.distance_squared_to(head)<=25.0
	var through_body := body[0].distance_squared_to(body[1])<=30.25
	# A single physics tick can sweep across both a hand and the torso.
	# Allow an explicitly targeted, exposed limb to win in this case. A
	# cursor beyond the enemy keeps the usual head / torso priority.
	var outside := false
	if aim.is_finite():
		var aim_head := aim.distance_squared_to(head)<=25.0
		var aim_body := aim.distance_squared_to(Geometry2D.get_closest_point_to_segment(aim,chest,hip))<=30.25
		var on_ray := Geometry2D.get_closest_point_to_segment(aim,a,b).distance_squared_to(aim)<=9.0
		outside = on_ray and not (aim_head or aim_body)
		# A dangling wrist may cross the last pixel of a tick just before
		# the intended torso. Defer to the next sweep, never extend a ray
		# past a door or award damage until it actually reaches the target.
		if (aim-b).dot(ray)>0 and not through_head:
			if aim_head or (aim_body and not through_body):
				return null
	var nearest
	var best := INF
	if outside or (not through_head and not through_body):
		for part in [Zone.LEG,Zone.ARM]:
			var limbs: Array = e.pose.legs if part==Zone.LEG else e.pose.arms
			for side in 2:
				for bone in 2:
					var u: Vector2 = e.point(limbs[side][bone])
					var v: Vector2 = e.point(limbs[side][bone+1])
					var sweep := Geometry2D.get_closest_points_between_segments(a,b,u,v)
					if sweep[0].distance_squared_to(sweep[1])>2.7*2.7:
						continue
					var score := a.distance_squared_to(sweep[0])
					if outside:
						var target := Geometry2D.get_closest_point_to_segment(aim,u,v)
						score = aim.distance_squared_to(target)
						if score>2.7*2.7 and (through_head or through_body):
							continue
						sweep[0] = Geometry2D.get_closest_point_to_segment(target,a,b)
					if score<best:
						best = score
						nearest = new(part,sweep[0],ray,side,bone)
	if nearest!=null:
		return nearest
	if through_head:
		return new(Zone.HEAD,skull,ray)
	if through_body:
		return new(Zone.TORSO,body[0],ray)
	return null

# Keep the attack / step that was actually on screen when the hit landed.
func capture(pose, face: int) -> void:
	start_face = face
	start_pose = Pose.new()
	start_pose.hip = pose.hip
	start_pose.chest = pose.chest
	start_pose.head = pose.head
	start_pose.tilt = pose.tilt
	start_pose.legs = pose.legs.duplicate(true)
	start_pose.arms = pose.arms.duplicate(true)

func release_pose(pose, keep: float) -> void:
	for joint in [&"hip",&"chest",&"head"]:
		pose[joint] = pose[joint].lerp(start_pose[joint],keep)
	pose.tilt = lerp_angle(pose.tilt,start_pose.tilt,keep)
	for i in 2:
		for j in 3:
			pose.legs[i][j] = pose.legs[i][j].lerp(start_pose.legs[i][j],keep)
			pose.arms[i][j] = pose.arms[i][j].lerp(start_pose.arms[i][j],keep)
		pose.legs[i][3] = lerp_angle(pose.legs[i][3],start_pose.legs[i][3],keep)

func pulse(delay: float, peak: float, end: float) -> float:
	return smoothstep(delay,peak,age)*(1.0-smoothstep(peak,end,age))

# Add a local impulse on top of the returning gait. The animation can
# finish after the existing stun expires without stopping the AI again.
func recoil(p, face: int, dt: float) -> bool:
	age += dt
	if age>=0.32 or face!=start_face:
		return false
	release_pose(p,1-smoothstep(0.015,0.19,age))
	var dir := Vector2(direction.x*face,-direction.y)
	var kick := pulse(0,0.055,0.235)
	var lag := pulse(0.032,0.108,0.32)
	var follow := pulse(0.095,0.19,0.32)
	var pelvis: Vector2 = p.hip
	var chest: Vector2 = p.chest
	var twist := 0.0
	match zone:
		Zone.HEAD:
			p.chest += dir*2.0*lag
			twist = 0.51*dir.x*kick
		Zone.TORSO, Zone.BLADE:
			p.hip += Vector2(1.3*dir.x,-2.7)*lag
			p.chest += dir*5.1*kick+Vector2(0,-2.4)*lag
			twist = dir.x*(0.38*lag-0.22*kick)
		Zone.ARM:
			p.chest += dir*1.7*lag
			twist = dir.x*0.13*lag
		Zone.LEG:
			p.hip += Vector2(1.9*dir.x,-5.3)*lag
			p.chest += Vector2(3.1,-5.8)*lag
			twist = 0.36*lag
	var shift: Vector2 = p.chest-chest
	p.head = p.chest+(p.head-chest).rotated(-twist)
	p.tilt += twist
	for i in 2:
		var leg: Array = p.legs[i]
		leg[0] += p.hip-pelvis
		if zone==Zone.LEG and i==limb:
			leg[2] += Vector2(dir.x*(6.0 if link==1 else 3.0),4.0)*kick
			leg[3] -= 0.44*kick
		leg[1] = p.joint(leg[0],leg[2],11.32,11.45,1)
		var arm: Array = p.arms[i]
		var shoulder: Vector2 = arm[0]+shift
		var hand: Vector2 = arm[2]+shift*0.45
		if zone==Zone.ARM and i==limb:
			shoulder += dir*(1.3 if link==1 else 2.8)*kick
			hand += dir*(8 if link==1 else 5)*kick+Vector2(0,5*kick-7*lag-2*follow)
		else:
			hand += Vector2(-dir.x*1.6*kick,-3.0*lag)
		hand.y = maxf(2.3,hand.y)
		p.reach(i,shoulder,shoulder+(hand-shoulder).limit_length(16.55))
	return true
