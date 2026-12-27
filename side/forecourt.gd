extends RefCounted

# Same pinhole projection as the interior. Base geometry is anchored on
# the actor's plane so the doors, gate and fuel never drift off their prompts.
const FOCAL := preload("res://side/bay.gd").FOCAL
const ATLAS := preload("res://side/canopy_lip.png")
const Metrics := preload("res://side/world_grid.gd")
const Finish := preload("res://side/rooms/station_finish.gd")
const Detail := Finish.ATLAS
const Shop := preload("res://side/shop_detail.png")
const Apron := preload("res://side/station_apron.png")
const Partition := preload("res://side/partition.gd")
const FACE := preload("res://side/station_front.png")
const INK := Color("#0f1722")
const STEEL := Color("#304052")
const LIGHT := Color("#788491")
const SHADE := Color("#0d152261")
var eye := Vector2.ZERO
var canvas: Node2D

func at(x: float,y: float,z: float) -> Vector2:
	return eye+(Vector2(x,y)-eye)*(FOCAL/(FOCAL-z))

func quad(a: Vector2,b: Vector2,c: Vector2,d: Vector2,tint: Color) -> void:
	if absf((b-a).cross(d-a))>0.04:
		canvas.draw_colored_polygon(PackedVector2Array([a,b,c,d]),tint)

func face(x: float,y: float,z: float,w: float,h: float,tint: Color) -> void:
	var pos := at(x,y,z)
	canvas.draw_rect(Rect2(pos,at(x+w,y+h,z)-pos),tint)

func panel(src: Rect2,x: float,y: float,z: float,tint := Color.WHITE,scale_by := 1.0) -> void:
	var rect := Rect2(at(x,y,z),src.size*(scale_by*FOCAL/(FOCAL-z)))
	canvas.draw_texture_rect_region(ATLAS,rect,src,tint)

# The near and far edges of a slab meet the same posts. Only its visible
# faces are submitted. This also handles the reverse walk from the highway.
func slab(x: float,y: float,z: float,w: float,h: float,depth: float,paint: Color) -> void:
	var far_z := z-depth
	var side := x if eye.x<x else x+w
	if eye.x<x or eye.x>x+w:
		quad(at(side,y,z),at(side,y,far_z),at(side,y+h,far_z),at(side,y+h,z),
				paint*Color(0.64,0.68,0.76) if side==x+w else paint*Color(1.25,1.18,1.05))
	var edge := y if y>eye.y else y+h
	if y>eye.y or y+h<eye.y:
		quad(at(x,edge,z),at(x+w,edge,z),at(x+w,edge,far_z),at(x,edge,far_z),
				paint*Color(1.4,1.29,1.14) if edge==y else paint*Color(0.49,0.54,0.64))
	face(x,y,z,w,h,paint)

func flank(x: float,left: bool) -> void:
	if (eye.x<x)!=left or is_equal_approx(eye.x,x):
		return
	# Narrow strips keep the siding straight on the receding plane.
	for i in 12:
		var z := -10.0*i
		var u := (250.0-10*i if left else 140.0+10*i)/480.0
		var v := u+10.0/480.0
		if left:
			var temp := u
			u = v
			v = temp
		var a := at(x,52,z)
		var b := at(x,52,z-10)
		var c := at(x,167,z-10)
		var d := at(x,167,z)
		var uv := PackedVector2Array([Vector2(u,45.0/176.0),Vector2(v,45.0/176.0),
			Vector2(v,160.0/176.0),Vector2(u,160.0/176.0)])
		var shadow := Color(1.12,1.01,0.94) if left else Color(0.67,0.73,0.80)
		canvas.draw_polygon(PackedVector2Array([a,b,c,d]),PackedColorArray([shadow]),uv,ATLAS)

