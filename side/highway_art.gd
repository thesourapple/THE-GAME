extends Node2D

const SKY := preload("res://side/horizon.png")
const FAR := preload("res://side/treeline.png")
const GROVE := preload("res://side/woodline.png")
const NEAR := preload("res://side/canopy.png")
const VERGE := preload("res://side/verge.png")
const STRIP := preload("res://side/lane.png")
const APPROACH := preload("res://side/approach.png")
const EAST := preload("res://side/east_verge.png")
const FENCE := preload("res://side/near_fence.png")
const CARGO := {
	"fuel":preload("res://side/fuel_tin.png"),
	"filter":preload("res://side/line_filter.png"),
	"battery":preload("res://side/start_battery.png")
}
const Forecourt := preload("res://side/forecourt.gd")
const SHOP_ART := preload("res://side/store_trim.png")
const Bay := preload("res://side/bay.gd")
const Passages := preload("res://side/rooms/passages.gd")
const TRIM := preload("res://side/bay_trim.png")
const RAIL := preload("res://side/rail.png")
const NEAR_RAIL := preload("res://side/rail_close.png")
const LOG := preload("res://side/fallen_end.png")
const SHELVES := [preload("res://side/aisle_one.png"),preload("res://side/aisle_two.png")]
const RAMP := preload("res://side/drum_ramp.png")
const HOOD := preload("res://side/hood.png")
const CAR := preload("res://side/wagon.png")
const BLOCK := preload("res://side/district_road.png")
const VAN := preload("res://side/outlander.png")
const BIKE := preload("res://side/bike.png")
const FIELD := preload("res://side/field_items.png")
const ROOMS := {
	"market":preload("res://side/room_market.png"),"home":preload("res://side/room_home.png"),
	"garage":preload("res://side/room_garage.png"),"plant":preload("res://side/room_plant.png")
}
const PICKUP := preload("res://side/station_pickup.png")
const OUTLINE := Color("#ffedbd")
const GLEAM := Color("#ffdb98")
const INK := Color("#0c191c")
const CUTOUT := preload("res://side/field_knife.png")
const RIDER := preload("res://side/actors/frames/rider.png")
const DRIVER := preload("res://side/actors/frames/driver.png")
const SURVIVOR := preload("res://side/survivor.png")
@onready var g = get_parent()
var cam := 0.0
var t := 0.0
var active := ""
var silhouettes := {}
var bay := Bay.new()
var exterior := Forecourt.new()
var traffic := preload("res://side/traffic_art.gd").new()
var sunlight := GradientTexture2D.new()
var steam: GradientTexture2D

# Cache the alpha edges once, including the handle and barrel of small items.
func _ready() -> void:
	bay.plan = g.station
	add_child(bay)
	sunlight.gradient = Gradient.new()
	sunlight.gradient.offsets = PackedFloat32Array([0.0,0.32,1.0])
	sunlight.gradient.colors = PackedColorArray([Color("#ffe5a4"),Color("#ffb16260"),Color("#ffad6200")])
	sunlight.fill = GradientTexture2D.FILL_RADIAL
	sunlight.fill_from = Vector2(0.5,0.5)
	sunlight.fill_to = Vector2(1,0.5)
	sunlight.width = 192
	sunlight.height = 192
	steam = sunlight.duplicate()
	steam.gradient = Gradient.new()
	steam.gradient.colors = PackedColorArray([Color("#f7ede2"),Color("#b5b7bb00")])
	steam.width = 36
	steam.height = 36
	for asset: Texture2D in [PICKUP,RAIL,SURVIVOR,CUTOUT,FIELD,VAN,BIKE,CAR,Forecourt.Apron]+CARGO.values():
		var source := asset.get_image()
		var mask := Image.create_empty(source.get_width(),source.get_height(),false,Image.FORMAT_RGBA8)
		for y in source.get_height():
			for x in source.get_width():
				if source.get_pixel(x,y).a>0.25:
					mask.set_pixel(x,y,OUTLINE)
		silhouettes[asset] = ImageTexture.create_from_image(mask)

func sprite(asset: Texture2D, at: Vector2, glow: bool, crop := Rect2(), scale_by := 1.0) -> void:
	if not crop.has_area():
		crop.size = asset.get_size()
	var box := Rect2(at,crop.size*scale_by)
	if glow:
		for shift in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			draw_texture_rect_region(silhouettes[asset],Rect2(at+shift,box.size),crop)
	draw_texture_rect_region(asset,box,crop)

