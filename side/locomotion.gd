extends "res://side/pose.gd"

const WALK := 40.0
const RUN := 110.0
const BACK_RUN := 92.0
const SNEAK := 21.0
const STEP_RUN := 66.0
const STEP_BACK := 60.0
const STEP_LOW := 31.2
var drive := 0.0
var arm_phase := 0.0

func stride_length(run: float, low: float, forward: float) -> float:
	return lerpf(lerpf(Gait.STRIDE,lerpf(STEP_BACK,STEP_RUN,forward),run),STEP_LOW,low)

# Each profile has a distinct support interval, toe lift and swing arc.
# The stance foot moves backward by exactly the distance covered by the actor.
func locomote(phase: float, weight: float, run: float, low: float, forward: float, yaw: float) -> void:
	var t := phase*TAU
	var bob := cos(2*t-0.8)
	var turning := smoothstep(0.0,0.95,absf(yaw))
	var r := run*weight
	var advancing := r*forward
	drive = advancing*(1.0-low)*turning
	arm_phase = t-0.38
	var stride := lerpf(STEP_BACK,STEP_RUN,forward)
	var support := 0.37
	var reach_x := stride*support*0.5
	# Load the front knee after contact. Lift the heel before the leg
	# reaches full extension instead of stretching the shin on push-off.
	var compression := cos(2*t-1.50)
	var crouch_y := 13.4-0.65*bob*weight
	var pelvis_y := lerpf(hip.y+r*(0.20-1.15*bob),21.6-1.25*compression,advancing)
	hip.y = lerpf(pelvis_y,crouch_y,low)
	hip.x = -1.45*low*turning
	for i in 2:
		var l: Array = legs[i]
		var f := fposmod(phase+(0.0 if i else 0.5),1)
		var ankle: Vector2 = l[2]
		var toe: float = l[3]
		var swing := clampf((f-support)/(1.0-support),0,1)
		var run_x := reach_x-f*stride
		if f>=support:
			var arc := 5.4-1.5*forward*smoothstep(0.50,0.75,swing)
			run_x = -reach_x-arc*sin(swing*TAU)+2.0*reach_x*smoothstep(0.16,0.94,swing)
		var push_off := forward*smoothstep(0.23,support,f)*(1.0-smoothstep(support,0.56,f))
		var leg_lift := sin(PI*swing)
		var run_y := 2.25+2.4*push_off+leg_lift*(8.4+1.65*forward+4.5*cos(PI*swing))
		var foot_tilt := -0.92*sin(1.53*PI*swing)*leg_lift + 0.14*cos(TAU*f)-0.40*push_off
		ankle = ankle.lerp(Vector2(run_x,run_y),r)
		toe = lerpf(toe,foot_tilt,r)
		var low_x := lerpf(5 if i else -6,7.8-f*STEP_LOW if f<0.5 else -7.8*cos((f-0.5)*TAU),weight)
		var low_y := 2.25 + maxf(0,-sin(f*TAU))*2.5*weight
		ankle = ankle.lerp(Vector2(low_x,low_y),low)
		toe = lerpf(toe,0.25*minf(0,sin(TAU*f))*weight,low)
		# Keep each resting ankle planted in world space during a pivot.
		var stance := lerpf(4.0 if i else -5.0,5.0 if i else -6.0,low)
		ankle.x += (signf(yaw)-1.0)*stance*(1.0-weight)
		var socket := Vector2(hip.x+l[0].x,hip.y-0.25)
		var knee := joint(socket,ankle,11.32,11.45,1)
		# Pivot through a front-facing stance with knees separated in screen space.
		var knee_out := 3.8 if i else -3.8
		knee.x = lerpf(0.5*ankle.x + knee_out*signf(yaw),knee.x,turning)
		legs[i] = [socket,knee,ankle,toe]
	var old := chest
	var run_lean := lerpf(-2.9,5.4,forward)
	chest += Vector2(run_lean*r, -r*(1.1+1.5*bob))
	chest.y = lerpf(chest.y,hip.y+12.23-0.32*compression,advancing)
	chest.x += drive*0.48*sin(arm_phase)
	chest = chest.lerp(hip+Vector2(8.25+0.34*cos(t),10.55+0.26*sin(t*2)),low)
	chest.x *= turning
	head += chest-old
	head += Vector2(r, -r*0.58)
	head.y += drive*0.72*compression
	head = head.lerp(chest+Vector2(3.45,5.5+0.24*sin(t)),low)
	head.x *= turning
	tilt += 0.18*low+0.12*r

