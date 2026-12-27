extends "res://tests/repair_test.gd"

const Preview := preload("res://tests/workshop_preview.gd")

func check_pan() -> void:
	var pixels: SubViewport = g.get_viewport()
	check(pixels.size_2d_override==Vector2i(384,216) and pixels.size_2d_override_stretch,
			"preserve gameplay coordinates at display resolution")
	check(pixels.get_parent().stretch_shrink==1 and g.landscape.bay.size==pixels.size,
			"same render grid for the street and the workshop")
	check(pixels.get_parent().scale*Vector2(pixels.size)==Vector2(1920,1080),
			"window fitting preserves the full area under the HUD")
	var start: float = g.camera
	var armed: bool = g.hero.armed
	var mouse: bool = g.using_mouse
	g.using_mouse = true
	g.hero.armed = true
	# At walking speed the camera moves less than one gameplay pixel.
	# Test a pair of positions that would collapse under whole-pixel rounding.
	for dx in [0.15,0.45]:
		g.camera = start+dx
		g.redraw_stage()
		g.landscape.bay.sync(g.camera,0,0,g.hero)
		check(is_equal_approx(g.position.x,-g.camera) and is_equal_approx(g.landscape.cam,g.camera),
				"keep fractional camera displacement in both 2D layers")
		check(is_equal_approx(g.landscape.bay.eye.position.x,g.camera+192),
				"align depth camera with 2D actors")
		check(is_equal_approx(g.target().x,g.cursor.x+g.camera),"cursor stays over target during pan")
	g.using_mouse = mouse
	g.hero.armed = armed
	g.camera = start
	g.redraw_stage()

func check_signs() -> void:
	var art = g.landscape
	var start: float = g.camera
	var plate: Rect2 = art.Passages.PLATE
	for key in g.GATES:
		var x: float = g.GATES[key]
		var wall = art.bay.passages.walls[key]
		for off: float in [-175,-78.5,-40,-8,-7,-1,0,1,7,8,40,78.5,175]:
			art.bay.align_camera(x+off)
			var corners: PackedVector2Array = wall.panel_corners(plate)
			var span := corners[1].x-corners[0].x
			var a: Vector2 = wall.face_point(wall.hinge)
			var b: Vector2 = wall.face_point(wall.jamb)
			var expected := absf(b.x-a.x)
			check(absf((corners[0].x+corners[1].x-a.x-b.x)*0.5)<0.001,
					key+" plaque stays centred on the visible lintel")
			check(absf(span-expected*0.9)<0.001,key+" plaque stays inside the frame as it turns")
			check(maxf(corners[2].y,corners[3].y)<wall.center.y-art.Passages.Partition.HEIGHT-3,
					key+" sign clears the opening")
			if absf(off)<=art.Passages.Partition.HALF_WIDTH:
				check(absf(span)<0.001,key+" no floating sign over the cut end")
			else:
				check(span>0 and (corners[1].y-corners[0].y)*off>0,key+" both faces read left to right")
			if absf(off)>=78:
				check(span*3>=52,"preserve all text columns at 3x from the aisle")
			var stop: Vector2 = wall.surface_at(art.Passages.CASING_Z,0)
			var rim: Vector2 = wall.face_point(wall.cut)
			check(absf(stop.x-b.x)<=absf(rim.x-b.x)*0.1+0.001,
					key+" jamb covers only its trim on the wall face")
			if absf(off)>=60:
				var offset: float = wall.leaf_offset(wall.jamb)
				var handle: Vector2 = wall.hinge.lerp(wall.jamb,0.80)
				handle.x += offset*art.Passages.Partition.scale_at(handle)
				check((handle.x-b.x)*off>0,key+" handle clears the front jamb")
	art.bay.align_camera(start+192)