func rect(x: float,y: float,w: float,h: float,c: Color) -> void:
	draw_rect(Rect2(x,y,w,h),c)

func frame(x: float,y: float,w: float,h: float,c: Color) -> void:
	draw_rect(Rect2(x+0.5,y+0.5,w,h),c,false,1)

func layer(texture: Texture2D, ratio: float, y: float, shift: float, tone: Color) -> void:
	var width := texture.get_width()
	var x := cam-fposmod(cam*ratio+shift,width)
	draw_texture(texture,Vector2(x,y),tone)
	if x+width<cam+384:
		draw_texture(texture,Vector2(x+width,y),tone)

func _draw() -> void:
	if not is_node_ready():
		return
	t = g.age
	active = g.near() if g.hero.hp>0 and g.ride>=g.DRIVE and not g.repair.leaving else ""
	if g.district.room!="":
		local_room()
	elif g.inside:
		interior()
	else:
		outdoors()
	ground_shadow()
	if g.hero.pickup_time>=0 and g.hero.pickup_time<0.15:
		item(g.hand_item,g.hero.pickup_target)
	for key in g.route.items:
		if g.repair.leaving:
			break
		var row: Array = g.route.items[key]
		if row[3]==g.area() and absf(cam+192-row[0].x)<225:
			item(row[4],g.route.pickup_anchor(key),key)
	for i in 23:
		var x := cam+fposmod(67*i+4*t-cam*0.82,384.0)
		var y := roundf(89+fposmod(31*i+sin(i*23+t*0.8)*5,73))
		rect(x,y,1,1,Color(GLEAM,0.18+0.17*sin(i+t*1.3)))

func outdoors() -> void:
	var sky_x := cam-18-cam*0.008
	draw_texture(SKY,Vector2(sky_x,0))
	rect(cam,172,384,44,Color("#35483c"))
	layer(FAR,0.23,7,148,Color(1.25,1.02,1.12,0.47))
	layer(GROVE,0.39,0,63,Color(1.36,1.04,1.07,0.22))
	# Backlight only the far trees. Place the low haze behind road signs,
	# the player and the fallen trunk so the route stays legible.
	var sun := Vector2(sky_x+148,72)
	draw_texture_rect(sunlight,Rect2(sun-Vector2(122,86),Vector2(244,172)),false,Color(1,1,1,0.44))
	layer(NEAR,0.61,0,119,Color.WHITE)
	draw_texture_rect(sunlight,Rect2(sun-Vector2(87,72),Vector2(174,144)),false,Color(1,1,1,0.14))
	draw_texture_rect(sunlight,Rect2(sun+Vector2(-177,2),Vector2(427,122)),false,Color(1,1,1,0.17))
	# A continuous road under the planks, including the checkpoint return view.
	var left := floorf(cam/710)*710
	for x in [left,left+710]:
		draw_texture_rect_region(STRIP,Rect2(x,161,710,55),Rect2(150,161,710,55))
	if cam<1060:
		draw_texture(APPROACH,Vector2.ZERO)
		road_shadows()
		sprite(RAIL,Vector2(848,130),absf(g.hero.position.x-g.RAIL)<32 and g.vault_time<0)
		draw_texture(RAMP,Vector2(g.RAMP_START-12,104))
	if cam<210:
		wagon()
	if cam+384>2550 and cam<3350:
		traffic.background(self,cam,sunlight)
	if cam>1675:
		draw_texture(EAST,Vector2(2060,0))
	if cam+384>=2700:
		east_street()
	if cam>650 and cam<2140:
		exterior.draw(self,cam)
		station_apron()
		match active:
			"shop": frame(1513,166-Forecourt.Metrics.DOOR,33,Forecourt.Metrics.DOOR,OUTLINE)
			"service": frame(1857,166-Forecourt.Metrics.DOOR,33,Forecourt.Metrics.DOOR,OUTLINE)
			"shutter": frame(1679,87,110,79,OUTLINE)
		if g.repair.open:
			rect(1685,87,99,78,INK)
			rect(1686,90,97,73,Color("#101f22"))
			for i in 3:
				rect(1695+i*18,118,9,45,Color("#17292a"))
			rect(1686,161,97,5,Color("#27393b"))
			if g.repair.leaving and g.district.ending=="pickup":
				moving_truck(Vector2(roundf(g.repair.road_x(g)),110))
			return
		# A narrow glazed row shows the actual cab behind the shutter.
		# It disappears below the sill as the lift descends.
		var offset := roundf(60*smoothstep(0,1,g.repair.level))
		rect(1697,102,74,18,INK)
		rect(1699,104,70,14,Color("#37323a"))
		for x in [1702,1721,1760]:
			rect(x,104,3,14,Color("#1e2530"))
		if offset<17:
			var crop := Rect2(6,maxf(0,6-offset*2),140,minf(28,34-offset*2))
			var size := crop.size*0.5
			draw_texture_rect_region(PICKUP,Rect2(Vector2(1699,118-size.y),size),
					Rect2(crop.position/Forecourt.Metrics.UNIT,crop.size/Forecourt.Metrics.UNIT),Color("#debca1"))
		for x in [1697,1721,1745]:
			rect(x,103,3,16,INK)
			draw_line(Vector2(x+4,111),Vector2(x+10,105),Color("#e1e8ee45"),2)
		rect(1697,118,74,2,Color("#1a202d"))
		rect(1696,120,76,1,Color("#787a79"))

