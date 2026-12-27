extends SceneTree

const DT := 1.0/60.0
var g
var hud
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label," x=",g.hero.position," hp=",g.hero.hp," near=",g.near()," bag=",g.repair.fitted)

func advance(frames: int, axis := 0) -> void:
	for i in frames:
		g.tick(DT,axis)

func key(code: Key,down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = down
	hud._input(event)

func tap(code: Key,frames := 1) -> void:
	key(code,true)
	advance(frames)
	key(code,false)

func use_at(id: String,frames := 35) -> void:
	check(g.near()==id,"interaction "+id)
	tap(KEY_F,frames)

func go(x: float) -> void:
	var dir := 1 if x>g.hero.position.x else -1
	g.sprint = true
	g.using_mouse = false
	for i in 670:
		if (x-g.hero.position.x)*dir<=0.2 or g.hero.hp<=0:
			break
		g.tick(DT,dir)
	g.sprint = false
	advance(2)
	check(absf(g.hero.position.x-x)<2.2,"walk to %d"%x)

func shoot(enemy) -> void:
	g.using_mouse = true
	g.aiming = true
	for i in 130:
		if enemy.hp==0:
			break
		g.cursor = enemy.point(enemy.pose.head)-Vector2(roundf(g.camera),0)
		if i>=22 and (i-22)%18==0:
			g.fire(g.target())
		advance(1)
	check(enemy.hp==0,"clear path")
	g.aiming = false
	g.using_mouse = false
	advance(15)

func ladder(direction: int) -> void:
	go(852)
	tap(KEY_SPACE)
	g.climb_axis = direction
	advance(180)
	g.climb_axis = 0
	check(not g.climbing and g.on_lift==(direction==1),"climbed "+str(direction))


func alternate_route() -> void:
	# Reach the furthest stop first. Bring the battery in alone and leave
	# through the service door twice before coming back with the fuel.
	g.restart(true)
	for e in [g.clerk,g.street,g.scavenger,g.lookout]:
		e.hp = 0
	g.hero.position.x = 2540
	go(2607)
	use_at("battery",1)
	advance(28)
	check(g.repair.collected("battery",g) and not g.inspected,"battery first")
	g.hero.position.x = g.ENTRY
	use_at("shop",95)
	for id in ["stock","bay"]:
		go(g.GATES[id]-13)
		use_at(id)
		advance(22)
	go(793)
	use_at("tools",1)
	advance(24)
	ladder(1)
	go(1042)
	use_at("truck",71)
	check(g.repair.fitted.is_empty() and g.near()=="fit_battery","inspection stops on its own")
	use_at("fit_battery",65)
	check(g.repair.fitted.has("battery") and not g.repair.engine_done(),"battery without filter")
	for id in ["filter","fuel"]:
		ladder(-1)
		go(1161)
		use_at("service",95)
		go(g.route.items[id][0].x)
		use_at(id,1)
		advance(27)
		go(g.SERVICE)
		use_at("service",95)
		ladder(1)
		if id=="filter":
			go(1042)
			use_at("fit_filter",62)
			advance(22)
			check(g.repair.engine_done() and g.hood_angle==0 and not g.repair.complete(),"engine ready without fuel")
		else:
			check(g.route.objective(g)=="Заправить пикап","only remaining work is fuel")
			go(932)
			use_at("pour",80)
			check(g.repair.complete() and g.repair.fitted.size()==3,"fuel last completes repair")

func road_crowd() -> void:
	g.restart(true)
	# Simulate pursuit to the door, then re-enter with two enemies on
	# one side and another just outside the safe radius.
	g.inside = true
	g.inspected = true
	g.select_actors()
	g.transit = "service"
	g.street.position.x = g.SERVICE+18
	g.scavenger.position.x = g.SERVICE+38
	g.lookout.position.x = g.SERVICE+62
	g.change_area()
	check(g.street.position.x>=g.SERVICE+55,"clear service entrance")
	check(g.scavenger.position.x-g.street.position.x>=g.CONTACT,"first two pursuers separated")
	check(g.lookout.position.x-g.scavenger.position.x>=g.CONTACT,"third pursuer keeps its place")
	# A single leftward sweep crosses two bodies. Actor registration
	# order must not determine which one takes damage.
	for e in [g.street,g.scavenger,g.lookout]:
		e.kind = 0
		e.sleeping = false
		e.face = 1
		e.animate(0)
	g.street.position.x = 1810
	g.scavenger.position.x = 1829
	g.lookout.position.x = 1990
	var origin := Vector2(1841,g.FLOOR_Y-27)
	g.bullets.append({"start":origin,"pos":origin,"v":Vector2(-2200,0)})
	g.fly_bullets(DT)
	check(g.street.hp==g.Combat.HP and g.scavenger.hp<g.Combat.HP and g.bullets.is_empty(),"nearest zombie stops round fired left")

func run() -> void:
	var scene = load("res://Highway.tscn").instantiate()
	root.add_child(scene)
	g = scene.get_node("Frame/Pixels/Road")
	hud = scene.get_node("HUD")
	g.set_physics_process(false)
	hud.set_process_input(false)
	g.end_drive()
	g.restart(true)
	go(1423)
	use_at("fuel",1)
	check(not g.inspected and g.repair.collected("fuel",g),"can collect before inspection")
	advance(28)
	go(1530)
	use_at("shop",95)
	go(252)
	use_at("gun",1)
	advance(26)
	go(303)
	use_at("ammo",1)
	advance(24)
	shoot(g.clerk)
	go(465)
	use_at("stock")
	advance(22)
	go(733)
	use_at("bay")
	advance(22)
	go(793)
	use_at("tools",1)
	advance(24)
	ladder(1)
	go(1042)
	use_at("truck")
	check(g.inspected and g.near()=="","inspection with missing engine parts")
	go(932)
	use_at("pour",19)
	check(not g.repair.fitted.has("fuel") and g.near()=="pour","aborting refuel preserves can")
	use_at("pour",83)
	check(g.repair.fitted.has("fuel") and g.near()=="","fuel cannot be used twice")
	ladder(-1)
	go(901)
	check(g.near()=="" and not g.repair.lowering,"missing parts block lowering")
	go(1161)
	use_at("service",95)
	check(not g.inside and g.foes.size()>=7 and g.clerk not in g.foes and g.street in g.foes,"regional actors")
	go(2110)
	shoot(g.scavenger)
	go(2254)
	use_at("filter",1)
	advance(26)
	go(2480)
	shoot(g.lookout)
	go(2607)
	use_at("battery",1)
	advance(26)
	check(g.repair.PARTS.all(func(k): return g.repair.collected(k,g)),"all collected")
	go(1874)
	use_at("service",95)
	check(g.inside and g.repair.fitted.size()==1,"return keeps partial work")
	ladder(1)
	go(1042)
	use_at("fit_filter",93)
	check(g.repair.fitted.size()==2 and g.near()=="fit_battery","one part per press")
	use_at("fit_battery",18)
	check(not g.repair.complete() and g.hood_angle==1,"cancel fitting")
	use_at("fit_battery",63)
	advance(22)
	check(g.repair.complete() and g.hood_angle==0,"close hood on completion")
	ladder(-1)
	go(903)
	use_at("release",43)
	check(g.repair.lowering and g.repair.level>0,"manual valve")
	advance(116)
	check(not g.repair.lowering and g.repair.level==1,"lift stops at floor")
	go(852)
	tap(KEY_SPACE)
	check(not g.climbing,"no ladder to thin air")
	go(809)
	use_at("chain",29)
	advance(34)
	check(g.repair.shutter==0 and not g.repair.open,"released chain rolls back")
	use_at("chain",82)
	check(g.repair.open and g.repair.shutter==1,"open gate")
	go(961)
	use_at("depart",56)
	check(g.repair.leaving and not g.hero.visible,"enter truck")
	tap(KEY_ESCAPE)
	var paused: float = g.repair.time
	advance(28)
	check(paused==g.repair.time,"pause during departure")
	tap(KEY_ESCAPE)
	advance(135)
	check(not g.inside and not g.finished and g.foes.is_empty(),"switch to road")
	advance(265)
	check(g.finished and g.busy() and g.fade==0,"demo complete")
	tap(KEY_ENTER)
	check(not g.finished and not g.on_highway and not g.repair.leaving and g.ride<g.DRIVE,"new game")
	tap(KEY_ENTER)
	check(g.hero.visible and g.repair.fitted.is_empty() and g.route.items.has("fuel"),"fresh inventory")
	alternate_route()
	road_crowd()
	print("Repair: ",checks," checks, ",failures," failures")
	scene.queue_free()
	await process_frame
	quit(1 if failures else 0)
