extends "res://tests/repair_test.gd"

# Cross the full street in a seeded run, without changing positions, items or HP.
func travel(x: float) -> void:
	g.sprint = true
	for i in 4000:
		if g.hero.hp==0:break
		var enemy
		var best := 118.0
		for e in g.foes:
			if e.hp<=0 or not g.same_section(e):continue
			var d: float = absf(e.position.x-g.hero.position.x)
			if d<best:
				enemy = e
				best = d
		if enemy:
			g.using_mouse = true
			g.cursor = enemy.point(enemy.pose.head)-Vector2(roundf(g.camera),0)
			if best<34 and g.cut_time<0:
				g.slash(g.target())
			elif g.hero.armed and g.ammo>0 and i%20==0:
				g.fire(g.target())
		else:
			g.using_mouse = false
		var dx: float = x-g.hero.position.x
		if absf(dx)<1.6 and (not enemy or best>76):break
		var axis := int(sign(dx))
		if (enemy and g.ammo>0) or absf(dx)<1.6:axis=0
		if enemy and g.ammo==0 and best<40:axis=0
		g.tick(DT,axis)
	g.sprint=false
	g.using_mouse=false
	advance(12)
	check(absf(g.hero.position.x-x)<3 and g.hero.hp>0,"reached %s"%x)

func run() -> void:
	seed(809)
	var scene = load("res://Highway.tscn").instantiate()
	root.add_child(scene)
	g=scene.get_node("Frame/Pixels/Road")
	hud=scene.get_node("HUD")
	g.set_physics_process(false)
	hud.set_process_input(false)
	g.restart(true)
	travel(1423)
	use_at("fuel",1)
	travel(1530)
	use_at("shop",95)
	travel(252)
	use_at("gun",1)
	travel(303)
	use_at("ammo",1)
	travel(64)
	use_at("shop",95)
	travel(3660)
	use_at("home",36)
	tap(KEY_1)
	tap(KEY_ESCAPE)
	check(g.district.flags.has("asked"),"accepted job")
	travel(5030)
	use_at("plant",95)
	travel(554)
	use_at("log",36)
	travel(55)
	use_at("out",95)
	travel(3660)
	use_at("home",36)
	tap(KEY_1)
	use_at("home",95)
	travel(323)
	use_at("host",36)
	tap(KEY_1)
	tap(KEY_ESCAPE)
	travel(55)
	use_at("out",95)
	travel(3830)
	use_at("van",40)
	use_at("van",40)
	advance(409)
	check(g.finished and g.district.ending=="van","drive to settlement")
	print("Run: ",checks," checks, ",failures," failures, hp ",g.hero.hp," encounters ",g.crowd.used.size())
	scene.queue_free()
	await process_frame
	quit(1 if failures else 0)