func station_apron() -> void:
	# Pool of shade and long shadows on the player's side of the pumps.
	draw_polygon(PackedVector2Array([Vector2(1221,166),Vector2(1457,166),
			Vector2(1523,189),Vector2(1280,189)]),
			PackedColorArray([Color("#0a122369"),Color("#0a122371"),Color("#0a122322"),Color("#0a122348")]))
	for x in [1157,1258,1390,1461,1647,1810,1930]:
		var w := 17.0 if x<=1390 else 13.0
		draw_colored_polygon(PackedVector2Array([Vector2(x-w,166),Vector2(x+w,166),
				Vector2(x+w+40,181),Vector2(x-w+42,181)]),Color("#07111d4f"))

func local_room() -> void:
	var room: String = g.district.room
	draw_texture(ROOMS[room],Vector2.ZERO)
	if room=="market":
		for x in [132,366,588]:
			var start := Vector2(x,48)
			draw_polygon(PackedVector2Array([start,start+Vector2(33,0),start+Vector2(80,122),start+Vector2(-71,122)]),
				PackedColorArray([Color(GLEAM,0.13),Color(GLEAM,0.10),Color(GLEAM,0.01),Color(GLEAM,0.01)]))
	if room=="garage":
		sprite(BIKE,Vector2(370,121),active=="bike")
	elif room=="home":
		g.district.radio.paint(self,t,active=="host")
		for i in 6:
			rect(224+i*4,128,2,roundf(-4+sin(t*9+i)*3),Color("#afd78c"))
	elif room=="plant":
		rect(564,124,3,2,Color("#ec713b",0.55+0.45*sin(t*6)))
	match active:
		"out":frame(37,94,36,72,OUTLINE)
		"back":frame(692,94,36,72,OUTLINE)
		"log":frame(528,98,54,36,OUTLINE)

func east_street() -> void:
	draw_texture(BLOCK,Vector2(2700,0))
	if cam<traffic.DRIVEWAY.end.x:
		traffic.draw(self,g,active)
	rect(3580,4,3,3,Color("#ff7040",0.7+0.3*sin(t*4)))
	if not g.repair.leaving or g.district.ending!="van":
		if g.repair.leaving:
			draw_texture_rect(VAN,Rect2(3749,87,160,66),false,Color("#98ae9c"))
		else:
			sprite(VAN,Vector2(3741,94),active=="van")
	if not g.repair.leaving or g.district.ending!="wagon":
		if g.repair.leaving:
			draw_texture_rect(CAR,Rect2(4018,102,124,51),false,Color("#94a895"))
		else:
			sprite(CAR,Vector2(4012,109),active=="wagon")
	if active in ["garage","home","market","dock","plant"]:
		frame(g.district.ROAD[active][0]-18,94,36,72,OUTLINE)
	if g.repair.leaving and g.district.ending!="pickup":
		drive_east()

