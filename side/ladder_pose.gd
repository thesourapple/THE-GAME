extends RefCounted

const ATLAS := preload("res://side/climber.png")
const INK := Color("#111a1d")
const RUNG := 6.0
const TOP := 58.0
const TURN_AT := 0.29

# A hand and the opposite sole move together. Use the actual climb height
# for phase, so a pause or a reversal never slides a planted foot.
static func contact(rise: float, side: int, hand: bool) -> Vector2:
	# The left foot is on rung 1 at the end of the turn. The other
	# foot pushes off the floor. Alternate every 6 px of actual rise.
	var lead := (side<0)==hand
	var cycle := RUNG*2.0
	var u := (rise+1.0)/cycle + (0.0 if lead else 0.5)
	var step := smoothstep(0.09,0.49,fposmod(u,1.0))
	var level := (47.0 if hand else -1.0) + cycle*(floorf(u)-(0.0 if lead else 0.5))
	var start := maxf(0.0,level)
	var stop := 89.0 if hand else TOP
	var planted := lerpf(minf(start,stop),minf(level+cycle,stop),step)
	if not hand:
		planted = lerpf(planted,TOP,smoothstep(TOP-3.0,TOP,rise))
	var swing := sin(PI*step) if start<stop else 0.0
	return Vector2(side*((8.0 if hand else 4.0)+1.5*swing),rise-planted)

static func segment(c: Node2D, a: Vector2, b: Vector2, w: float, shade: Color) -> void:
	a = a.round()
	b = b.round()
	c.draw_line(a,b,INK,w+2)
	c.draw_line(a,b,shade,w)
	c.draw_line(a+Vector2.LEFT,b+Vector2.LEFT,shade.lightened(0.2),1)
	c.draw_rect(Rect2(a-Vector2(2,2),Vector2(4,4)),shade)

# Draw over the normal side pose only after the gun has reached the hip.
# The first and last few steps plant soles on the floor or deck instead.
static func paint(c, rise: float, grey: bool, turn: float) -> void:
	var yaw := smoothstep(TURN_AT,0.79,turn)
	var angle := rise*TAU/(RUNG*2)
	var leaning := sin(angle)
	var lift := (1.0-smoothstep(TOP-9,TOP,rise))*smoothstep(0,6,rise)
	var root := Vector2(1.3*leaning,-23.5+(1.4+0.63*cos(angle*2))*lift)
	var shoulder := root+Vector2(-leaning*0.65,-13.5)
	var hand := Color("#a0abaa") if grey else Color("#ee995e")
	for side: int in [-1,1]:
		var sign_x: int = side*c.face
		var turn_leg := smoothstep(0.33,0.93 if side<0 else 0.82,turn)
		var live: Array = c.pose.legs[1 if sign_x>0 else 0]
		var heel := contact(rise,side,false)
		var hip := root+Vector2(side*3,0)
		var lifted := smoothstep(0,10,-heel.y)
		var knee := hip.lerp(heel,0.47)+Vector2(side*(1.5+3.0*lifted),-lifted*2.6)
		hip = c.local_point(live[0]).lerp(hip,turn_leg)
		knee = c.local_point(live[1]).lerp(knee,turn_leg)
		heel = (c.local_point(live[2])+Vector2.DOWN*2.25).lerp(heel,turn_leg)
		var ankle := heel-Vector2(0,3)
		if grey:
			var pants := Color("#505f66").darkened(lifted*0.22)
			segment(c,hip,knee,5,pants)
			segment(c,knee,ankle,4,pants.darkened(0.20))
		else:
			var tint := Color.WHITE.darkened(lifted*0.17)
			c.bone(c.Tile.THIGH,c.local_point(hip),c.local_point(knee),11.45,tint)
			c.bone(c.Tile.SHIN,c.local_point(knee),c.local_point(ankle),11.45,tint)
		var shoe := Rect2(41,1,6,7) if lifted>0.55 else Rect2(33,1,6,6)
		c.draw_texture_rect_region(ATLAS,Rect2(heel.round()-Vector2(3,shoe.size.y),shoe.size),shoe)
	# Grip one rung before taking the other hand off the holster.
	for side: int in [-1,1]:
		var near: bool = side*c.face<0
		var live: Array = c.pose.arms[1 if near else 0]
		var taking := smoothstep(0.45 if near else 0.26,1.0 if near else 0.79,turn)
		var palm := contact(rise,side,true)
		var socket := shoulder+Vector2(side*6,0)
		var elbow := socket.lerp(palm,0.5)+Vector2(side*(5.0-1.9*lift),4.4)
		socket = c.local_point(live[0]).lerp(socket,yaw)
		palm = c.local_point(live[2]).lerp(palm,taking)
		elbow = c.local_point(live[1]).lerp(elbow,taking)+Vector2(side*sin(PI*taking)*4,0)
		if grey:
			segment(c,socket,elbow,5,Color("#788889"))
			segment(c,elbow,palm,3.5,Color("#56636b"))
		else:
			c.bone(c.Tile.UPPER,c.local_point(socket),c.local_point(elbow),8.45,Color.WHITE)
			c.bone(c.Tile.LOWER,c.local_point(elbow),c.local_point(palm),8.1,Color.WHITE)
		var grip := palm.round()
		c.draw_rect(Rect2(grip-Vector2(2,1),Vector2(4,3)),hand)
		c.draw_rect(Rect2(grip-Vector2(2,1),Vector2(4,1)),hand.lightened(0.26))
	# The turn has two distinct three-quarter silhouettes. Mirror only the
	# transition cells, so reversing on a rung cannot flip the pack or hands.
	var pose := 64 if turn<0.46 else 96 if turn<0.63 else 0
	var at := root.round()-Vector2(16,29)
	if grey:
		c.draw_texture_rect_region(ATLAS,Rect2(at+Vector2(7,0),Vector2(18,32)),Rect2(45,0,18,32))
	else:
		if pose!=0 and c.face<0:
			c.draw_set_transform(Vector2.ZERO,0,Vector2(-1,1))
			at.x = -at.x-32
		c.draw_texture_rect_region(ATLAS,Rect2(at,Vector2(32,32)),Rect2(pose,0,32,32))
		c.draw_set_transform(Vector2.ZERO)
