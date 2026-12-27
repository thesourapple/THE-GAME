extends RefCounted

const Body := preload("res://side/pose.gd")
const ART := preload("res://side/field_knife.png")

# Seconds on the same clock as the damage and audio cues.
const DRAW := 0.065
const FREE := 0.100
const SWEEP := 0.120
const HIT := 0.160
const HIGH := 0.235
const RECOVER := 0.270
const INSERT := 0.345
const STOWED := 0.380
const DURATION := 0.450
# Source pixels in field_knife.png, measured from the left edge of each cell.
const GRIP := Vector2(6,8)
const GUARD_END := 15.0
const EDGE_END := 34.0
const TIP := (EDGE_END-GRIP.x)*0.5
const MOUTH := (GUARD_END-GRIP.x)*0.5

static func belt(p: Body) -> Vector2:
	return p.hip.lerp(p.chest,0.15)+Vector2(0.85,0.15)

static func sheath_angle(p: Body) -> float:
	# The pouch flattens against the belt on the ground during a roll.
	return -PI+0.65*smoothstep(3.0,12.0,p.hip.y)

static func exposed(t: float) -> float:
	return smoothstep(DRAW,FREE,t)*(1.0-smoothstep(INSERT,STOWED,t))

static func stroke_time(t: float, contact: bool) -> float:
	# On contact the blade catches for two frames. Movement and enemies
	# keep their own clocks and the weapon is ready again at the same time.
	if contact and t>=HIT and t<HIGH:
		return remap(maxf(t,HIT+0.030),HIT+0.030,HIGH,HIT,HIGH)
	return t

static func animate(p: Body, t: float, low: float) -> void:
	var hold := smoothstep(0,DRAW,t)*(1.0-smoothstep(STOWED,DURATION,t))
	var load_leg := smoothstep(0,FREE,t)*(1.0-smoothstep(SWEEP,HIT+0.025,t))
	var thrust := smoothstep(FREE,HIT,t)*(1.0-smoothstep(RECOVER,INSERT,t))
	var up := smoothstep(HIT,HIGH,t)*(1.0-smoothstep(RECOVER,INSERT,t))
	var return_low := smoothstep(RECOVER,INSERT,t)*(1.0-smoothstep(STOWED,DURATION,t))
	var dip := (3.2*load_leg+1.25*return_low)*(1.0-low)
	var weight_shift := Vector2(-1.15*load_leg+1.6*thrust, -dip)
	p.hip += weight_shift
	for leg in p.legs:
		leg[0] += weight_shift
		leg[1] = Body.joint(leg[0],leg[2],11.32,11.45,1)
	var lean := Vector2(1.0*load_leg+2.15*thrust-1.6*up,-dip-1.6*load_leg+1.1*up)
	p.chest += lean
	p.head += lean+Vector2(0.9*load_leg,-0.8*load_leg)
	p.tilt = lerp_angle(p.tilt,0.28+0.26*load_leg-0.36*up,hold)

	# The hilt slides along the pouch until the tip clears its mouth.
	var rest := sheath_angle(p)
	var hand := belt(p)-Vector2.RIGHT.rotated(rest)*(TIP-MOUTH)*exposed(t)
	var angle := rest
	var shoulder := p.chest+Vector2(-0.7+1.0*thrust,-0.45)
	if t>=FREE and t<INSERT:
		var sweep := smoothstep(SWEEP,HIT,t)
		var lift := smoothstep(HIT+0.007,HIGH,t)
		var arc := smoothstep(FREE,SWEEP,t)*(1.0-smoothstep(RECOVER,INSERT,t))
		var bottom := Vector2(9.3,-11.7+3.8*low)
		var high := Vector2(8.4+3.8*low,12.0-8.7*low)
		var fist := bottom.lerp(Vector2(15.65,-1.2),sweep).lerp(high,lift)
		fist.x += 1.65*sin(PI*lift)
		hand = hand.lerp(shoulder+fist,arc)
		var slash := lerpf(-0.96+0.42*low,0.035,sweep)
		angle = lerpf(rest,lerpf(slash,1.08-0.73*low,lift),arc)

	p.blade = t>=DRAW and t<STOWED
	p.gun = t<0.05 or t>STOWED+0.01
	p.weapon_angle = angle if p.blade else lerp_angle(p.weapon_angle,-1.24,hold)
	p.lead_hand = p.lead_hand.lerp(hand,hold)
	p.reach(1,p.arms[1][0].lerp(shoulder,hold),p.lead_hand)
	var support := p.chest+Vector2(2.0-1.4*thrust,0)
	var off_hand := support+Vector2(4.4-11.0*thrust,-9.8+2*up)
	p.reach(0,p.arms[0][0].lerp(support,hold),p.arms[0][2].lerp(off_hand,hold))