func drive_east() -> void:
	var id: String = g.district.ending
	var x := roundf(g.repair.road_x(g))
	# Pull into the near lane. The parked cars stay behind the driver.
	var near_lane := roundf(8*smoothstep(2.6,3.5,g.repair.time))
	draw_set_transform(Vector2(0,near_lane))
	var footprint: int = {"van":89,"bike":39,"wagon":66}[id]
	rect(x-footprint,164,footprint*2,5,Color("#071013c2"))
	var light := Vector2(x+64,138)
	var wheels := [x-44,x+41]
	var y := 154.0
	match id:
		"van":
			draw_texture(VAN,Vector2(x-89,97))
			draw_texture(DRIVER,Vector2(x+11,110),Color("#bdb8a4"))
			wheels = [x-55,x+54]
			light = Vector2(x+78,134)
		"bike":
			draw_texture(BIKE,Vector2(x-41,122))
			draw_texture(RIDER,Vector2(x-22,110))
			wheels = [x-25,x+25]
			light = Vector2(x+20,134)
			y = 155
		_:
			draw_texture(CAR,Vector2(x-68,112))
			car_driver(Vector2(x-68,112))
	for ax in wheels:
		var hub := Vector2(ax,y)
		var spoke := Vector2(5,0).rotated(x/11)
		draw_line(hub-spoke,hub+spoke,Color("#748584"))
	if g.repair.time>0.62:
		draw_polygon(PackedVector2Array([light,light+Vector2(130,-9),light+Vector2(125,35)]),
			PackedColorArray([Color(GLEAM,0.41),Color(GLEAM,0.0),Color(GLEAM,0.01)]))
	draw_set_transform(Vector2.ZERO)

func car_driver(origin: Vector2) -> void:
	# The upper edge of the door cuts off the lower body.
	draw_texture_rect_region(DRIVER,Rect2(origin+Vector2(68,13),Vector2(23,12)),Rect2(0,0,23,12),Color("#918b80"))

func wagon() -> void:
	var time: float = g.ride
	var moving := time<4.6
	var x := cam+37 if moving else 37.0
	var y := 114.0+roundf(sin(t*21)) if time<3.3 else 114.0
	rect(x+7,y+51,124,5,Color("#091a1cc9"))
	draw_texture(CAR,Vector2(x,y))
	if moving:
		for offset in [24,109]:
			var center := Vector2(x+offset,y+45)
			var spoke := Vector2.RIGHT.rotated(cam/10.0)*6
			draw_line(center-spoke,center+spoke,Color("#647374"))
	if time<=4.62:
		car_driver(Vector2(x,y))
	# Tinted cabin, seat and steering wheel appear only behind the opening.
	if g.wagon_swing()>0:
		rect(x+63,y+12,17,13,Color("#25373a"))
		draw_colored_polygon(PackedVector2Array([Vector2(x+63,y+12),Vector2(x+78,y+12),Vector2(x+94,y+25),Vector2(x+63,y+25)]),Color("#203337"))
		rect(x+62,y+25,33,16,Color("#101b20"))
		rect(x+65,y+18,6,15,Color("#18252a"))
		rect(x+66,y+31,13,4,Color("#38413b"))
		rect(x+84,y+23,11,7,Color("#172225"))
		draw_line(Vector2(x+84,y+22),Vector2(x+81,y+28),INK,2)
		rect(x+63,y+40,32,2,Color("#667168"))
		if time>=5.8:
			wagon_door(self)
	if time>2.22:
		for i in 18:
			var p := fposmod((t-2.22)*0.65+i/18.0,1)
			if p>(t-2.22)*0.65 and time<4.6:
				continue
			var drift := lerpf(110.0,28.0,smoothstep(3.0,4.6,time))
			var swirl := sin(i*4.1+p*5)*(2+p*7)
			var pos := Vector2(x+116+swirl-p*drift,y+23-p*55)
			var extent := Vector2(4+15*p,6+11*p)
			draw_texture_rect(steam,Rect2(pos-extent,extent*2),false,Color(1,1,1,0.38*(1-p)))