# The conduits stay flush. The meter housing stands out from the siding.
func utility_box(x: float,left: bool) -> void:
	var far := -73.0 if left else -86.0
	var near := far+39.0
	var front := x+(-5.4 if left else 5.4)
	var bottom := 140.0
	var top := bottom-49.0*Metrics.UNIT
	var a := at(front,top,far)
	var b := at(front,top,near)
	var c := at(front,bottom,near)
	var d := at(front,bottom,far)
	# The cabinet projects past the wall. Clip its return at the facade
	# only once the observer passes the corner.
	var outside := -1.0 if left else 1.0
	if (eye.x-x)*outside<=0.0:
		var visible := (b.x-x)*outside
		if visible<=0.0:
			return
		var roof := a if (a.x-x)*outside>0.0 else b.lerp(a,visible/maxf(0.00001,absf(a.x-b.x)))
		quad(roof,b,Vector2(x,b.y),Vector2(x,roof.y),Color("#a59d84"))
		cabinet_return(b,c,x,front,near,top,bottom)
		return
	# Cover the old painted enclosure, then cast down onto the same wall.
	quad(at(x,top-0.6,far-1),at(x,top-0.6,near+1),at(x,bottom+0.6,near+1),at(x,bottom+0.6,far-1),Color("#293941"))
	quad(at(x,top+1,far-4),at(x,top+1,near),at(x,bottom+4,near),at(x,bottom+4,far-4),Color("#080f1c99"))
	quad(a,b,at(x,top,near),at(x,top,far),Color("#a59d84"))
	if (eye.x-front)*outside>0.0 and absf(b.x-a.x)>0.04:
		var corners := PackedVector2Array([a,b,c,d] if left else [b,a,d,c])
		Partition.textured_quad(canvas,corners,Rect2(160,0,65,49),Color.WHITE if left else Color("#909dab"),Detail)
	cabinet_return(b,c,at(x,top,near).x,front,near,top,bottom)

func cabinet_return(b: Vector2,c: Vector2,edge: float,front: float,near: float,top: float,bottom: float) -> void:
	quad(b,Vector2(edge,b.y),Vector2(edge,c.y),c,Color("#263340"))
	canvas.draw_line(b,c,Color("#7f8277"),minf(absf(edge-b.x),Metrics.UNIT))
	for y in [top+4,bottom-6]:
		var p := at(front,y,near)
		var q := at(front,y+1.2,near)
		quad(p,Vector2(edge,p.y),Vector2(edge,q.y),q,INK)

func detail(src: Rect2,foot: Vector2,z: float,tint := Color.WHITE,atlas := Detail) -> void:
	var size := Metrics.size_of(src)*FOCAL/(FOCAL-z)
	var bottom := at(foot.x,foot.y,z)
	canvas.draw_texture_rect_region(atlas,Rect2(bottom-Vector2(size.x*0.5,size.y),size),src,tint)

func pump(x: float,y: float,z: float,left: bool,tint := Color.WHITE) -> void:
	var width := 48*Metrics.UNIT
	var height := 74*Metrics.UNIT
	# A steel return, visible from either end of the island.
	slab(x-width/2,y-height-4,z-0.1,width,height,10,Color("#753c32")*tint)
	slab(x-18,y-4,z-0.1,36,4,14,Color("#403a39")*tint)
	detail(Rect2(80 if left else 0,0,80,85),Vector2(x,y),z,tint)

func building() -> void:
	# A deeper service bay rises above the low wings.
	for x in [1457,1934]:
		flank(x,x==1457)
		utility_box(x,x==1457)
	slab(1662,28,0,166,44,105,STEEL)
	slab(1657,26,0,177,6,110,Color("#444b56"))
	canvas.draw_texture(FACE,Vector2(1040,0))
	# Long eaves, return posts and deep reveals. Sills and signs protrude
	# independently from the plane of the glazing.
	for pair in [[1449,210],[1829,111]]:
		var x: float = pair[0]
		var w: float = pair[1]
		face(x+8,67,0,w-16,13,SHADE)
		slab(x,62,19,w,6,22,STEEL)
		face(x,62,19,w,1,Color("#c07951"))
	for x in [1461,1648,1836,1924]:
		slab(x-3,68,12,7,98,12,Color("#263247"))
		face(x-2,69,12,1,88,LIGHT)
		slab(x-5,155,13,10,12,13,Color("#34363d"))
	for p in [[1467,40],[1553,92]]:
		var x: float = p[0]
		var width: float = p[1]
		slab(x,90,6,width,4,7,STEEL)
		face(x,94,0,width,6,SHADE)
		slab(x,136,9,width,4,9,Color("#714e40"))
		face(x,136,9,width,1,Color("#cc9d78"))
		# A sliver of evening sky shifts within each pane.
		var glint := x+clampf(12+(eye.x-x)*0.053,6,width-12)
		quad(Vector2(glint+5,96),Vector2(glint+11,96),Vector2(glint+1,118),
				Vector2(glint-5,118),Color("#f8ce972b"))
	panel(Rect2(272,46,79,41),1573,102,3)
	for x in [1530,1874]:
		Finish.entrance(canvas,x,166,Color("#406566") if x==1530 else Color("#834635"))
		face(x-19,100,0,38,8,SHADE)
		slab(x-21,99,5,4,67,6,STEEL)
		slab(x+17,99,5,4,67,6,STEEL)
		slab(x-24,95,19,48,4,20,Color("#525563"))
		face(x-24,95,19,48,1,Color("#d7bd93"))
		slab(x-22,165,12,44,3,20,Color("#454850"))
		face(x-18,167,12,35,1,INK)
	# The roof number sits flush over the original facade plate.
	detail(Rect2(307,382,135,45),Vector2(1541.5,66),0,Color.WHITE,Shop)
	# The smaller shop sign is fixed to the canopy, the upper sign to the workshop.
	slab(1497,76,11,67,16,11,STEEL)
	detail(Rect2(0,382,112,27),Vector2(1530.5,92.2),11,Color.WHITE,Shop)
	face(1692,65,0,117,6,SHADE)
	slab(1679,42,12,112,24,13,Color("#5b3a34"))
	detail(Rect2(116,382,187,40),Vector2(1735,66),12,Color.WHITE,Shop)
	slab(1674,74,17,121,9,19,Color("#394558"))
	face(1674,74,17,121,1,LIGHT)
	face(1677,80,17,114,2,INK)
	face(1685,87,0,99,6,SHADE)
	for x in [1661,1818]:
		slab(x,34,8,7,131,9,STEEL)
		face(x,36,8,1,122,LIGHT)
		slab(x-1,151,11,10,15,11,Color("#48414a"))
	panel(Rect2(404,14,65,36),1772,26,6)
	# Used tyres and a dumped crate, out of the shutter's path.
	face(1805,164,4,45,3,Color("#080d1799"))
	panel(Rect2(389,121,52,37),1800,130,5)
	panel(Rect2(276,141,82,23),1549,143,5)
	panel(Rect2(84,65,51,24),1613,144,7)
	detail(Rect2(0,90,100,46),Vector2(1946,167),2)
	panel(Rect2(5,64,74,25),1879,144,7)

