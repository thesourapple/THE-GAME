extends RefCounted

enum { FREE, LEAVING, COVER, REVEAL, ENTERING, LOOK }
const HALF := 0.46
const LOOK_TIME := 0.38
var phase := FREE
var elapsed := 0.0
var direction := Vector2.RIGHT
var destination := Vector2.ZERO

func busy() -> bool:
	return phase!=FREE

func outside(point: Vector2, side: Vector2, layout=null) -> Vector2:
	if layout and side.x!=0 and layout.cuts!=Vector4.ZERO:
		return Vector2(layout.left-40 if side.x<0 else layout.right+40,point.y)
	if side.x!=0:
		return Vector2(-24 if side.x<0 else 664,point.y)
	return Vector2(point.x,-24 if side.y<0 else 364)

func face(room) -> void:
	room.aim=direction
	room.heading=direction
	room.update_hand()

func depart(room) -> void:
	direction=room.encounter.layout.outward()
	destination=outside(room.encounter.layout.exit,direction,room.encounter.layout)
	phase=LEAVING
	face(room)

func arrive(room, travel: Vector2) -> void:
	direction=travel
	destination=room.encounter.layout.start
	room.hero=outside(destination,-direction,room.encounter.layout)
	phase=ENTERING
	face(room)

func tick(room,dt: float) -> void:
	elapsed+=dt
	match phase:
		LEAVING,ENTERING:
			var old: Vector2=room.hero
			room.hero=old.move_toward(destination,room.HERO_SPEED*dt)
			room.moving=true
			var step: float=room.walk_cycle+old.distance_to(room.hero)/room.STEP_LENGTH
			if floori(step)!=floori(room.walk_cycle):room.sound("step")
			room.walk_cycle=fposmod(step,2.0)
			if room.hero==destination:
				room.moving=false
				phase=COVER if phase==LEAVING else LOOK
				elapsed=0
		COVER:
			if elapsed>=HALF:
				if room.stage+1==room.route.size():
					room.finished=true
				else:
					room.stage+=1
					room.enter_glade()
					arrive(room,direction)
				phase=REVEAL
				elapsed=0
		REVEAL:
			if elapsed>=HALF:
				phase=FREE if room.finished else ENTERING
				elapsed=0
		LOOK:
			if elapsed>=LOOK_TIME:
				phase=FREE
				elapsed=0

# Foreground branches occlude the traveller as they cross the forest edge.
func draw_trees(room) -> void:
	if room.solo:return
	var layout=room.encounter.layout
	if room.encounter.clear_time>0:
		var tint: Color=layout.tint
		tint.a=smoothstep(0,0.3,room.encounter.clear_time)
		trees(room,layout.exit,layout.outward(),tint)
	elif phase in [ENTERING,REVEAL,LOOK]:
		var tint: Color=layout.tint
		if phase==LOOK:tint.a=1.0-smoothstep(0,LOOK_TIME,elapsed)
		trees(room,layout.start,-direction,tint)

func trees(room,point: Vector2,side: Vector2,tint: Color) -> void:
	var edge := outside(point,side,room.encounter.layout)-side*29
	if side.y>0:edge.y=321
	for i in range(-2,3):
		var base := edge+Vector2(side.y,side.x)*i*21
		base.y+=17+absi(i)*6
		if side.y!=0:base.y+=side.y*(9 if i==0 else -5)
		if side.x!=0:base.x+=side.x*(9 if i==0 else -4)
		var height := 42+absi(i)*6
		room.draw_rect(Rect2(base.x-2,base.y-10,5,10),Color("#272121")*tint)
		for y in range(0,height,2):
			var width := 1+floori(y*0.23)+(y%12)/3.0
			var a := base+Vector2(0,y-height-6)
			var shade := Color("#192728").lerp(Color("#2b4040"),(y%12)/16.0)*tint
			room.draw_rect(Rect2(a.x-floorf(width),a.y,ceilf(width)*2,2),shade)
			room.draw_rect(Rect2(a.x,a.y,ceilf(width),2),shade.darkened(0.24))

func draw_cover(room) -> void:
	if phase!=COVER and phase!=REVEAL:return
	# In local coordinates the leading edge always travels from right to left.
	var horizontal := direction.x!=0
	var length := 640 if horizontal else 360
	var span := 360 if horizontal else 640
	var t := clampf(elapsed/HALF,0,1)
	var closing := phase==COVER
	var edge := roundi(lerpf(length+48,-48,smoothstep(0,1,t)))
	var shade: Color=room.route[room.stage].tint
	room.draw_set_transform(Vector2(320,180),direction.angle())
	var sign_x := 1 if closing else -1
	var origin := Vector2(edge-length*0.5,-span*0.5)
	var depth := length-edge if closing else edge
	if depth>0:
		room.draw_rect(Rect2(origin.x if closing else -length*0.5,origin.y,depth,span),Color("#162324")*shade)
	for layer in 4:
		for row in range(-1,ceili(span/18.0)+2):
			var k := row*73+layer*47+101
			var p := origin+Vector2(sign_x*(layer*20+k%19-9),row*18+k%11)
			var leaf := Color("#314342").darkened(0.14*layer+0.02*(k%5))*shade
			for i in range(-5,6):
				var w := (3+k%2)*(6-absi(i))
				var x := i*(2 if k%2 else -2)
				room.draw_rect(Rect2(p.x+x-w,p.y+i*3,2*w,3),leaf)
				room.draw_rect(Rect2(p.x+x,p.y+i*3,2,3),leaf.lightened(0.045))
	# Fade into the forest shadow along the direction of travel.
	for i in range(0,maxi(depth,0),6):
		var x := origin.x+i if closing else origin.x-i-6
		room.draw_rect(Rect2(x,origin.y,6,span),Color(0,0,0,smoothstep(0,154,i)))
	room.draw_set_transform(Vector2.ZERO)
	var darkness := smoothstep(0.58,0.96,t if closing else 1.0-t)
	room.draw_rect(Rect2(0,0,640,360),Color(0,0,0,darkness))