func wagon_door(canvas: Node2D) -> void:
	# Front hinge remains attached to the sill. The near edge swings towards
	# the camera. Leave the top of the open frame clear as the actor exits.
	var amount: float = g.wagon_swing()
	if amount<=0:
		return
	var hinge := Vector2(132,139)
	var arc := amount*1.22
	var span := Vector2(-roundf(33*cos(arc)),roundf(11*sin(arc)))
	var left := hinge+span
	var top := left+Vector2.UP*13
	var right := hinge+Vector2(roundf(-17*cos(arc)),-13+roundf(5*sin(arc)))
	var down := Vector2.DOWN*16
	var rim := PackedVector2Array([left,top,right,hinge,left])
	canvas.draw_colored_polygon(PackedVector2Array([left,top,right,hinge]),Color("#263b3e"))
	canvas.draw_line(top+Vector2.DOWN*2,right+Vector2.DOWN*2,Color("#466662"),2)
	canvas.draw_line(top+Vector2.DOWN*7,top.lerp(right,0.35)+Vector2.DOWN*3,Color("#435c5e"))
	canvas.draw_polyline(rim,Color("#131f20"),2)
	canvas.draw_line(top,right,Color("#98a28a"))
	canvas.draw_line(left+Vector2.UP*4,top,Color("#58695e"))
	canvas.draw_colored_polygon(PackedVector2Array([left,hinge,hinge+down,left+down]),Color("#324644"))
	for y in [1,3,10,15]:
		var offset: Vector2 = Vector2.DOWN*y
		canvas.draw_line(left+offset,hinge+offset,Color("#74806c") if y==1 else Color("#4e6357") if y==3 else INK,2 if y==3 else 1)
	canvas.draw_line(top,left+down,INK,2)
	canvas.draw_line(left.lerp(hinge,0.13)+Vector2.DOWN*5,left.lerp(hinge,0.32)+Vector2.DOWN*5,INK,2)
	canvas.draw_line(left.lerp(hinge,0.13)+Vector2.DOWN*4,left.lerp(hinge,0.32)+Vector2.DOWN*4,Color("#9a9d85"))

func ground_shadow() -> void:
	if not g.hero.visible or g.ride<5.02:
		return
	# Project on the support, independent of the actor's root and foot cycle.
	var pos: Vector2 = g.hero.position
	var y: float = g.FLOOR_Y
	# The ladder has no support plane under the boots between landings.
	var at_landing: bool = pos.y==g.landing_y if g.climbing else g.on_platform
	if at_landing:
		y = g.landing_y
	if not g.on_highway and g.drop<=0:
		y = g.road_y(pos.x)
	var h := clampf((y-pos.y)/42.0,0,1)
	if g.climbing:
		# Transfer the weight during the turn, reversed on the descent.
		h = smoothstep(0.0,0.85,g.hero.ladder_turn) if at_landing else smoothstep(0,36,y-pos.y)
		if h>=1.0:
			return
	var center := Vector2(pos.x,y)
	var size := lerpf(16.0,9.0,h)
	if g.inside and not g.on_platform and not g.climbing:
		var unit := Vector2(1.0,0.18)
		bay.passages.draw_contact(self,center,pos.x,unit*(size+3),Color(0.02,0.05,0.06,0.27))
		bay.passages.draw_contact(self,center,pos.x,unit*size*0.78,Color(0.01,0.03,0.03,0.55))
		return
	draw_set_transform(center,0,Vector2(1,0.18))
	draw_circle(Vector2.ZERO,size+3,Color(0.02,0.05,0.06,0.27*(1-h if g.climbing else 1-0.7*h)))
	draw_circle(Vector2.ZERO,size*0.78,Color(0.01,0.03,0.03,0.55*(1-h)))
	draw_set_transform(Vector2.ZERO)

func road_shadows() -> void:
	for shape in [
			[Vector2(586,163),Vector2(626,156),Vector2(681,166),Vector2(742,183),Vector2(775,198),Vector2(697,197),Vector2(651,178)],
			[Vector2(848,161),Vector2(867,162),Vector2(931,194),Vector2(885,196)]]:
		draw_colored_polygon(PackedVector2Array(shape),Color("#09151679"))
	draw_colored_polygon(PackedVector2Array([Vector2(621,162),Vector2(680,174),Vector2(761,190),Vector2(704,195)]),Color("#07151659"))
	rect(887,191,24,4,Color("#080f11ac"))

# Use the projected width of the solid part, excluding padding and shadows.
# Attacking enemies remain visible through the same foreground as the player.
func cover_alpha(left: float, right: float, reveal_resting := false) -> float:
	var x: float = g.hero.position.x
	var gap := maxf(left-x,x-right)
	var opacity := lerpf(0.19,1.0,smoothstep(0,25,gap))
	for e in g.foes:
		if not e.visible or (not reveal_resting and not e.awake):
			continue
		# Keep the impact and collapse readable, then restore the shelf.
		var recovery := 0.0
		if e.hp<=0:
			if not reveal_resting or not e.collapse or e.death>=1.4:
				continue
			recovery = smoothstep(0.85,1.4,e.death)
		var dx := maxf(left-e.position.x,e.position.x-right)
		var strength := maxf(recovery,smoothstep(0,16,dx))
		opacity = minf(opacity,lerpf(0.24 if reveal_resting else 0.38,1.0,strength))
	return opacity