func check_walk_lane() -> void:
	var old_hero: Vector2 = g.hero.position
	var old_clerk: Vector2 = g.clerk.position
	for key in g.GATES:
		var x: float = g.GATES[key]
		var wall = g.landscape.bay.passages.walls[key]
		var middle: Vector2 = wall.hinge.lerp(wall.jamb,0.5)
		for actor in [g.hero,g.clerk]:
			var other = g.clerk if actor==g.hero else g.hero
			other.position.x = x-100
			for direction: float in [-1.0,1.0]:
				actor.position.x = x-direction*31
				g.door_open[key] = false
				g.hinges[key] = 0.0
				check(g.reachable_x(actor,direction*70)==x-direction*g.DOOR_GAP,
						key+" blocks both actors at the same sill")
				g.door_open[key] = true
				g.hinges[key] = 1.0
				g.move_body(actor,direction*31)
				check(actor.position==middle,key+" actor passes through centre")
				if actor==g.hero:
					check(is_equal_approx(g.camera_goal()+192,x),key+" camera faces the threshold at rest")
				g.move_body(actor,direction*31)
				check(actor.position==middle+Vector2.RIGHT*direction*31,key+" clear on opposite side")
			g.door_open[key] = false
			g.hinges[key] = 0.0
	g.hero.position = old_hero
	g.clerk.position = old_clerk

func check_store() -> void:
	Preview.configure_store(g)
	check(g.on_highway and not g.inside and g.hero.has_knife and not g.hero.armed,
			"start at the pumps with the tutorial loadout")
	check(g.checkpoints.path=="" and g.checkpoints.latest.x==1324,"isolated forecourt checkpoint")
	check(g.route.items.has("fuel") and not g.pack.has("tools"),"keep all pickups on site")
	go(g.ENTRY)
	use_at("shop",95)
	check(g.inside and g.checkpoints.latest.key=="store" and g.checkpoints.path=="",
			"cross the threshold without writing a save")
	check_pan()
	check_signs()
	check_walk_lane()
	for id in ["water","cache"]:
		var stored: Array = g.route.items[id].duplicate()
		var bases := {"water":7,"can":6,"ammo":5}
		for kind in bases:
			g.route.items[id][4] = kind
			check(g.route.pickup_anchor(id).y+bases[kind]==130,"rest "+kind+" on the worktop")
		g.route.items[id] = stored
	var art = g.landscape
	check(g.station.darkness("shop",g.hero.position.x)==0 and g.station.darkness("stock",g.hero.position.x)>0.8 and g.station.darkness("bay",g.hero.position.x)>0.8,
			"only the entrance is lit on the first visit")
	var shop = g.station.by_id.shop
	check(shop.boxes.size()==2,"two front displays in the shop")
	for shelf in shop.boxes:
		var x: float = shop.world_x(shelf.body.get_center().x)
		g.camera = x-192
		g.redraw_stage()
		var front: Rect2 = shelf.plane(shop.left,g.camera+192,shelf.front_z)
		var back: Rect2 = shelf.plane(shop.left,g.camera+192,shelf.back_z)
		check(is_equal_approx(front.get_center().x,back.get_center().x) and front.size.x>back.size.x,
				"end cap faces camera at the centre of each aisle")
		for dir in [-1,1]:
			g.camera = x-192+dir*80
			g.redraw_stage()
			front = shelf.plane(shop.left,g.camera+192,shelf.front_z)
			back = shelf.plane(shop.left,g.camera+192,shelf.back_z)
			check((back.get_center().x-front.get_center().x)*dir>0,"show the correct shelf side")
	# The last shelf can pass over the clerk before he wakes up.
	var at: float = g.clerk.position.x
	check(art.cover_alpha(at-5,at+5,true)<0.3 and art.cover_alpha(at-5,at+5)>0.9,
			"show a resting infected only through store fixtures")
	g.damage(g.clerk,100,false)
	advance(30)
	check(art.cover_alpha(at-40,at+40,true)<0.3,"keep the fall visible after a lethal hit")
	advance(37)
	var during: float = art.cover_alpha(at-40,at+40,true)
	check(during>0.3 and during<0.9,"fade the shelf back in gradually")
	advance(28)
	check(art.cover_alpha(at-40,at+40,true)>0.9,"restore shelf opacity once the body settles")
	g.camera = g.camera_goal()
	g.redraw_stage()
	go(203)
	check(art.cover_alpha(193,219,true)<0.2,"reveal player behind merchandise")
	go(252)
	use_at("gun",1)
	advance(25)
	check(g.hero.armed,"take sidearm from the open case")
	for id in ["stock","bay"]:
		go(g.GATES[id]-13)
		check(g.station.darkness(id,g.hero.position.x)>0.8 and art.Passages.Partition.half_extent(art.bay.passages.walls[id].cut)*2>15,
				"closed "+id+" has a visible door and obscures the next room")
		g.hinges[id] = 0.45
		check(g.station.darkness(id,g.hero.position.x)>0.1 and g.station.darkness(id,g.hero.position.x)<0.8,"reveal "+id+" gradually")
		g.hinges[id] = 0.0
		use_at(id)
		check(g.near()!=id and g.shut(id),"hide close prompt while "+id+" is swinging open")
		advance(22)
		check(g.station.darkness(id,g.hero.position.x)==0,"opening the door reveals "+id)
	go(793)
	check(g.near()=="tools" and g.checkpoints.path=="","reach tools from the pumps")
	check(g.rooms_seen.has_all(["shop","stock","bay"]),"record all three visits")
	g.door_open.bay = false
	g.hinges.bay = 0.0
	g.save_point("test_rooms")
	g.checkpoints.restore(g)
	check(g.rooms_seen.has_all(["shop","stock","bay"]) and g.station.darkness("stock",g.hero.position.x)==0,
			"explored rooms stay visible after closing a door and restoring the checkpoint")
	g.checkpoints.latest.erase("rooms_seen")
	g.checkpoints.restore(g)
	check(g.inside and g.door_open.stock and g.station.closed("bay") and g.hero.position.x==g.checkpoints.latest.x,
			"load an earlier checkpoint without room exploration data")