func weapon(pitch: float, yaw: float, ready: float, recoil: float, loading: float) -> void:
	var magnitude := smoothstep(0.0,1.0,absf(yaw))
	var p := lerpf(-0.50,pitch,ready)
	aim(chest+Vector2.RIGHT.rotated(p+0.0125)*100.0,recoil,loading)
	# Keep both hands on the grip. Fold elbows inward through the handover.
	var fold := 1.0-magnitude
	var close := 1.0-ready
	var lift := minf(1.0,fold+close*0.3)
	var socket := chest+Vector2(0,-1)
	# Opposite shoulder leads the planted foot. The two wrists carry the
	# pistol as one unit, lagging the impact of each step slightly.
	var carry := drive*close if loading<0.0 else 0.0
	var sway := cos(arm_phase)
	var grip := Vector2(-1.35*cos(arm_phase-0.32),1.28*cos(2.0*arm_phase-0.46))*carry
	for i in 2:
		var shoulder: Vector2 = arms[i][0]
		var hand: Vector2 = arms[i][2]
		var to_chest := socket + Vector2((0.2 if i else 0.5)*signf(yaw), -6 if i else -7)
		hand = hand.lerp(to_chest,lift)+grip
		shoulder.x = lerpf((-1.5 if i else 1.5)*signf(yaw),shoulder.x,magnitude)
		shoulder += Vector2(1.45*sway,0.73*sin(arm_phase)) * carry * (-1 if i else 1)
		reach(i,shoulder,hand)
		var elbow: Vector2 = arms[i][1]
		elbow.x = lerpf(elbow.x, (-4 if i else 4)*signf(yaw),fold)
		arms[i][1] = elbow
	lead_hand = arms[1][2]
	weapon_angle = lerpf(weapon_angle,-1.40,fold)+0.055*carry*sin(2.0*arm_phase-0.4)

func free_hands(phase: float, moving: float, run: float, low: float) -> void:
	gun = false
	for i in 2:
		var side := 1 if i else -1
		var pump := -cos(phase*TAU-0.18)*side*moving
		var start := chest+Vector2(-1.45*side+0.75*pump,0.2)
		# A relaxed arm passes close to the hip. During a sprint the elbow
		# folds, with the forearm staying ahead of the shoulder's backswing.
		var swing := 0.12-0.19*side+0.49*pump
		var walk := Vector2(sin(swing),-cos(swing))*16.12
		var sprint := Vector2(4.0+9.8*pump,-8.2+3.6*pump+2.0*absf(pump))
		var wrist := walk.lerp(sprint,run*moving)
		wrist = wrist.lerp(Vector2(3.0-3.0*side+5.4*pump,-9.6+1.5*pump),low)
		reach(i,start,start+wrist.limit_length(16.45))
	lead_hand = arms[1][2]

func holster(amount: float) -> void:
	weapon_angle = lerp_angle(weapon_angle,-1.45,amount)
	for i in 2:
		var hand: Vector2 = arms[i][2]
		var rest := hip+Vector2(0 if i else 6,0 if i else 2)
		reach(i,arms[i][0],hand.lerp(rest,amount))
	lead_hand = arms[1][2]
	gun = amount<1

func reach_for_handle(t: float, grip: Vector2) -> void:
	gun = false
	var point := grip if grip!=Vector2.ZERO else chest+Vector2(12,-5)
	var hand := lead_hand.lerp(point,t)
	reach(1,chest,chest+(hand-chest).limit_length(16.4))
	reach(0,chest,arms[0][2].lerp(chest+Vector2(-2,-14),t))