func shop_front(canvas: Node2D) -> void:
	bay.draw_front(canvas,cam,g.hero.position.x,cover_alpha)

func front(canvas: Node2D) -> void:
	if g.district.room!="":
		if g.district.room=="market":
			for p in [200,449]:
				canvas.draw_texture(SHELVES[0],Vector2(p,105),Color(1,1,1,cover_alpha(p+5,p+72)))
		return
	if cam+384>2600 and cam<3370:
		traffic.foreground(canvas,cam,cover_alpha)
	if cam+384>2341 and cam<2447:
		var alpha := cover_alpha(2341,2447)
		canvas.draw_texture(FENCE,Vector2(2341,151),Color(1,1,1,alpha))
	if cam<210 and g.ride<5.8:
		wagon_door(canvas)
	if cam<790 and cam>240:
		# Keep the rear fork solid. Fade only the section projecting across
		# the actor so the branch never appears cut where the layers meet.
		var shade := Color(1,1,1,cover_alpha(684,751))
		var uv := PackedVector2Array([Vector2.ZERO,Vector2(0.5,0),Vector2(0.5,1),Vector2.DOWN])
		canvas.draw_polygon(PackedVector2Array([Vector2(645,84),Vector2(711,84),Vector2(711,204),Vector2(645,204)]),
				PackedColorArray([Color.WHITE,shade,shade,Color.WHITE]),uv,LOG)
		canvas.draw_texture_rect_region(LOG,Rect2(711,84,66,120),Rect2(66,0,66,120),shade)
	if cam<918 and cam>450:
		canvas.draw_texture(NEAR_RAIL,Vector2(848,130),Color(1,1,1,cover_alpha(869,903)))
	var x := cam-fposmod(cam*1.16+106,1028.0)
	for i in 2:
		canvas.draw_texture_rect_region(VERGE,Rect2(x+1028*i,181,1028,35),Rect2(1,181,1028,35))

func lift() -> void:
	var offset := roundf(60*smoothstep(0,1,g.repair.level))
	ladder(offset)
	controls()
	var truck_at: Vector2 = bay.workshop.anchors.pickup+Vector2(0,offset)
	if g.repair.leaving:
		moving_truck(truck_at)
		return
	sprite(PICKUP,truck_at,active in ["truck","depart"],Rect2(),Forecourt.Metrics.UNIT)
	if g.repair.level==0:
		rect(178,71,7,6,Color("#692931"))
		rect(179,72,5,4,Color("#a24233"))
		rect(183,73,1,2,Color("#442633"))
		if active=="pour":
			frame(177,70,9,8,OUTLINE)
	var base := Vector2(254,68)
	if g.hood_angle>0.0:
		# Opening reveals the ribbed block, a loose lead and empty tray.
		rect(254,68,32,7,INK)
		rect(258,69,12,4,Color("#42565a"))
		for i in 4:
			rect(259+i*3,69,1,4,Color("#859888"))
		rect(274,72,9,1,Color("#998b65"))
		rect(275,69,2,3,Color("#ca5936"))
		if g.repair.fitted.has("filter"):
			sprite(CARGO["filter"],Vector2(267,66),false,Rect2(),0.5)
		if g.repair.fitted.has("battery"):
			sprite(CARGO.battery,Vector2(274,65),false,Rect2(),0.5)
		if active.begins_with("fit_"):
			frame(266,64,20,11,OUTLINE)
		draw_set_transform(base+Vector2(g.GATES.bay,0),-g.hood_angle*1.08)
		draw_texture(HOOD,Vector2(-1,-2))
		draw_set_transform(Vector2(g.GATES.bay,0))
		if g.hood_angle>0.92:
			draw_line(Vector2(281,71),Vector2(270,44),Color("#9e9f87"))
	if absf(g.hero.position.x-g.LADDER)<22 and not g.climbing and offset==0 and not g.repair.lowering:
		for x in [92,118]:
			rect(x,75,1,93,OUTLINE)

func interior() -> void:
	bay.sync(cam,g.repair.shutter,roundf(60*smoothstep(0,1,g.repair.level)),g.hero,g.clerk)
	bay.draw_back(self,cam,active,bay_interior if cam+384>g.GATES.bay else Callable())
	Forecourt.Finish.entrance(self,g.station.anchors.shop_exit.x,166,Color("#406566"))
	if active=="shop":
		frame(g.station.anchors.shop_exit.x-17,166-Forecourt.Metrics.DOOR,33,Forecourt.Metrics.DOOR,OUTLINE)
	if active=="service":
		frame(g.station.anchors.bay_exit.x-17,167-Forecourt.Metrics.DOOR,33,Forecourt.Metrics.DOOR,OUTLINE)

