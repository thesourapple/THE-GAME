extends "res://tests/workshop_preview.gd"

# Run with --script res://tests/store_contact_review.gd -- --capture-store
# Keep the facade edge and ladder fixed across crops to see any sudden jumps.
var sheet: Image

func sample(level: Node,g,col: int,row: int,center: float,y: int,h: int) -> void:
	g.redraw_stage()
	await process_frame
	await RenderingServer.frame_post_draw
	var frame: Image = level.get_node("Frame/Pixels").get_texture().get_image()
	frame.resize(1920,1080,Image.INTERPOLATE_NEAREST)
	if not sheet:
		sheet = Image.create(6*204,2*(h+4),false,frame.get_format())
		sheet.fill(Color("#101523"))
	sheet.blit_rect(frame,Rect2i(roundi((center-g.camera)*5)-100,y,200,h),Vector2i(204*col,row*(h+4)))

func capture_store(level: Node,g) -> void:
	g.set_physics_process(false)
	for side in 2:
		var wall := 1457 if side==0 else 1934
		var offsets := [-36,-4,0,9,23,56]
		for i in offsets.size():
			g.camera = wall-192+offsets[i]*(1 if side==0 else -1)
			g.hero.position.x = g.camera+65
			await sample(level,g,i,side,wall,478,254)
	sheet.save_png("res://.godot/store-corners.png")
	sheet = null
	g.transit = "shop"
	g.change_area()
	# Compare the same eye positions in both directions, including the two
	# foreground shelving fades. Leave the clerk and pickups in the scene.
	for direction in [1,-1]:
		g.hero.face = direction
		g.hero.yaw = direction
		for i in 7:
			var x := 165+40*(i if direction>0 else 6-i)
			await shot(level,g,"aisle_%s_%s" % [direction,x],x)
	g.door_open.stock = true
	g.hinges.stock = 1.0
	var anchor: Vector2 = g.station.anchors.loft_right
	g.hero.position = Vector2(anchor.x,g.FLOOR_Y)
	g.camera = g.camera_goal()
	for direction in [1,-1]:
		g.traverse()
		g.climb_axis = direction
		var col := 0
		for tick in 240:
			g.tick(1.0/60,0)
			var dy: float = g.hero.position.y-anchor.y
			var turn: float = g.hero.ladder_turn
			var ready := [dy<12,dy<5,dy==0,turn<0.7,turn<0.35,not g.climbing] if direction==1 else [turn<0.3,turn>0.35,turn>0.7,dy>0,dy>5,dy>12]
			if col<6 and ready[col]:
				await sample(level,g,col,0 if direction==1 else 1,anchor.x,135,410)
				col += 1
			if not g.climbing:
				break
		print("ladder ",direction," samples ",col," final y ",g.hero.position.y)
		if col!=6:
			push_error("Incomplete ladder pass")
			return
	sheet.save_png("res://.godot/store-ladder.png")