func exit_wagon(time: float, latch: Vector2) -> void:
	# Start seated with the legs folded behind the door. Lead with the
	# near boot and keep one hand on the latch until the other foot lands.
	var lift := smoothstep(4.90,5.54,time)
	hip = Vector2(-2,21).lerp(hip,lift)
	chest = Vector2(-1,31).lerp(chest,lift)
	head = Vector2(2,38).lerp(head,lift)
	tilt = lerpf(0.13,tilt,lift)
	var hold := 1.0-smoothstep(5.22,5.53,time)+smoothstep(5.57,5.93,time)*(1-smoothstep(6.07,6.37,time))
	for i in 2:
		var leave := smoothstep(4.84,5.32,time) if i else smoothstep(5.10,5.64,time)
		var foot := Vector2(9 if i else 7,14).lerp(legs[i][2],leave)
		var knee := Vector2(9 if i else 7,23).lerp(joint(hip,foot,11.32,11.45,1),leave)
		legs[i] = [hip,knee,foot,legs[i][3]]
		var target := Vector2(9,25).lerp(arms[i][2],lift)
		if i==1:
			target = target.lerp(latch,hold)
		reach(i,chest,chest+(target-chest).limit_length(16.4))

func step_off(flight: float) -> void:
	var arc := sin(PI*flight)
	for i in 2:
		var leg: Array = legs[i]
		leg[2] += Vector2(9 if i else -8,4 if i else 9)*arc
		leg[1] = joint(leg[0],leg[2],11.32,11.45,1)
		leg[3] -= 0.48*arc
		var a: Array = arms[i]
		var reach_to := chest+Vector2(13 if i else -13,1 if i else -5)
		reach(i,a[0],a[2].lerp(reach_to,arc))

func feed(time: float) -> void:
	var bite := pow(0.5+0.5*sin(time*5.4),2)
	chest += Vector2(0.7,-2.5*bite)
	head = chest+Vector2(6,-2.3-2*bite)
	tilt = 1.55+0.24*bite
	for i in 2:
		reach(i,chest,Vector2(18-i*8,4.5+sin(time*3+i)))

# The root crosses the rail as the knees tuck and the hands plant.
func vault(f: float, rail: float, height: float) -> void:
	var tuck := sin(PI*f)
	kneel(0.78*tuck,0)
	for i in 2:
		var a: Vector2 = legs[i][0]
		var toe: Vector2 = legs[i][2]+Vector2(6*tuck*(1 if i else -1),4.0*tuck)
		legs[i] = [a,joint(a,toe,11.32,11.45,1),toe,0.4*tuck]
		var plant := smoothstep(0.03,0.36,f)*(1.0-smoothstep(0.50,0.77,f))
		var goal := Vector2(rail+2*i,height)
		var palm: Vector2 = arms[i][2]
		reach(i,chest,chest+(palm.lerp(goal,plant)-chest).limit_length(16.4))

# Bend at the knees and waist, and drive the hand to the actual shelf
# height. A sidearm stays in the right hand while the left collects loot.
func collect(target: Vector2, amount: float, pistol: bool) -> void:
	var low := 1-smoothstep(7,30,target.y)
	var side := clampf(target.x,-13,16)
	var old_hip := hip
	hip = hip.lerp(Vector2(side*0.13-2,lerpf(24.0,12.5,low)),amount)
	var new_chest := hip+Vector2(side*0.5+low*2,13.0-8.5*low)
	var before := chest
	chest = (chest+hip-old_hip).lerp(new_chest,amount)
	head += chest-before+Vector2(low*3,-low*1.6)*amount
	tilt += (0.28+low*0.44)*amount
	for i in 2:
		var leg: Array = legs[i]
		leg[0] += hip-old_hip
		leg[1] = joint(leg[0],leg[2],11.32,11.45,1)
		var start: Vector2 = arms[i][0]+chest-before
		var goal := target if i==int(not pistol) else chest+Vector2(6 if pistol else -6,-7)
		var final: Vector2 = arms[i][2].lerp(goal,amount)
		reach(i,start,start+(final-start).limit_length(16.4))
	lead_hand = arms[1][2]
	if pistol:
		weapon_angle = lerp_angle(weapon_angle,-1.22,amount)
	else:
		gun = false

