extends "res://tests/repair_test.gd"

const Preview := preload("res://tests/traffic_preview.gd")

func start_queue() -> void:
	g.restart(true)
	g.checkpoints.path = ""
	g.crowd.clear()
	for actor in [g.lookout,g.scavenger,g.street]:
		actor.hp = 0
	g.select_actors()
	g.hero.position.x = 2712
	g.camera = g.camera_goal()
	g.note_left = 0

func inspect(x: int,id: String) -> void:
	g.hero.position.x = x
	use_at(id)
	advance(11)

func quiet_route() -> void:
	start_queue()
	go(2790)
	check(g.said.has("sedan_led") and g.near()=="wreck","warning before opening")
	key(KEY_F,true)
	advance(3)
	check(g.hero.weight>0.25,"alignment step moves the feet")
	advance(13)
	check(g.district.traffic.angle.wreck>0 and g.hero.reaching>0,"door opens with reach")
	key(KEY_F,false)
	advance(18)
	check(g.district.traffic.angle.wreck==0 and g.district.flags.is_empty(),"cancelled inspection resets")
	go(2842)
	key(KEY_F,true)
	advance(11)
	advance(1,1)
	key(KEY_F,false)
	advance(14)
	check(g.holding=="" and g.district.traffic.angle.terminal==0,"walking cancels")
	inspect(2854,"terminal")
	check(g.Traffic.armed(g.district.flags) and g.district.traffic.angle.terminal==1,"without tools only the bonnet opens")
	g.pack.add("tools")
	inspect(2854,"terminal")
	check(g.district.flags.has("disconnected") and g.pack.has("tools"),"disconnect without consuming tools")
	go(2812)
	use_at("wreck")
	check(g.crowd.alarm==0 and g.crowd.waves.is_empty() and g.pack.has("brake"),"quiet search")
	go(2902)
	use_at("bed_box")
	check(g.district.flags.has("box_open") and g.pack.items.size()==3,"box already looted")
	go(2960)
	use_at("loot_2960",1)
	check(not g.route.items.has("loot_2960"),"supply still reachable")
	go(3070)
	use_at("donor")
	check(g.pack.amount("plugs")==1 and g.pack.has("tools"),"remove plugs")
	g.save_point("traffic")
	g.checkpoints.restore(g)
	check(g.hero.position.x==g.checkpoints.latest.x and g.area()=="road","return to road")
	for panel in g.Traffic.STOPS:
		check(g.district.traffic.angle[panel]==1,"restored "+panel)
	inspect(3070,"donor")
	inspect(2812,"wreck")
	check(g.pack.amount("plugs")==1 and g.pack.amount("brake")==1 and g.crowd.alarm==0,"no duplicate drops or alarm on reload")

func alarm_route() -> void:
	start_queue()
	g.pack.add("tools")
	while g.pack.add("can",2):
		pass
	inspect(2812,"wreck")
	check(g.crowd.alarm>0 and g.crowd.waves.road.left==4,"opening first attracts four infected")
	check(not g.district.flags.has("brake") and g.district.traffic.angle.wreck==1,"cable left in open car")
	var before: float = g.crowd.alarm
	inspect(2854,"terminal")
	check(not g.district.flags.has("disconnected"),"too late to prevent alarm")
	g.pack.spend("can",48)
	inspect(2812,"wreck")
	check(g.pack.has("brake") and g.crowd.alarm<before,"can retry without another alarm")
	advance(115)
	check(g.crowd.groups.has("road") and g.crowd.groups.road.size()>0,"first arrival at the road entrance")
	# A limping arrival blocks its entrance longer than a runner.
	for frame in 570:
		if not g.crowd.waves.has("road"):
			break
		advance(1)
	check(g.crowd.groups.road.size()==4 and not g.crowd.waves.has("road"),"alarm wave is finite")
	start_queue()
	inspect(3070,"donor")
	check(not g.pack.has("plugs") and g.district.traffic.angle.donor==1,"tools required for plugs")
	g.pack.add("tools")
	while g.pack.add("can",2):
		pass
	inspect(3070,"donor")
	check(not g.district.flags.has("plugs"),"full pack keeps plugs available")
	g.pack.spend("can",48)
	inspect(3070,"donor")
	check(g.pack.has("plugs"),"second visit to van")
	g.district.traffic.restore({"alarm":true,"plugs":true})
	check(g.district.traffic.angle.wreck==1 and g.district.traffic.angle.donor==1,"old checkpoint compatibility")

