extends SceneTree

var g
var hud
var checks := 0
var failures := 0
const DT := 1.0/60

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label," @ ",g.hero.position,"  ",g.near()," HP ",g.hero.hp)

func advance(n: int, axis := 0) -> void:
	for i in n:
		g.tick(DT,axis)

func finish_climb(direction: int) -> void:
	g.climb_axis = direction
	for i in 210:
		if not g.climbing:
			break
		advance(1)
	g.climb_axis = 0
	check(not g.climbing and g.hero.ladder_turn==0,"released both hands on landing")

func walk_to(x: float, hurry := false) -> void:
	var dir := 1 if x>g.hero.position.x else -1
	g.sprint = hurry
	for i in 1200:
		if (x-g.hero.position.x)*dir<=0.1:
			break
		g.tick(DT,dir)
	g.sprint = false
	check(absf(x-g.hero.position.x)<2.1,"reach %d" % x)

func key(code: Key, down := true) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = down
	hud._input(event)

func tap(code: Key, frames := 1) -> void:
	key(code)
	advance(frames)
	key(code,false)

func use_at(name_id: String, frames := 34) -> void:
	check(g.near()==name_id,"interaction "+name_id)
	tap(KEY_F,frames)

func press_mouse(button: MouseButton, point: Vector2, down := true) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = down
	e.position = (point-Vector2(roundf(g.camera),0))*5
	hud._input(e)

