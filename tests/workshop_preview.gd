extends SceneTree

# Standalone entrance for art reviews. The normal Highway scene runs with
# the isolated, in-memory checkpoint slot used by all --script runs.
const Highway := preload("res://Highway.tscn")

func _initialize() -> void:
	start.call_deferred()

func start() -> void:
	var level := Highway.instantiate()
	root.add_child(level)
	current_scene = level
	var g = level.get_node("Frame/Pixels/Road")
	var args := OS.get_cmdline_user_args()
	var store := args.has("--store") or args.has("--capture-store")
	if store:
		configure_store(g)
	else:
		configure(g)
	if args.has("--capture-store"):
		await capture_store(level,g)
	elif args.has("--capture-bay"):
		await capture(level,g)
	else:
		auto_accept_quit = false
		root.close_requested.connect(finish_review.bind(level,g),CONNECT_ONE_SHOT)
		return
	await finish_review(level,g)

func finish_review(level: Node,g) -> void:
	level.process_mode = Node.PROCESS_MODE_DISABLED
	if g.forest:
		g.forest.stop()
		await create_timer(0.15).timeout
	level.queue_free()
	await process_frame
	await create_timer(0.10).timeout
	quit()

static func configure_store(g) -> void:
	g.restart(true)
	g.checkpoints.path = ""
	g.hero.position.x = 1324
	g.camera = g.camera_goal()
	g.hero.animate(0,g.target())
	g.note_left = 0
	g.save_point("road")
	g.checkpoints.toast = 0
	g.redraw_stage()

static func configure(g) -> void:
	g.restart(true)
	g.checkpoints.path = ""
	# Spare parts only in the review run. The toolbox is still beside the chain.
	for id in g.repair.PARTS:
		g.pack.add(id)
		g.route.items.erase(id)
	g.inside = true
	g.select_actors()
	if g.forest:
		g.forest.volume_db = -19
	g.door_open.bay = true
	g.hinges.bay = 1.0
	g.passed.bay = true
	g.hero.position.x = 923
	g.camera = g.camera_goal()
	g.hero.animate(0,g.target())
	g.note_left = 0
	g.save_point("store")
	g.checkpoints.toast = 0
	g.redraw_stage()

func capture_store(level: Node, g) -> void:
	g.set_physics_process(false)
	for x in [1150,1324,1417,1518,1712,1843,1997]:
		await shot(level,g,"store_%s" % x,x)
	g.transit = "shop"
	g.change_area()
	for x in [75,192,275,376,460]:
		await shot(level,g,"store_%s" % x,x)
	g.door_open.stock = true
	g.hinges.stock = 1.0
	for x in [501,548,724]:
		await shot(level,g,"store_%s" % x,x)
	g.door_open.bay = true
	g.hinges.bay = 1.0
	for x in [797,962,1125]:
		await shot(level,g,"store_%s" % x,x)

func capture(level: Node, g) -> void:
	g.set_physics_process(false)
	for x in [923,724,822,971,1150]:
		await shot(level,g,str(x),x)
	g.door_open.bay = false
	g.hinges.bay = 0
	await shot(level,g,"closed",724)
	g.door_open.bay = true
	g.hinges.bay = 1
	g.inspected = true
	g.on_lift = true
	g.hood_angle = 1
	await shot(level,g,"hood",1042)
	g.hood_angle = 0
	g.on_lift = false
	g.repair.level = 0.5
	await shot(level,g,"lowering",903)
	g.repair.level = 1
	g.repair.shutter = 1
	g.repair.open = true
	await shot(level,g,"open",889)

func shot(level: Node,g,label: String,x: float) -> void:
	g.hero.position = Vector2(x,g.DECK if g.on_lift else g.FLOOR_Y)
	g.hero.animate(0,g.target())
	g.camera = g.camera_goal()
	g.redraw_stage()
	await process_frame
	await RenderingServer.frame_post_draw
	var frame: Image = level.get_node("Frame/Pixels").get_texture().get_image()
	frame.resize(1152,648,Image.INTERPOLATE_NEAREST)
	frame.save_png("res://.godot/workshop_%s.png" % label)
	if label=="923":
		root.get_texture().get_image().save_png("res://.godot/workshop_hud.png")