func item(key: String, pos: Vector2,source := "") -> void:
	var x := pos.x
	var y := pos.y
	var glow := active==source and source!=""
	var border := OUTLINE if glow else INK
	if key in CARGO:
		var tex: Texture2D = CARGO[key]
		sprite(tex,(pos-tex.get_size()*0.5).round(),glow)
	match key:
		"tools","tube","jack","plugs","brake":
			var col: int = g.Pack.GOODS.keys().find(key)
			sprite(FIELD,pos-Vector2(13,10),glow,Rect2(32*col,0,32,24),0.82)
		"knife":
			sprite(CUTOUT,pos-Vector2(10,4),glow,Rect2(0,0,40,16),0.5)
		"gun":
			sprite(SURVIVOR,pos-Vector2(16,14),glow,Rect2(400,0,40,40),0.75)
			rect(x-3,y-4,9,1,Color("#bdc9b4"))
		"ammo","cache":
			if g.inside and pos==g.station.anchors.ammo:
				rect(x-8,y+5,17,1,Color("#392522"))
			rect(x-7,y-5,14,10,border)
			rect(x-6,y-4,12,8,Color("#ad5a34"))
			rect(x-6,y-4,12,2,Color("#ecc679"))
			for i in 3:
				rect(x-3+i*3,y-1,1,4,Color("#ffdf8d"))
		"can":
			var unit := Forecourt.Metrics.UNIT
			sprite(Forecourt.Apron,pos+Vector2(-7*unit,6-18*unit),glow,Rect2(100,64,14,18),unit)
		"water":
			rect(x-3,y-5,6,12,border)
			rect(x-2,y-4,4,10,Color("#5198ac"))
			rect(x-1,y-8,2,4,Color("#9bdfe4"))
			rect(x-1,y-2,2,5,Color("#caf4e8"))
		"kit":
			rect(x-8,y-6,16,12,border)
			rect(x-7,y-5,14,10,Color("#ab4939"))
			rect(x-1,y-3,2,6,Color.WHITE)
			rect(x-3,y-1,6,2,Color.WHITE)
	if glow or sin(t*3.2+x)>0.72:
		var p := pos-Vector2(0,12+roundf(sin(t*4)))
		rect(p.x-2,p.y,5,1,GLEAM)
		rect(p.x,p.y-2,1,5,GLEAM)
		rect(p.x,p.y,1,1,Color.WHITE)

func bay_interior() -> void:
	draw_set_transform(Vector2(g.GATES.bay,0))
	# A door on the near return and a tool chest at arm's reach.
	draw_texture_rect_region(TRIM,Rect2(391,80,46,88),Rect2(80,0,46,88))
	Forecourt.Finish.entrance(self,414,167,Color("#46586a"))
	rect(309,163,76,5,Color("#15131d77"))
	draw_texture_rect_region(TRIM,Rect2(307,91,76,76),Rect2(0,0,76,76))
	draw_texture_rect_region(SHOP_ART,Rect2(393,82,43,15),Rect2(338,216,43,15))
	# Grow from the expansion joint, with the roots overlapping the slab.
	draw_texture_rect_region(TRIM,Rect2(432,Bay.BOTTOM-20,41,24),Rect2(241,130,41,24))
	if "tools" in g.route.items:
		rect(bay.workshop.anchors.tools.x-14,166,28,3,Color("#19152266"))
	lift()
	draw_set_transform(Vector2.ZERO)

func ladder(offset: float) -> void:
	# The ladder slides into the floor as the platform descends.
	var top := roundf(75+offset*1.55)
	if top>162:
		return
	var unit := Forecourt.Metrics.UNIT
	var source := Rect2(110,90,44,minf(154,floorf((168-top)/unit)))
	var dst := Rect2(Vector2(105-22*unit,top),source.size*unit)
	draw_texture_rect_region(Forecourt.Detail,Rect2(dst.position+Vector2(1.8,1.2),dst.size),source,Color("#100e1699"))
	draw_texture_rect_region(Forecourt.Detail,dst,source)
	for x in [95,115]:
		rect(x-3,165,7,4,Color("#2d2c34"))
		rect(x-2,165,5,unit,Color("#ad9271"))