func variant(kind: int, t: float, breath: float, attack: float, moving: float) -> void:
	if kind==1:
		# The trailing shoulder sinks with each uneven step.
		chest.y -= 1.6+breath*0.85
		head += Vector2(0.65, -1.65+0.9*sin(t-0.35))
		tilt += 0.18
	elif kind==2:
		# Skittish short steps, a hunched back, then a full extension.
		chest += Vector2(2.8,-3.8-0.65*sin(2*t))
		head += Vector2(3.4,-4.5-1.0*sin(2*t-0.2))
		tilt += 0.24
		for i in 2:
			legs[i][0].y -= 2.0
			legs[i][1] = joint(legs[i][0],legs[i][2],11.3,11.4,1)
		hip.y -= 2
	stagger(t,breath,attack,kind==1)
	# The silhouettes differ even when the actors are standing still. Keep
	# the original wind-up and contact time for every profile.
	var hit := smoothstep(0.25,0.5,attack)*(1-smoothstep(0.50,0.90,attack))
	var drift := sin(t-0.35)*moving
	if kind==0:
		var s: Vector2 = arms[1][0]
		var drag := s+Vector2(1.2-3.4*drift,-15.9+0.35*breath)
		reach(1,s,drag.lerp(arms[1][2],hit))
	elif kind==1:
		var s: Vector2 = arms[1][0]
		var drag := Vector2(0.7+1.6*drift,-16.05+0.24*drift)
		reach(1,s,s+drag.lerp(Vector2(14,-4),hit))
		var rear: Vector2 = arms[0][0]
		reach(0,rear,rear+Vector2(8.3-2.25*drift,-13.15))
	else:
		for i in 2:
			var s: Vector2 = arms[i][0]
			var sw := (1 if i else -1)*(-cos(t-0.2)*moving-0.28*(1-moving))
			var wrist := Vector2(3+sw*10.7,-9.3+sw*3.8)
			reach(i,s,s+wrist.lerp(Vector2(15,1-i*4),hit))
			var leg: Array = legs[i]
			var heel: Vector2 = leg[2]
			var lift := maxf(0.0,heel.y-2.5)
			heel.y += lift*(1.1 if i else 2.0)
			heel.x -= lift*0.5
			leg[2] = heel
			leg[1] = joint(leg[0],heel,11.3,11.4,1)

func kneel(amount: float, breath: float) -> void:
	hip = hip.lerp(Vector2(-3,9),amount)
	chest = chest.lerp(Vector2(7,17+breath),amount)
	head = head.lerp(Vector2(12,20+1.5*breath),amount)
	tilt = lerpf(tilt,1.06,amount)
	for i in 2:
		var heel: Vector2 = legs[i][2].lerp(Vector2(9 if i else -11,2.3),amount)
		legs[i] = [hip,joint(hip,heel,11.2,11.3,1),heel,-0.35*amount if not i else 0.0]
		var hand: Vector2 = arms[i][2].lerp(Vector2(14-i*6,4+i+breath),amount)
		reach(i,chest,hand)

# Location-specific poses reuse the same joints as pickup and climbing.
# Endpoints are supplied in actor space to keep both hands on the tool.
func service(anchor: Vector2, amount: float, progress: float, key: String) -> void:
	var lean := sin(PI*progress)*amount
	var lift := smoothstep(0.0,0.35,progress)
	var old_chest := chest
	var shift := Vector2(2.3,-1.8)*lean
	if key=="chain":
		shift = Vector2(1.2,-2.4+1.8*cos(TAU*3*progress))*amount
	chest += shift
	head += shift+Vector2(0.8,-0.7)*lean
	tilt += 0.2*lean
	gun = false
	for i in 2:
		var goal := anchor
		if key=="pour":
			goal += Vector2(-5+i*6,3.5+3*lift+2.0*i)
		elif key=="chain":
			goal.y = 39+7.0*sin(TAU*3*progress+i*PI)
		elif key in ["terminal","donor"] and i==0:
			# Brace the other hand against the engine bay.
			goal = Vector2(11,30)
		elif key.begins_with("fit_"):
			goal += Vector2(i*5-3,3.0*sin(progress*PI*4.0+i)*lean)
		elif i==0:
			goal = chest+Vector2(2,-15)
		var shoulder: Vector2 = arms[i][0]+chest-old_chest
		var hand: Vector2 = arms[i][2].lerp(goal,amount)
		reach(i,shoulder,shoulder+(hand-shoulder).limit_length(16.5))
	lead_hand = arms[1][2]
