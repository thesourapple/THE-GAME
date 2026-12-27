extends RefCounted

const Traffic := preload("res://side/traffic.gd")
const Partition := preload("res://side/partition.gd")
const SHEET := preload("res://side/traffic.png")
const SEDAN := Rect2(0,0,144,55)
const DOOR := Rect2(0,88,36,38)
const PICKUP := Rect2(152,0,134,56)
const VAN := Rect2(296,0,169,73)
const SHELL := Rect2(0,220,124,58)
const DRIVEWAY := Rect2(3199,112,108,51)
const BUS := Rect2(56,85,236,97)
const RAIL := Rect2(319,85,104,32)
const CASE := Rect2(319,131,66,27)
const CONE := Rect2(438,88,18,21)
const DIVIDER := Rect2(56,187,106,23)
const SPILL := Rect2(172,197,152,13)
const CAR_POS := Vector2(2727,110)
const BOX_LID := Rect2(0,155,24,4)
const VAN_HOOD := Rect2(0,144,32,5)

# The cars and their interaction points stay locked to the walking plane.
# Only the distant lane and objects on the near shoulder change scale.
func project(pos: Vector2,z: float,cam: float) -> Vector2:
	var eye := Vector2(cam+192,Partition.HORIZON)
	return eye+(pos-eye)*(Partition.FOCAL/(Partition.FOCAL-z))

func panel(canvas: Node2D,src: Rect2,pos: Vector2,tint := Color.WHITE) -> void:
	canvas.draw_texture_rect_region(SHEET,Rect2(pos,src.size),src,tint)

func background(canvas: Node2D,cam: float,light: Texture2D) -> void:
	var box := Rect2(project(Vector2(2845,69),-112,cam),BUS.size*Partition.FOCAL/(Partition.FOCAL+112))
	canvas.draw_texture_rect_region(SHEET,box,BUS,Color("#d4c8be"))
	# Sun through the trees softens only the far lane.
	var sun := Vector2(cam+130,83)
	canvas.draw_texture_rect(light,Rect2(sun-Vector2(130,67),Vector2(260,134)),false,Color(1.0,0.86,0.76,0.24))

func shade(canvas: Node2D,at: Vector2,width: float) -> void:
	var v := Vector2(width,0)
	var s := Vector2(14,6)
	canvas.draw_colored_polygon(PackedVector2Array([at+Vector2(-4,-2),at+v,at+v+s,at+s]),Color("#0d151e66"))
	canvas.draw_rect(Rect2(at-Vector2(0,3),Vector2(width,5)),Color("#0b121ddc"))

func lid(canvas: Node2D,src: Rect2,pivot: Vector2,rotation: float,side := 1,pin_y := 0.0) -> void:
	canvas.draw_set_transform(pivot,rotation,Vector2(side,1))
	panel(canvas,src,Vector2(-src.size.x,-pin_y))
	canvas.draw_set_transform(Vector2.ZERO)

func van(canvas: Node2D,opened: float) -> void:
	panel(canvas,VAN,Traffic.VAN_POS)
	# The back edge stays at the cowl. The stay follows the underside.
	var rotation := lerpf(-atan2(7.0,31.0),0.98,opened)
	if opened>0.15:
		var joint := Traffic.VAN_PIN+Vector2(-23,3).rotated(rotation)
		var base := Traffic.VAN_POS+Vector2(11,40)
		canvas.draw_line(base,joint,Color("#222835"),1.5)
		canvas.draw_line(base.lerp(joint,0.48),joint,Color("#b4b09f"),0.8)
	lid(canvas,VAN_HOOD,Traffic.VAN_PIN,rotation,1,1.0)
	canvas.draw_rect(Rect2(Traffic.VAN_PIN-Vector2(2,0),Vector2(4,2)),Color("#49515b"))
	canvas.draw_rect(Rect2(Traffic.VAN_PIN,Vector2.ONE),Color("#a0b8bb"))

func sedan_door(canvas: Node2D,cam: float,opened: float) -> void:
	var origin := CAR_POS+Vector2(65,5)
	if opened<=0:
		panel(canvas,DOOR,origin)
		return
	var hinge := origin+Vector2(DOOR.size.x,0)
	var height := Vector2(0,DOOR.size.y)
	var reach := DOOR.size.x*cos(1.14*opened)
	var z := DOOR.size.x*sin(1.14*opened)
	var a := project(hinge-Vector2(reach,0),z,cam)
	var b := project(hinge+height-Vector2(reach,0),z,cam)
	if absf(hinge.x-a.x)>0.65:
		var tint := Color.WHITE.lerp(Color("#bec5d4"),opened)
		Partition.textured_quad(canvas,PackedVector2Array([a,hinge,hinge+height,b]),DOOR,tint,SHEET)
	canvas.draw_line(a,b,Color("#1c2c3b"),1.4)