func controls() -> void:
	# Hand chain and manual pressure release work while the mains are down.
	for i in 19:
		var y := 81+3*i+fposmod(g.repair.shutter*33,3)
		rect(61,roundf(y),2,3,INK)
		rect(61,roundf(y),1,2,Color("#b8bd98"))
		rect(64,roundf(y),1,2,Color("#7e8e7c"))
	draw_circle(Vector2(62,79),6,Color("#181b21"))
	draw_circle(Vector2(62,79),4,Color("#ad6a37"))
	draw_circle(Vector2(62,79),2,Color("#333039"))
	rect(58,134,10,6,Color("#29222a"))
	rect(59,135,8,4,Color("#ba7631"))
	rect(59,135,8,1,Color("#f3c673"))
	if active=="chain":
		frame(58,116,10,24,OUTLINE)
	if g.repair.level<1:
		rect(149,121,15,20,INK)
		rect(150,122,13,18,Color("#405059"))
		rect(155,125,3,12,INK)
		var pull: float = clampf(g.hold_sec/g.hold_time(),0,1) if g.holding=="release" else g.repair.level
		rect(152,125+roundf(8*pull),9,4,Color("#d85a36"))
		if active=="release":
			frame(148,120,17,22,OUTLINE)

func in_hand(canvas: Node2D) -> void:
	if not g.Repair.FIT.has(g.holding):
		return
	var part: String = g.Repair.FIT[g.holding]
	var f: float = g.hold_sec/g.hold_time()
	var at: Vector2 = g.hero.point(g.hero.pose.lead_hand)
	var target: Vector2 = g.repair.targets[g.holding]
	var tilt := 0.0
	if part=="fuel":
		var pour := smoothstep(0.15,0.44,f)*(1.0-smoothstep(0.78,1.0,f))
		at = at.lerp(target+Vector2(11,-9),pour)
		tilt = -1.42*pour
	else:
		# Raise the part over the lip, then settle it in the engine bay.
		var tray := Vector2(target.x,69)
		at = at.lerp(tray,smoothstep(0.32,0.84,f))
		at.y -= 2.0*sin(PI*smoothstep(0.30,0.85,f))
	var tex: Texture2D = CARGO[part]
	var scale_by := (0.81 if part=="fuel" else 0.57)*smoothstep(0,0.18,f)
	canvas.draw_set_transform(at.round(),tilt,Vector2.ONE*scale_by)
	canvas.draw_texture(tex,-tex.get_size()*0.5)
	canvas.draw_set_transform(Vector2.ZERO)

func moving_truck(at: Vector2) -> void:
	var clock: float = g.repair.time
	var rolling := clock>2.55
	var glow := smoothstep(0.62,0.82,clock)
	var bounce := roundf(sin(t*26)) if rolling else 0.0
	rect(at.x+4,at.y+56,148,5,Color("#061011bd"))
	if glow>0:
		var light := at+Vector2(146,29)
		draw_polygon(PackedVector2Array([light,light+Vector2(124,-6),light+Vector2(136,34),light+Vector2(0,2)]),
			PackedColorArray([Color(GLEAM,0.33*glow),Color(GLEAM,0),Color(GLEAM,0.03*glow),Color(GLEAM,0.32*glow)]))
	sprite(PICKUP,at,false,Rect2(),Forecourt.Metrics.UNIT)
	# Driver sits behind the glass. The crop is contained inside the window.
	var cabin := Vector2(23,12-bounce)
	draw_texture_rect_region(DRIVER,Rect2(at+Vector2(73,10+bounce),cabin),Rect2(Vector2.ZERO,cabin),Color("#a9a68c"))
	rect(at.x+142,at.y+27,6,4,Color("#fff9c2",glow))
	rect(at.x+1,at.y+27,4,5,Color("#ff542e",glow))
	if rolling:
		for x in [24,125]:
			var wheel := at+Vector2(x,46)
			var spoke := Vector2(6,0).rotated(at.x/14)
			draw_line(wheel-spoke,wheel+spoke,Color("#829186"))
			draw_line(wheel-spoke.orthogonal(),wheel+spoke.orthogonal(),Color("#829186"))
		for i in 15:
			var tau := fposmod(2.6*clock+0.13*i,1.0)
			var dust := at+Vector2(-tau*69,54+sin(26*i)*3-tau*14)
			draw_circle(dust.round(),1+tau*4,Color("#958768",0.35*(1.0-tau)))
