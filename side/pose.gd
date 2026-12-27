extends RefCounted

# Forward is local +X, up is +Y. Sprite pixels, independent of facing and texture.
const Gait := preload("res://side/gait.gd")
var hip: Vector2
var chest: Vector2
var head: Vector2
var tilt := 0.0
var legs := [[], []] # far, near. Each is [hip, knee, ankle, toe angle].
var arms := [[], []] # [shoulder, elbow, wrist]
var gun := false
var blade := false
var weapon_angle := 0.0
var lead_hand := Vector2.ZERO
var twist := 0.0

# Intersection of two circles. Bend the knee forwards, the elbow downwards.
static func joint(a: Vector2, b: Vector2, upper: float, lower: float, bend: float) -> Vector2:
	var ab := b - a
	var d := maxf(0.001, ab.length())
	var along := clampf((d*d + upper*upper - lower*lower) / (2.0*d), -upper, upper)
	var side := sqrt(maxf(0, upper*upper - along*along)) * bend
	return a + (ab*along + Vector2(-ab.y, ab.x)*side) / d

func reach(i: int, start: Vector2, hand: Vector2) -> void:
	arms[i] = [start, joint(start, hand, 8.45, 8.1, -1), hand]

func stand(phase: float, blend: float, breath: float, sick: bool, flinch: float) -> void:
	gun = false
	blade = false
	var t := phase*TAU
	twist = cos(t-0.18)*blend
	var sway := sin(t - 0.4)*blend
	var bob := cos(2*t - 0.82)
	var y := lerpf(24.55, 23.35 - 1.14*bob, blend)
	if sick:
		y -= 1.75 + 0.85*sway + 0.32*breath
	hip = Vector2(0, y - 0.65*flinch)
	for i in 2:
		var f := fposmod(phase*24.0 + (0 if i else 12), 24.0)
		var a: Array = Gait.ANKLES[int(f)]
		var b: Array = Gait.ANKLES[(int(f)+1)%24]
		var ankle := Vector2(lerpf(a[0],b[0],f-int(f)), lerpf(a[1],b[1],f-int(f)))
		var theta := lerpf(a[2],b[2],f-int(f))
		if sick:
			ankle.x *= 0.80
			if i == 0: # shorter recovery, drag the trailing toe
				ankle.y = 2.25 + (ankle.y - 2.25)*0.50
				theta *= 0.43
		ankle = Vector2(4 if i else -5, 2.25).lerp(ankle, blend)
		var socket := hip + Vector2((1 if i else -1)*0.75*cos(t)*blend, -0.25)
		var knee := joint(socket, ankle, 11.32, 11.45, 1.0)
		legs[i] = [socket, knee, ankle, deg_to_rad(theta)*blend]
	var lean := 1.55 + 0.32*sin(2*t - 0.3)*blend
	if sick:
		lean += 3.75 + 2.1*sway + 0.8*breath
	chest = hip + Vector2(lean - 3.2*flinch, 13.88 + 0.42*breath - (1.55 if sick else 0.0))
	head = chest + Vector2(2.0 - 1.5*flinch, 7.1 + 0.12*breath)
	tilt = 0.15 - 0.42*flinch
	if sick:
		head += Vector2(2.3 + 0.95*sway, -1.45 - 0.65*sway)
		tilt += 0.40 + 0.16*sway + 0.1*breath

func aim(target: Vector2, recoil: float, reload_phase: float) -> void:
	gun = true
	var delta := target - chest
	# The bore sits above the wrist. Correct for that offset at the cursor.
	var pitch := clampf(delta.angle() - asin(1.25 / maxf(9.0, delta.length())), -1.37, 1.37)
	var axis := Vector2.RIGHT.rotated(pitch)
	var normal := Vector2(-axis.y,axis.x)
	weapon_angle = pitch + 0.20*recoil
	tilt -= clampf(pitch*0.60, -0.54, 0.65)
	head.x -= 0.8*absf(pitch)
	chest.x -= 0.72*recoil
	lead_hand = chest + axis*(15.15 - 2.8*recoil) - normal*(1.50 - 1.05*recoil)
	var support := lead_hand + axis*0.95 - normal*1.15
	if reload_phase >= 0.0:
		var p := reload_phase
		var tuck := smoothstep(0.0,0.28,p) * (1.0 - smoothstep(0.75,1.0,p))
		lead_hand = lead_hand.lerp(chest + Vector2(7.5, -3.5), tuck)
		weapon_angle = lerpf(weapon_angle, 0.55, tuck)
		var grab := smoothstep(0.05,0.35,p) * (1.0 - smoothstep(0.37,0.69,p))
		support = support.lerp(lead_hand - Vector2(1,2),tuck).lerp(hip + Vector2(3,0),grab)
		tilt = lerpf(tilt,0.55,tuck)
	reach(0, chest+Vector2(2.1+0.44*twist,-0.25), support)
	reach(1, chest-Vector2(0.52+0.44*twist,0.16+0.28*twist), lead_hand)