func alarm(canvas: Node2D,g) -> void:
	if Traffic.armed(g.district.flags):
		var led := CAR_POS+Vector2(92,17)
		var pulse := fposmod(g.age,1.1)<0.34
		canvas.draw_rect(Rect2(led,Vector2(2,1)),Color("#ff6432") if pulse else Color("#843532"))
		if pulse:
			canvas.draw_texture_rect(g.landscape.sunlight,Rect2(led-Vector2(4,4),Vector2(10,9)),false,Color(1,0.24,0.12,0.76))
	elif g.crowd.alarm>0 and int(g.crowd.alarm*4)%2==1:
		for offset in [Vector2(6,26),Vector2(136,27)]:
			var p: Vector2 = CAR_POS+offset
			canvas.draw_texture_rect(g.landscape.sunlight,Rect2(p-Vector2(27,22),Vector2(54,44)),false,Color(1,0.58,0.23,0.8))
			canvas.draw_rect(Rect2(p-Vector2(3,1),Vector2(6,2)),Color("#ffdf7f"))

func draw(canvas: Node2D,g,active: String) -> void:
	var angle: Dictionary = g.district.traffic.angle
	for pair in [[2740,118],[2896,103],[3045,131]]:
		shade(canvas,Vector2(pair[0],164),pair[1])
	panel(canvas,SPILL,Vector2(2953,165),Color(0.86,0.89,0.93,0.84))
	# The stripped shell rests in the driveway, behind the van.
	canvas.draw_texture_rect_region(SHEET,DRIVEWAY,SHELL,Color("#e1d8cf"))
	panel(canvas,SEDAN,CAR_POS)
	sedan_door(canvas,g.camera,angle.wreck)
	lid(canvas,Rect2(0,135,36,4),CAR_POS+Vector2(104,18),0.06-0.94*angle.terminal,-1)
	alarm(canvas,g)
	panel(canvas,PICKUP,Traffic.BOX_POS)
	lid(canvas,BOX_LID,Traffic.BOX_PIN,1.24*angle.bed_box,1,BOX_LID.size.y)
	van(canvas,angle.donor)
	for site in [[2731,0],[2860,1],[3003,2],[3179,0],[3283,2]]:
		panel(canvas,Rect2(317+site[1]*34,171,34,15),Vector2(site[0],151))
	if active in Traffic.STOPS and g.holding=="" and not Traffic.opened(active,g.district.flags):
		var shine := maxf(0,cos(g.age*4.0))
		var p := Traffic.handle(active)
		canvas.draw_rect(Rect2(p-Vector2(2,0),Vector2(5,1)),Color("#ffefc4",0.52+0.48*shine))
		canvas.draw_rect(Rect2(p-Vector2(0,2),Vector2(1,5)),Color("#fff7df",shine))

func tool(canvas: Node2D,g) -> void:
	if not Traffic.uses_wrench(g) or g.hold_sec<0.14:
		return
	var bolt := Traffic.handle(g.holding)
	var hand: Vector2 = g.hero.point(g.hero.pose.lead_hand)
	if bolt.distance_to(hand)>8.0:
		return
	var axis := (hand-bolt).normalized()
	var end := hand+axis*3.5
	var silver := Color("#dbdfd3")
	var steel := Color("#445262")
	canvas.draw_line(bolt,end,steel,2.3)
	canvas.draw_line(bolt,end,silver,1.1)
	canvas.draw_circle(bolt,2.0,silver)
	canvas.draw_circle(bolt,1.0,steel)
	canvas.draw_line(hand-axis*1.1,hand+axis*1.0,Color("#2f3536"),2.5)

func foreground(canvas: Node2D,cam: float,cover: Callable) -> void:
	for entry in [[RAIL,2689,154,64],[CONE,2802,161,55],[CASE,2862,153,51],
			[DIVIDER,2930,162,60],[CONE,3108,162,55],[RAIL,3154,154,64]]:
		var src: Rect2 = entry[0]
		var z: float = entry[3]
		var box := Rect2(project(Vector2(entry[1],entry[2]),z,cam),src.size*Partition.FOCAL/(Partition.FOCAL-z))
		if box.end.x<cam or box.position.x>cam+384:
			continue
		var alpha: float = cover.call(box.position.x,box.end.x,true)
		canvas.draw_texture_rect_region(SHEET,box,src,Color(0.86,0.85,0.9,alpha))