func back_island() -> void:
	# Concrete under the second row runs up to the road, behind the shop.
	quad(at(1186,170,-142),at(1457,170,-142),at(1457,170,0),at(1186,170,0),Color("#383d3d"))
	for x in [1204,1268,1332,1396]:
		canvas.draw_line(at(x,170,-142),at(x,170,0),Color("#252c31"),0.7)
	quad(at(1215,170,-85),at(1449,170,-85),at(1457,170,-34),at(1235,170,-34),SHADE)
	# The old service island across the forecourt is half in shadow.
	slab(1215,165,-85,234,5,37,Color("#303735"))
	for x in [1247,1412]:
		slab(x,61,-94,11,104,12,STEEL)
		face(x+2,67,-94,2,94,Color("#596261"))
		slab(x-5,150,-90,21,15,23,Color("#353a40"))
	pump(1303,165,-78,false,Color(0.56,0.60,0.64))
	panel(Rect2(5,64,74,25),1260,144,-68)
	detail(Rect2(0,90,100,46),Vector2(1357,165),-63,Color(0.79,0.84,0.9))

func apron() -> void:
	# Underside of the forecourt roof with receding ribs and unlit tubes.
	slab(1204,50,41,269,14,164,Color("#393544"))
	for z in [-108,-64,-20,25]:
		slab(1207,64,z,263,3,4,STEEL)
	for x in range(1215,1470,37):
		slab(x,64,37,3,4,152,Color("#283042"))
	for x in [1281,1340,1420]:
		slab(x,67,8,31,3,13,INK)
		face(x+2,69,8,27,1,Color("#bbad8f"))
	slab(1225,166,5,196,4,40,Color("#49464a"))
	detail(Rect2(0,54,326,7),Vector2(1323,170.2),5,Color.WHITE,Apron)
	for x in [1258,1390]:
		slab(x-7,64,-15,14,102,17,STEEL)
		for i in 3:
			detail(Rect2(401+27*i,54,23,44),Vector2(x,90.4+26.4*i),-15,Color.WHITE,Apron)
		slab(x-12,64,-12,24,12,23,Color("#303b4b"))
		face(x-9,75,-12,19,1,LIGHT)
		pump(x,166,0,x==1258)
		detail(Rect2(332 if x==1258 else 366,54,32,32),Vector2(x,98),3,Color.WHITE,Apron)
	# The fascia and the apron below are closer than the columns.
	detail(Rect2(0,0,500,52),Vector2(1334,70.2),43,Color.WHITE,Apron)
	for x in [1230,1413]:
		detail(Rect2(228,0,18,50),Vector2(x+2,169),9)
	panel(Rect2(84,65,51,24),1260,144,7)
	detail(Rect2(0,136,46,8),Vector2(1359,173),0)

func draw(target: Node2D,cam: float) -> void:
	canvas = target
	eye = Vector2(cam+192,108)
	if eye.x<1715.0:
		back_island()
	building()
	if eye.x<1715.0:
		apron()