func run() -> void:
	var scene = load("res://Highway.tscn").instantiate()
	root.add_child(scene)
	g = scene.get_node("Frame/Pixels/Road")
	hud = scene.get_node("HUD")
	g.set_physics_process(false)
	hud.set_process_input(false)
	check(g.busy() and not g.hero.visible,"cinematic locks input")
	tap(KEY_E)
	tap(KEY_F)
	advance(272,1)
	check(not g.hero.visible and g.wagon_swing()==0,"no exposed driver behind closed glass")
	advance(36,1)
	check(g.hero.visible and g.wagon_swing()>0.95 and g.hero.low>0.7,"seated driver exits through open door")
	advance(92,1)
	check(g.wagon_swing()==0 and g.hero.modulate==Color.WHITE,"cabin shading ends with exit")
	check(g.hero.visible and not g.busy() and g.hero.position.x<130,"drive, stall and exit")
	check(not g.hero.armed and not g.hero.has_knife and g.ammo==0 and g.combat.reserve==0,"no starting equipment")
	press_mouse(MOUSE_BUTTON_LEFT,Vector2(300,155))
	tap(KEY_E)
	check(g.bullets.is_empty() and g.cut_time<0,"weapon lockout")
	walk_to(300,true)
	use_at("knife",1)
	check(g.hero.has_knife and not g.hero.armed,"knife only")
	advance(8)
	check(g.hero.point(g.hero.pose.arms[1][2]).distance_to(g.hero.pickup_target)<3.0,"free hand reaches the road")
	walk_to(360)
	g.crouch = true
	walk_to(427)
	check(g.feeder.feeding and g.victim.sleeping,"sneak behind feeding enemy")
	tap(KEY_E,32)
	check(g.silent and not g.feeder.hp and g.combat.drops.is_empty(),"silent takedown, no ammo")
	g.crouch = false
	walk_to(506)
	check(g.revived and g.victim.rising>0 and g.victim.prone,"fallen victim gets up behind survivor")
	advance(58)
	check(not g.victim.prone,"attacker on feet")
	for i in 3:
		# Follow the knockback before the next cut.
		advance(13,-1)
		tap(KEY_E,34)
	check(not g.victim.hp and g.hero.hp>0,"turn around and fight with knife")
	advance(20)
	walk_to(g.TREE_START-18,true)
	advance(60,1)
	check(g.hero.position.x==g.TREE_START,"tree stops upright survivor")
	tap(KEY_ALT,45)
	check(g.hero.position.x>=g.TREE_END and not g.low_ceiling(g.hero.position.x),"one roll clears the broken trunk")
	walk_to(g.TREE_END+15)
	check(g.hero.low==0,"head clears tree")
	g.crouch = true
	walk_to(g.TREE_START+22)
	g.crouch = false
	advance(16)
	check(g.hero.low==1 and g.low_ceiling(g.hero.position.x),"cannot stand under the trunk")
	walk_to(g.TREE_END+15)
	check(g.hero.low==0,"walk out from under the tree")
	walk_to(858,true)
	advance(12,1)
	check(g.hero.position.x==858,"barrier blocks walking")
	key(KEY_SPACE)
	advance(19)
	check(g.hero.position.y<150 and not g.hero.ground_shadow,"vault does not lift shadow")
	key(KEY_SPACE,false)
	advance(23)
	check(g.hero.position.x>888 and not g.busy(),"vault")
	walk_to(974)
	check(g.hero.position.y<g.FLOOR_Y-14 and g.hero.position.y>g.FLOOR_Y-21,"walk up the planks")
	walk_to(920)
	check(g.hero.position.y==g.FLOOR_Y and not g.on_highway,"can back down before reaching the top")
	g.sprint = true
	for frame in 160:
		advance(1,1)
		if g.on_highway:
			break
	g.sprint = false
	check(g.on_highway and g.drop==1 and not g.feeder.visible and g.hero.position.x==g.LANDING,"one-way descent")
	advance(130,-1)
	check(g.hero.position.x==g.BARRICADE_LIMIT,"no return through the drums")
	walk_to(1526,true)
	for i in 6:
		tap(KEY_F,4)
	check(g.crossing==0 and g.holding=="" and not g.inside,"tapping F never opens door")
	use_at("shop")
	check(g.crossing>0 and not g.inside,"hold F starts fade")
	advance(25)
	check(g.inside and g.fade>0.98,"switch only under black")
	advance(35)
	check(not g.street.visible and g.clerk.visible and g.fade==0,"shop")
	check(g.landscape.cover_alpha(169,239)==1,"entrance does not fade distant shelves")
	walk_to(195,true)
	check(g.landscape.cover_alpha(169,239)<0.25 and g.landscape.cover_alpha(345,415)==1,"only overlapping shelf fades")
	check(not g.street.awake and g.patrol.has(g.street),"chaser lost target")
	advance(24)
	walk_to(251,true)
	use_at("gun",1)
	check(g.ammo==6 and g.hero.armed,"sidearm")
	walk_to(306)
	use_at("ammo",1)
	check(g.combat.reserve==6,"ammo pickup")
	advance(8)
	check(g.hero.pose.gun and g.hero.pose.weapon_angle<-1.0,"lower pistol during pickup")
	check(g.hero.point(g.hero.pose.arms[0][2]).distance_to(g.hero.pickup_target)<2,"offhand touches the ammunition")
	press_mouse(MOUSE_BUTTON_RIGHT,g.clerk.position-Vector2(0,40))
	advance(39)
	check(g.focus and g.camera>185,"RMB lead")
	press_mouse(MOUSE_BUTTON_LEFT,g.clerk.point(g.clerk.pose.head))
	advance(2)
	check(g.gunfire.flashes.size()==1 and g.gunfire.cases.size()==1,"flash and ejected brass")
	check(not g.gunfire.traces.is_empty() and g.gunfire.SPEED>2000,"short fast trace")
	advance(4)
	check(g.clerk.hp==0,"moving head hit within 100 ms")
	advance(19)
	check(g.ammo==5 and g.clerk.hp==0,"single headshot")
	press_mouse(MOUSE_BUTTON_RIGHT,Vector2(390,130),false)
	tap(KEY_R,44)
	check(g.ammo==6 and g.combat.reserve==5,"reload")
	walk_to(468,true)
	advance(25,1)
	check(g.hero.position.x==468 and g.blocks_shot(Vector2(450,150),Vector2(505,147)),"closed doors block bodies and bullets")
	use_at("stock")
	advance(18)
	check(not g.shut("stock"),"first room opens")
	walk_to(607,true)
	var supply = g.route.items.cache.duplicate()
	var before = g.pack.amount(supply[4])
	use_at("cache",1)
	check(g.pack.amount(supply[4])==before+supply[5] and g.combat.reserve==g.pack.amount("ammo"),"random supply shelf")
	var access: Vector2 = g.station.anchors.loft_right
	walk_to(access.x-8,true)
	check(g.route.hint(g).contains("ярус"),"loft prompt independent of lift")
	tap(KEY_SPACE)
	finish_climb(1)
	check(g.on_loft and not g.on_lift and g.hero.position==access,"warehouse landing")
	walk_to(g.station.anchors.loft_left.x,true)
	advance(15,-1)
	check(g.hero.position.x==g.station.anchors.loft_left.x,"stop at railing")
	walk_to(g.station.anchors.loft_can.x)
	check(g.near()=="loft_can","only upper supplies in reach")
	use_at("loft_can",1)
	check(g.near()=="","cannot pick up lower shelf items through platform")
	walk_to(access.x,true)
	tap(KEY_SPACE)
	finish_climb(-1)
	check(not g.on_platform and g.hero.position.y==g.FLOOR_Y and not g.loft_route,"return to warehouse floor")
	walk_to(731,true)
	use_at("bay")
	advance(20)
	walk_to(1036,true)
	tap(KEY_F,40)
	check(g.near()=="" and not g.inspected and g.hood_angle==0,"no diagnosis from the floor")
	walk_to(850,true)
	tap(KEY_SPACE)
	g.climb_axis = 1
	advance(12)
	check(g.climbing and g.hero.ladder_turn>0.3 and g.hero.ladder_turn<0.7 and g.hero.position.y==g.FLOOR_Y,"turn and stow before lifting")
	advance(52)
	check(g.climbing and g.hero.ladder_rise>0 and not g.hero.pose.gun,"back view halfway up")
	check(not g.hero.ground_shadow,"airborne shadow rendered on ground")
	g.climb_axis = 0
	advance(8)
	var hang: Vector2 = g.hero.position
	advance(30)
	check(g.hero.position==hang and g.hero.ladder_turn==1,"pause on a rung")
	g.climb_axis = -1
	advance(12)
	check(g.hero.position.y>hang.y and g.hero.ladder_turn==1,"reverse without turning")
	finish_climb(1)
	check(g.on_lift and not g.climbing and g.hero.position.y==g.DECK,"step onto lift")
	tap(KEY_SPACE)
	advance(7)
	tap(KEY_SPACE)
	advance(28)
	check(g.on_lift and not g.climbing and g.hero.position.y==g.DECK,"cancel a mount on deck")
	walk_to(1042,true)
	check(g.hero.position.y==g.DECK and g.near()=="truck","walk to engine bay")
	tap(KEY_F,12)
	check(not g.inspected and g.hood_angle>0.0,"partial hold lifts hood without inspecting")
	advance(14)
	check(g.hood_angle==0,"aborted inspection lowers hood")
	use_at("truck")
	check(g.inspected and g.hood_angle>0.99 and g.passed.stock and g.passed.bay,"goal")
	advance(108,1)
	check(g.hero.position.x==g.DECK_RIGHT and g.near()=="","platform edge avoids floor pickup")
	walk_to(856,true)
	tap(KEY_SPACE)
	g.climb_axis = -1
	advance(49)
	check(g.climbing and g.hero.ladder_rise>0 and g.hero.position.y>g.DECK,"back view halfway down")
	finish_climb(-1)
	check(not g.climbing and not g.on_lift and g.hero.position.y==170 and g.hero.ladder_rise<0,"dismount")
	walk_to(1161,true)
	use_at("service",92)
	check(not g.inside and g.inspected and g.hero.position.x==1874,"service shortcut")
	use_at("service",95)
	check(g.inside and g.clerk.hp==0 and not g.route.items.has("ammo") and g.door_open.stock,"world preserved")

	g.restart(false)
	walk_to(303,true)
	use_at("knife",1)
	walk_to(401,true)
	check(g.feeder.awake and not g.silent,"running alerts feeder")
	advance(160)
	check(g.hero.hp<100,"incoming damage")
	advance(490)
	tap(KEY_ENTER)
	check(g.hero.hp==100 and not g.hero.has_knife and g.ride==g.DRIVE,"retry skips intro")
	g.restart(true)
	check(g.hero.has_knife and not g.hero.armed and g.on_highway,"road checkpoint")
	g.hero.position.x=1874
	use_at("service",55)
	check(not g.inside,"shortcut locked before inspection")
	g.hero.position.x=1530
	use_at("shop",91)
	g.hero.position.x=162
	g.hero.hp=75
	use_at("can",1)
	check(g.hero.hp==75 and g.pack.has("can") and not g.route.items.has("can"),"food stored")
	check(g.heal(1) and g.hero.hp==90 and not g.pack.has("can"),"food heals on use")
	g.clerk.sleeping=false
	g.clerk.animate(0)
	var e = g.clerk
	for part in [[e.pose.head,100],[e.pose.hip.lerp(e.pose.chest,0.45),50],[e.pose.legs[0][2],25]]:
		var at: Vector2 = e.point(part[0])
		check(g.shot_damage(e,at-Vector2.RIGHT,at+Vector2.RIGHT)==part[1],"body zone %d" % part[1])
	g.hero.position.x=251
	use_at("gun",1)
	g.sprint = true
	advance(20,1)
	press_mouse(MOUSE_BUTTON_LEFT,Vector2(510,153))
	advance(11,1)
	check(g.speed>=70 and g.speed<=80,"sprint while firing")
	check(g.combat.drops.is_empty(),"no combat drops")
	g.restart(false)
	g.hero.position.x=305
	use_at("knife",1)
	g.hero.position.x=427
	g.crouch=true
	g.hero.low=1
	key(KEY_E)
	g.crouch=false
	advance(25)
	key(KEY_E,false)
	check(g.silent and not g.feeder.hp,"crouch can be released during the quiet strike")
	g.restart(true)
	g.hero.position.x=1524
	key(KEY_F)
	advance(41,-1)
	check(g.holding=="" and g.crossing==0,"walking out of reach cancels the hold")
	key(KEY_F,false)
	g.hero.position.x=1530
	g.street.position.x=1550
	g.street.awake=true
	g.street.hp=35
	use_at("shop",91)
	check(g.inside and not g.street.awake,"can escape a pursuit")
	var health_inside: int = g.hero.hp
	check(health_inside==g.Combat.HP-g.Combat.HIT,"holding the door is not invulnerability")
	key(KEY_F)
	advance(152)
	check(not g.inside and g.street.hp==35 and g.hero.hp==health_inside,"holding across threshold never bounces, wounds persist")
	check(absf(g.hero.position.x-g.street.position.x)>=g.CONTACT,"no overlap on return")
	key(KEY_F,false)
	g.hero.hp = 0
	tap(KEY_ENTER)
	check(g.on_highway and g.inside and g.hero.has_knife and g.hero.hp==health_inside and g.street.hp==35,"retry at shop with wounds")
	g.restart(true)
	g.hero.position.x=1530
	use_at("shop",91)
	g.hero.position.x=162
	use_at("can",1)
	check(g.pack.has("can") and not g.heal(1) and g.pack.has("can"),"keep food for later at full health")
	# Returning via the service door can put a live enemy behind an island.
	g.clerk.awake=true
	g.clerk.position.x=375
	check(g.landscape.cover_alpha(345,415)<=0.4,"attacker remains readable through cover")
	g.hero.position.x=465
	g.clerk.hp=0
	use_at("stock",87)
	check(g.door_open.stock,"single press opens once")
	walk_to(494)
	use_at("stock",56)
	check(g.shut("stock") and g.reachable_x(g.hero,-45)==488,"closed internal door blocks return")
	# Each projectile crosses the contact plane within a single tick.
	for pair in [[Vector2(501,126),Vector2.LEFT,Vector2(g.GATES.stock,126)],
			[Vector2(947,91),Vector2.DOWN,Vector2(947,g.DECK)]]:
		g.gunfire.clear()
		g.bullets.append({"pos":pair[0],"start":pair[0],"v":pair[1]*g.gunfire.SPEED})
		g.fly_bullets(DT)
		check(g.bullets.is_empty() and g.gunfire.traces.size()==1 and
				g.gunfire.traces[0].to.is_equal_approx(pair[2]),"trace stops at surface %s" % pair[2])
	g.gunfire.shoot(Vector2(947,80),Vector2.RIGHT,1)
	for i in 90:
		g.gunfire.advance(DT,g)
	check(g.gunfire.cases.size()==1 and g.gunfire.cases[0].bounces==3 and
			g.gunfire.cases[0].pos.y==g.DECK-0.5,"brass settles on lift")
	for i in 150:
		g.gunfire.advance(DT,g)
	check(g.gunfire.cases.is_empty() and g.gunfire.flashes.is_empty() and
			g.gunfire.traces.is_empty(),"shot effects expire")
	g.restart(false,true)
	advance(307)
	tap(KEY_ENTER)
	check(g.hero.modulate==Color.WHITE and g.hero.visible and g.hero.position.y==g.FLOOR_Y and g.wagon_swing()==0,"skip during exit restores normal pose")
	print("Highway checks: ",checks," | failures: ",failures)
	scene.queue_free()
	await process_frame
	quit(1 if failures else 0)