# In a rendered run compare the same patch of ground after a 64-unit pan.
# Leave out the actor sprites and moving shelf shadows by sampling the raw
# room viewport in the open strip between the fixtures.
func check_floor_pan() -> void:
	g.hero.visible = false
	g.clerk.visible = false
	for x in [300,587,955]:
		var shots: Array[Image] = []
		for dx in [220,156]:
			g.camera = x-dx
			g.redraw_stage()
			await process_frame
			await RenderingServer.frame_post_draw
			shots.append(g.landscape.bay.get_texture().get_image())
		var sx := shots[0].get_width()/384.0
		var sy := shots[0].get_height()/216.0
		var shift := roundi(64*sx)
		var error := 0.0
		var n := 0
		for y in [173,176,181,186,191,196]:
			var row := roundi(y*sy)
			for col in range(roundi(176*sx),roundi(264*sx)):
				var delta := shots[0].get_pixel(col,row)-shots[1].get_pixel(col-shift,row)
				error += absf(delta.r)+absf(delta.g)+absf(delta.b)
				n += 3
		check(error/n<0.01,"floor paint follows the walk lane at "+str(x))
	g.hero.visible = true

func run() -> void:
	var scene = Preview.Highway.instantiate()
	root.add_child(scene)
	g = scene.get_node("Frame/Pixels/Road")
	hud = scene.get_node("HUD")
	g.set_physics_process(false)
	hud.set_process_input(false)
	check_store()
	if DisplayServer.get_name()!="headless":
		await check_floor_pan()
	Preview.configure(g)
	check_pan()
	check(g.checkpoints.path=="" and g.checkpoints.latest.x==923,"isolated workshop checkpoint")
	check(g.inside and g.hero.visible and g.door_open.bay,"start in service bay")
	for id in g.repair.PARTS:
		check(g.pack.has(id) and not g.route.items.has(id),"single spare "+id)
	go(793)
	use_at("tools",1)
	advance(24)
	check(g.pack.has("tools"),"toolbox fits")
	ladder(1)
	go(1042)
	use_at("truck")
	use_at("fit_filter",60)
	use_at("fit_battery",67)
	go(930)
	use_at("pour",85)
	check(g.repair.complete(),"ready to lower")
	ladder(-1)
	go(903)
	use_at("release",45)
	advance(120)
	go(809)
	use_at("chain",86)
	go(961)
	use_at("depart",55)
	advance(400)
	check(g.finished and g.checkpoints.path=="","complete preview without disk writes")
	if DisplayServer.get_name()!="headless":
		if g.forest:
			g.forest.stop()
		scene.queue_free()
		await process_frame
		await create_timer(0.25).timeout
	print("Workshop: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