func with_sidearm() -> void:
	start_queue()
	g.hero.armed = true
	g.ammo = 5
	g.using_mouse = true
	g.pack.add("gun")
	g.pack.add("tools")
	for pair in [[2869,"terminal"],[2786,"wreck"],[2922,"bed_box"],[3100,"donor"]]:
		var id: String = pair[1]
		g.hero.position.x = pair[0]
		g.camera = g.camera_goal()
		g.cursor = Vector2(15 if pair[0]<g.Traffic.handle(id).x else 345,107)
		key(KEY_F,true)
		advance(18)
		check(g.holding==id and not g.hero.pose.gun,"put gun away for "+id)
		advance(17)
		key(KEY_F,false)
		check(g.Traffic.opened(id,g.district.flags),"inspect from edge "+id)
		advance(12)
	check(g.pack.has("brake") and g.pack.has("plugs") and g.ammo==5 and g.crowd.alarm==0,"parts with gun drawn")

func live_road() -> void:
	Preview.configure_traffic(g)
	check(g.foes.size()>3 and g.checkpoints.path=="" and g.checkpoints.latest.key=="traffic","isolated preview with enemies")
	go(2812)
	check(not g.lookout.awake,"out of sight before alarm")
	use_at("wreck")
	check(g.hero.hp>0 and g.crowd.alarm>0 and g.lookout.awake,"siren alerts nearby lookout")
	g.checkpoints.restore(g)
	check(g.hero.position.x==2748 and g.crowd.alarm==0 and not g.pack.has("brake"),"preview retry starts clean")

# Compare the same finish across the sweep, independent of paint colours.
func body_clearance() -> void:
	if DisplayServer.get_name()=="headless":
		return
	start_queue()
	g.hero.position.x = 2992
	g.camera = g.camera_goal()
	g.route.items.erase("loot_2960")
	g.redraw_stage()
	await process_frame
	var zones := {
		"windshield":Rect2(g.Traffic.VAN_POS+Vector2(37,3),Vector2(35,28)),
		"bed":Rect2(g.Traffic.BOX_POS+Vector2(2,22),Vector2(51,20)),
		"cargo":Rect2(g.Traffic.VAN_POS+Vector2(73,4),Vector2(90,55)),
		"hood":Rect2(g.Traffic.VAN_POS+Vector2(1,0),Vector2(34,39)),
		"lid":Rect2(g.Traffic.BOX_POS+Vector2(7,-13),Vector2(34,33))
	}
	var previous := {}
	var stable := true
	var moving := true
	for i in 21:
		g.district.traffic.angle.bed_box = i/20.0
		g.district.traffic.angle.donor = i/20.0
		g.redraw_stage()
		await process_frame
		await RenderingServer.frame_post_draw
		var pic: Image = g.get_viewport().get_texture().get_image()
		var zoom := Vector2(pic.get_size())/Vector2(384,216)
		for region in zones:
			var bounds: Rect2 = zones[region]
			var origin := (bounds.position-Vector2(g.camera,0))*zoom
			var pixels := pic.get_region(Rect2i(Vector2i(origin),Vector2i(bounds.size*zoom))).get_data()
			if previous.has(region):
				if region in ["hood","lid"]:
					moving = moving and pixels!=previous[region]
				else:
					stable = stable and pixels==previous[region]
			previous[region] = pixels
	check(stable,"hood and lid stay clear of the windshield, cargo panel and bed rail")
	check(moving,"hood and lid move throughout their travel")

func run() -> void:
	seed(8)
	var scene = load("res://Highway.tscn").instantiate()
	root.add_child(scene)
	g = scene.get_node("Frame/Pixels/Road")
	hud = scene.get_node("HUD")
	g.set_physics_process(false)
	hud.set_process_input(false)
	quiet_route()
	alarm_route()
	with_sidearm()
	live_road()
	await body_clearance()
	if g.forest:
		g.forest.stop()
		for voice in g.voices:
			voice.stop()
		await create_timer(0.15).timeout
	print("Traffic: ",checks," checks, ",failures," failures")
	scene.queue_free()
	await process_frame
	quit(1 if failures else 0)