func stagger(t: float, breath: float, attack: float, low_arm: bool) -> void:
	# Coil, commit to a short headbutt, then take the weight back.
	var wind := smoothstep(0.0,0.32,attack)*(1.0-smoothstep(0.32,0.50,attack))
	var hit := smoothstep(0.31,0.5,attack)*(1.0-smoothstep(0.55,1,attack))
	chest += Vector2(-5*wind + 5.4*hit, 1.8*wind - 3.3*hit)
	head += Vector2(-8*wind + 7*hit, 2*wind - 6.3*hit)
	tilt += 0.88*hit - 0.55*wind
	for i in 2:
		var wave := sin(t + PI*i + 0.4)
		var shoulder := chest + Vector2((1 if i else -1)*1.2*wave, 0.7*wave)
		var offset := Vector2(14.1 + 1.35*wave, (0.5 if i else -4.5) + 1.7*wave + breath)
		if low_arm and not i:
			offset = Vector2(4.0 + 3.3*wave,-14.1)
		offset += Vector2(-6*wind - 3*hit, -4*wind - 3*hit)
		reach(i, shoulder, shoulder + offset.limit_length(16.45))

func tumble(time: float, target: Vector2) -> void:
	gun = false
	blade = false
	var frame := Gait.roll_frame(time)
	var idx := int(frame)
	var a: Array = Gait.ROLL[idx]
	var b: Array = Gait.ROLL[mini(idx+1,Gait.ROLL.size()-1)]
	var f := frame-idx
	hip = a[2].lerp(b[2],f)
	chest = a[3].lerp(b[3],f)
	head = a[4].lerp(b[4],f)
	tilt = deg_to_rad(lerpf(a[5],b[5],f))
	for i in 2:
		var k := 6 if i else 9
		var hand := 12 if i else 14
		legs[i] = [hip,a[k].lerp(b[k],f),a[k+1].lerp(b[k+1],f),
			lerp_angle(deg_to_rad(a[k+2]),deg_to_rad(b[k+2]),f)]
		arms[i] = [chest,a[hand].lerp(b[hand],f),a[hand+1].lerp(b[hand+1],f)]
	# Support the roll on the free palm. Draw the weapon in before contact,
	# then raise both hands gradually as the lead foot takes the weight.
	var entry := 1.0 - smoothstep(0.00,0.12,time)
	var rise := smoothstep(0.405,Gait.ROLL_TIME,time)
	var ready := entry + rise
	if ready > 0.0:
		var pitch := clampf((target-chest).angle(),-1.2,1.2) if target.x>0 else -0.15
		var axis := Vector2.RIGHT.rotated(pitch)
		var normal := Vector2(-axis.y,axis.x)
		var grip := chest + axis*15.1 - normal*1.5
		var folded := chest + Vector2(4.5,-4.25)
		lead_hand = folded.lerp(grip,ready)
		weapon_angle = lerpf(-0.68,pitch,ready)
		gun = true
		reach(1,chest,lead_hand)
		var palm: Vector2 = arms[0][2]
		reach(0,chest,palm.lerp(grip+axis-normal,ready*ready))

func fall(t: float) -> void:
	gun = false
	blade = false
	var land := smoothstep(0.10,0.81,t)
	var bounce := sin(smoothstep(0.80,1.0,t)*PI)
	hip = hip.lerp(Vector2(-3,4.1),smoothstep(0.04,0.76,t))
	var back := Vector2.DOWN.rotated(land*PI*0.5)
	chest = hip + back*13.7 + Vector2(0,0.4 + bounce)
	head = chest + back*7.5 + Vector2(0,0.5+1.6*bounce)
	tilt = -land*1.66
	for i in 2:
		var ankle: Vector2 = legs[i][2].lerp(Vector2(16+i*3,2.8),land)
		legs[i] = [hip, joint(hip,ankle,11,11,1.0),ankle,1.06*land]
		var palm := chest + Vector2(8+i*5, -1.8 + 9*sin(PI*land))
		arms[i] = [chest,chest + Vector2(4+i*3, -2 + 5*sin(PI*land)),palm]
