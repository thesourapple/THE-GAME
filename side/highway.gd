extends "res://side/stage.gd"

# World coordinates are in the same 384 x 216 pixel space as the actor poses.
const Repair := preload("res://side/repair.gd")
const ROAD_END := 5320.0
const District := preload("res://side/district.gd")
const Traffic := District.Traffic
const Pack := preload("res://side/pack.gd")
const Checkpoint := preload("res://side/checkpoint.gd")
const Crowd := preload("res://side/crowd.gd")
var pack := Pack.new()
const BOOTS := {"pickup":Vector2i(8,3),"wagon":Vector2i(6,3),"bike":Vector2i(4,2),"van":Vector2i(8,4)}
var lockers := {}
var district := District.new()
var checkpoints := Checkpoint.new()
var crowd := Crowd.new()
var page := ""
var first_pick := false
var page_epoch := 0

const Route := preload("res://side/roadside.gd")
const PistolEffects := preload("res://side/pistol_fx.gd")
const Enemies := preload("res://side/actors/enemies.gd")
const DRIVE := 6.6
const CROSS_TIME := 0.84
const HOLD := 0.52
const RAIL := 870.0
const TREE_START := 645.0
const TREE_END := 695.0
const CLIMB_SPEED := 34.0
const TURN_TIME := 0.42
const RAMP_START := 932.0
const RAMP_HEIGHT := 38.0
const LEDGE := 1024.0
const BARRICADE_LIMIT := 1043.0
const LANDING := 1080.0
const DROP_TIME := 0.58
const VAULT_TIME := 0.64
const SERVICE := 1874.0
const ENTRY := 1530.0
const Station := preload("res://side/rooms/station.gd")
var station := Station.new()
var GATES := station.gates
var LADDER: float = station.anchors.ladder.x
var DECK: float = station.anchors.deck_left.y
var DECK_LEFT: float = station.anchors.deck_left.x
var DECK_RIGHT: float = station.anchors.deck_right.x
var HOOD: float = station.anchors.hood.x
const DOOR_GAP := 10.0

var route := Route.new()
var repair := Repair.new(station.anchors)
var gunfire := PistolEffects.new()
var ride := 0.0
var drop := 0.0
var vault_time := -1.0
var vault_from := 0.0
var climbing := false
var leaving_ladder := false
var climb_speed := 0.0
var on_lift := false
var loft_route := false
var on_loft: bool:
	get: return loft_route and not climbing
var on_platform: bool:
	get: return on_lift or on_loft
var landing_y: float:
	get: return station.anchors.loft_right.y if loft_route else DECK
var ladder_x: float:
	get: return station.anchors.loft_right.x if loft_route else LADDER
var hood_angle := 0.0
var hand_item := ""
var climb_axis := 0
var on_highway := false
var inspected := false
var revived := false
var silent := false
var ambushing := false
# The controls, HUD and checkpoint writer share the layout's live state.
var door_open := station.opened
var hinges := station.hinges
var passed := station.passed
var rooms_seen := station.explored
var holding := ""
var hold_sec := 0.0
var use_down := false
var aiming := false
var transit := ""
var fade := 0.0
var note := ""
var note_left := 0.0
var said := {}
var street: Figure
var clerk: Figure
var scavenger: Figure
var lookout: Figure
var feeder: Figure
var victim: Figure
var motor: AudioStreamPlayer
var patrol := {}

func _ready() -> void:
	effects.draw.connect(_draw_effects)
	field_rules = true
	hero.skin = Figure.Flipbook.HERO
	hero.backpack = true
	hero.ground_shadow = false
	feeder = $Guard
	victim = $Operator
	feeder.configure_enemy(Enemies.WALKER)
	victim.configure_enemy(Enemies.LIMPING)
	street = new_infected(Enemies.LIMPING)
	clerk = new_infected(Enemies.WALKER)
	scavenger = new_infected(Enemies.WALKER)
	lookout = new_infected(Enemies.RUNNER)
	if DisplayServer.get_name() != "headless":
		setup_audio()
		sounds["alarm"] = crowd.siren()
		for variant in ["pistol_room0","pistol_room1","pistol_road0","pistol_road1","brass"]:
			sounds[variant] = load("res://side/%s.wav" % variant)
		motor = AudioStreamPlayer.new()
		add_child(motor)
		motor.stream = route.engine_sound()
	restart(false, true)
	if checkpoints.read_slot():
		open_page("resume")

func toggle_survivor() -> void:
	hero.skin = initial_skin if hero.skin==Figure.Flipbook.HERO else Figure.Flipbook.HERO

func new_infected(profile: Enemies.EnemyType, outfit: Texture2D = null) -> Figure:
	var e := Figure.new()
	e.configure_enemy(profile,outfit)
	add_child(e)
	return e

func area() -> String:
	if district.room!="":return district.room
	if inside:return "store"
	return "road" if on_highway else "prologue"

func save_point(id: String) -> void:
	checkpoints.capture(self,id)

func boot() -> String:
	if not on_highway or climbing or repair.leaving or repair.lowering:
		return ""
	var x := hero.position.x
	if inside and x>station.anchors.pickup.x-3 and x<station.anchors.pickup.x+163 and (on_lift or repair.level==1):
		return "pickup"
	if district.room=="garage" and absf(x-411)<52:
		return "bike"
	if area()=="road":
		if absf(x-4080)<61:return "wagon"
		if district.flags.has("van") and absf(x-3830)<75:return "van"
	return ""

func transfer(to_car: bool,index: int) -> bool:
	var site := boot()
	if site.is_empty() or reload_time>0:return false
	var source = pack if to_car else lockers[site]
	var dest = lockers[site] if to_car else pack
	if index<0 or index>=source.items.size():return false
	var it: Dictionary = source.items[index]
	if it.id in ["gun","knife"] or not dest.add(it.id,it.n):return false
	source.items.remove_at(index)
	combat.reserve = pack.amount("ammo")
	sound("loaded",-10)
	return true

func stored_at(key: String) -> String:
	for car in lockers:
		if lockers[car].has(key):return car
	return ""

func open_page(id: String) -> void:
	end_use()
	aiming = false
	focus = false
	look.cancel()
	page = id
	page_epoch += 1
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func close_page() -> void:
	page = ""
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	redraw_stage()

func heal(i: int) -> bool:
	if i<0 or i>=pack.items.size() or hero.hp>=Combat.HP:
		return false
	var kind: String = pack.items[i].id
	if not kind in Pack.HEAL:return false
	var n := mini(Pack.HEAL[kind],Combat.HP-hero.hp)
	pack.remove_at(i)
	hero.hp += n
	say("Здоровье   +%d"%n,1.7)
	sound("loaded")
	return true

func restart(checkpoint: bool, play_intro := false, keep_save := false) -> void:
	if not keep_save:
		checkpoints = Checkpoint.new()
	page = ""
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	district = District.new()
	pack = Pack.new()
	for car in BOOTS:
		lockers[car] = Pack.new(BOOTS[car])
	if checkpoint:
		pack.add("knife")
	first_pick = false
	inside = false
	on_highway = checkpoint
	finished = false
	repair = Repair.new(station.anchors)
	if motor:
		if play_intro:
			motor.play()
		else:
			motor.stop()
	ride = 0.0 if play_intro else DRIVE
	drop = 1.0 if checkpoint else 0.0
	pause = false
	climbing = false
	leaving_ladder = false
	climb_speed = 0
	on_lift = false
	loft_route = false
	hood_angle = 0
	hand_item = ""
	inspected = false
	revived = checkpoint
	silent = false
	ambushing = false
	age = 0
	reload_time = 0
	auto_load = 0
	roll_time = -1
	cut_time = -1
	roll_rest = 0
	protection = 0
	firing_stride = 0
	vault_time = -1
	crossing = 0
	speed = 0
	flash = 0
	fade = 0
	last_dir = 1
	aiming = false
	focus = false
	crouch = false
	sprint = false
	fired = false
	note_left = 0
	said.clear()
	patrol.clear()
	cut_path.clear()
	bullets.clear()
	gunfire.clear()
	sparks.clear()
	station.reset()
	route.reset(checkpoint,station.anchors)
	end_use()
	look.reset()
	hero.place(LANDING if checkpoint else 116.0, FLOOR_Y)
	hero.armed = false
	hero.has_knife = checkpoint
	hero.visible = not play_intro
	hero.animate(0)
	ammo = 0
	combat.reserve = 0
	feeder.place(452,FLOOR_Y)
	feeder.face = 1
	feeder.feeding = true
	feeder.sleeping = true
	victim.place(477,FLOOR_Y)
	victim.face = 1
	victim.sleeping = true
	victim.prone = true
	victim.z_index = -1
	street.place(1678,FLOOR_Y)
	scavenger.place(2208,FLOOR_Y)
	scavenger.sleeping = true
	lookout.place(2584,FLOOR_Y)
	clerk.place(station.anchors.clerk.x,FLOOR_Y)
	clerk.sleeping = true
	for e: Figure in [feeder,victim,street,clerk,scavenger,lookout]:
		e.animate(0)
	crowd.reset(self)
	select_actors()
	camera = -680.0 if play_intro else (914.0 if checkpoint else 0.0)
	if forest:
		forest.volume_db = -7
	if checkpoint:
		say("В сервисе есть пикап. Зайду через магазин.",4.0)
	redraw_stage()

func select_actors() -> void:
	feeder.visible = not on_highway
	victim.visible = not on_highway
	street.visible = area()=="road"
	clerk.visible = inside
	scavenger.visible = street.visible
	lookout.visible = street.visible
	foes.clear()
	if on_highway:
		if inside:
			foes.append(clerk)
		elif district.room=="":
			foes.assign([street,scavenger,lookout])
		crowd.select(self)
		for actor in foes:
			actor.contact_draw = landscape.bay.passages.draw_contact if inside else Callable()
	else:
		foes.append(feeder)
		if revived:
			foes.append(victim)

func busy() -> bool:
	return page!="" or super.busy() or repair.leaving or ride<DRIVE or vault_time>=0 or climbing or (drop>0 and drop<1)

func free_to_act() -> bool:
	return not busy() and roll_time<0 and cut_time<0 and not look.waiting

func say(line: String, seconds := 2.5) -> void:
	note = line
	note_left = maxf(seconds,1.3+line.length()*0.05)

func once(key: String, line: String, seconds := 2.5) -> void:
	if not said.has(key):
		said[key] = true
		say(line,seconds)

func target() -> Vector2:
	if holding in Traffic.STOPS:
		return Traffic.handle(holding)
	if holding in repair.targets:
		return repair.targets[holding]
	if holding=="truck":
		return hero.position+Vector2(-65,-33)
	if holding in GATES:
		return Vector2(GATES[holding],138)
	if using_mouse and hero.armed:
		return super.target()
	return hero.position + Vector2(last_dir*130,-35+hero.low*12)

func dodge(direction: int = 0) -> void:
	if not busy() and roll_rest<=0 and cut_time<0 and roll_time<0:
		cancel_hold()
		look.cancel()
		super.dodge(direction)

func fire(point: Vector2) -> void:
	if hero.armed:
		cancel_hold()
		hero.reaching = 0
		hero.pickup_time = -1
		super.fire(point)

func load_clip() -> void:
	if hero.armed:
		super.load_clip()

func slash(point: Vector2) -> void:
	if not hero.has_knife or busy() or cut_time>=0 or roll_time>=0 or reload_time>0:
		return
	cancel_hold()
	ambushing = false
	# With no sidearm the survivor follows his feet. Turn to meet an ambush.
	if not hero.armed:
		var nearest := 55.0
		for e in foes:
			var distance := absf(e.position.x-hero.position.x)
			if e.hp>0 and distance<nearest and same_section(e):
				nearest = distance
				point = e.position
				last_dir = 1 if point.x>hero.position.x else -1
				ambushing = e.feeding and distance<=36 and hero.low>0.8
	super.slash(point)

func update_stance(dt: float, approaching_low := false) -> bool:
	var committed := ambushing and cut_time>=0 and cut_time<=Knife.HIT
	return super.update_stance(dt,approaching_low or committed)

func swing() -> void:
	for e in foes:
		var dx := (e.position.x-hero.position.x)*hero.face
		if e.hp<=0 or dx<=0 or dx>36 or not same_section(e):
			continue
		blade_contact = true
		var quiet := e.feeding and hero.low>0.8 and e.face==hero.face
		if quiet:
			silent = true
			e.awake = true
			e.sleeping = false
			e.feeding = false
		damage(e,Combat.HP if quiet else 35,true)

func shot_sound() -> void:
	var environment := "room" if inside or district.room!="" else "road"
	crowd.noise(self)
	sound("pistol_"+environment+str(ammo%2),-3.5)

func discharge() -> void:
	super.discharge()
	bullets.back().v = muzzle_dir*gunfire.SPEED
	gunfire.shoot(flash_at,muzzle_dir,hero.face)
	# Show the impulse on the same frame as the muzzle flash.
	hero.animate(0, target())

func draw_gunfire() -> void:
	gunfire.paint(effects)

func _draw_effects() -> void:
	super._draw_effects()
	if inside:
		landscape.shop_front(effects)
		landscape.in_hand(effects)
	elif holding in Traffic.STOPS:
		landscape.traffic.tool(effects,self)

func fly_bullets(dt: float) -> void:
	# Clip at the first solid surface. Sweep to that point so even a very fast
	# round can hit a head close to a wall. The streak ends at the impact.
	for i in range(bullets.size()-1,-1,-1):
		var b := bullets[i]
		var origin: Vector2 = b.start
		var end: Vector2 = b.pos+b.v*dt
		var surface := false
		if inside:
			for key in GATES:
				var x: float = GATES[key]
				if shut(key) and (origin.x-x)*(end.x-x)<=0 and end.x!=origin.x:
					end = origin.lerp(end,(x-origin.x)/(end.x-origin.x))
					surface = true
		if inside and end.y!=origin.y:
			var plane: Vector2 = station.anchors.loft_left
			var hit := (plane.y-origin.y)/(end.y-origin.y)
			if hit>0 and hit<=1:
				var point := origin.lerp(end,hit)
				if point.x>=plane.x-12 and point.x<=station.anchors.loft_right.x+12:
					end = point
					surface = true
		if end.y>origin.y:
			var level := FLOOR_Y
			if inside and repair.level==0 and not repair.lowering and origin.y<DECK and end.y>=DECK:
				var cross_x := lerpf(origin.x,end.x,(DECK-origin.y)/(end.y-origin.y))
				if cross_x>=DECK_LEFT and cross_x<=DECK_RIGHT:
					level = DECK
			if end.y>=level:
				end = origin.lerp(end,clampf((level-origin.y)/(end.y-origin.y),0,1))
				surface = true
		# One tick can cross two overlapping silhouettes. Stop at the
		# closest hit on the swept segment, whichever way we are facing.
		var victim_hit: Figure
		var first_hit: Impact
		for enemy in foes:
			if not enemy.hp:
				continue
			var contact := shot_contact(enemy,origin,end,b.get("aim",Vector2.INF))
			if contact and (not first_hit or origin.distance_squared_to(contact.point)<origin.distance_squared_to(first_hit.point)):
				first_hit = contact
				victim_hit = enemy
		if first_hit:
			end = first_hit.point
			damage(victim_hit,zone_damage(first_hit),false,first_hit)
		elif surface:
			spray(end,-1 if b.v.x>0 else 1,5,true)
		if b.v.dot(end-b.pos)>0.0:
			gunfire.streak(b.pos,end)
		if first_hit or surface or end.x<camera-8 or end.x>camera+WIDTH+8 or end.y<0:
			bullets.remove_at(i)
		else:
			b.start = end
			b.pos = end

func shot_contact(e: Figure, a: Vector2, b: Vector2, aim := Vector2.INF) -> Impact:
	if on_platform and e.position.y-hero.position.y>45:
		return null
	return Impact.trace(e,a,b,aim)

func zone_damage(contact: Impact) -> int:
	if not contact:
		return 0
	match contact.zone:
		Impact.Zone.HEAD: return Combat.HP
		Impact.Zone.TORSO: return 50
		_: return 25

func shot_damage(e: Figure, a: Vector2, b: Vector2) -> int:
	return zone_damage(shot_contact(e,a,b))

func fall_limits(e: Figure) -> Vector2:
	if district.room!="":return Vector2(15,district.WIDTHS[district.room]-15)
	if not inside:
		return Vector2(BARRICADE_LIMIT-10,ROAD_END+10) if on_highway else Vector2(26,TREE_START)
	var span := station.limits(e.position.x,14,2)
	span.y = minf(span.y,station.width-16)
	return span

func shot_limit() -> float:
	return INF

func blocks_shot(a: Vector2, b: Vector2) -> bool:
	return inside and station.blocked(a.x,b.x)

func shut(key: String) -> bool:
	return station.closed(key)

func same_section(e: Figure) -> bool:
	return not climbing and not on_platform and not blocks_shot(hero.position,e.position)

func space_bodies(body: Figure, next: float) -> float:
	if body==hero and (climbing or on_platform):
		return next
	return super.space_bodies(body,next)

func low_ceiling(x: float) -> bool:
	return not on_highway and x>TREE_START and x<TREE_END

func reachable_x(body: Figure, delta_x: float) -> float:
	var x := body.position.x
	var next := x+delta_x
	if body==hero and on_loft:
		return clampf(next,station.anchors.loft_left.x,station.anchors.loft_right.x)
	if body==hero and on_lift:
		return clampf(next,DECK_LEFT,DECK_RIGHT)
	if district.room!="":
		next = clampf(next,27,district.WIDTHS[district.room]-26)
	elif inside:
		var bounds := station.limits(x,30,DOOR_GAP)
		next = clampf(next,bounds.x,bounds.y)
	elif on_highway:
		next = clampf(next,BARRICADE_LIMIT,ROAD_END)
	else:
		next = clampf(next,36,LEDGE)
		if body!=hero or (hero.low<0.96 and roll_time<0):
			if x<=TREE_START:
				next = minf(next,TREE_START)
			elif x>=TREE_END:
				next = maxf(next,TREE_END)
		next = minf(next,RAIL-12) if x<RAIL else maxf(next,RAIL+12)
	return space_bodies(body,next)

func wake(e: Figure) -> void:
	e.feeding = false
	patrol.erase(e)
	super.wake(e)

func enemy_tick(e: Figure, dt: float) -> void:
	var dx := hero.position.x-e.position.x
	if not e.hp:
		super.enemy_tick(e,dt)
		return
	if not same_section(e):
		e.windup = -1
		e.stride(0,dt)
		e.animate(dt)
		return
	if e.feeding:
		if not hero.has_knife or absf(dx)>68 or (hero.low>0.65 and roll_time<0):
			e.animate(dt)
			return
		wake(e)
	if patrol.has(e):
		var p: Dictionary = patrol[e]
		p.time -= dt
		if p.time>0 or absf(dx)>90:
			var step := 0.0
			if absf(dx)>52:
				if absf(p.goal-e.position.x)<1.5:
					p.goal = p.home+42 if p.goal<p.home else p.home-42
				e.face = 1 if p.goal>e.position.x else -1
				step = move_body(e,e.face*11*dt)
			e.stride(step,dt)
			e.animate(dt)
			return
		wake(e)
	if e.rising<0.35 and e.prone:
		e.prone = false
	if e.rising<=0.32 and e.windup<0 and e.push<=0 and e.hurt<=0:
		e.face = 1 if dx>0 else -1
	super.enemy_tick(e,dt)

func ambush() -> void:
	if not revived and feeder.hp==0 and hero.position.x>=498:
		revived = true
		victim.sleeping = false
		victim.awake = true
		victim.z_index = 0
		victim.rising = 0.93
		victim.alert = 1.2
		foes.append(victim)
		sound("grunt",-7)
		say("Да он же был мёртв…",1.65)

func near() -> String:
	return route.nearby(self)

func begin_use() -> void:
	if use_down or (not free_to_act() and not (climbing and not pause and hero.hp>0)):
		return
	use_down = true
	var key := near()
	if key.is_empty():
		return
	if key=="service" and inside and not inspected:
		return
	if route.items.has(key):
		if reload_time>0:
			return
		var armed_before := hero.armed
		var anchor: Vector2 = route.pickup_anchor(key)
		var kind: String = route.items[key][4]
		route.take(key,self)
		if not route.items.has(key):
			hand_item = kind
			first_pick = true
			hero.pickup_time = 0
			hero.pickup_target = anchor
			hero.pickup_armed = armed_before
			hero.picking_knife = key=="knife"
		return
	if reload_time<=0 and not climbing:
		holding = key
		if key in repair.targets or key in Traffic.STOPS:
			var grip: Vector2 = Traffic.handle(key) if key in Traffic.STOPS else repair.targets[key]
			last_dir = 1 if not key.begins_with("fit_") and hero.position.x<grip.x else -1
			hero.pickup_time = -1
			look.reset(last_dir)
		elif key=="truck":
			last_dir = -1
		elif key in GATES:
			last_dir = 1 if hero.position.x<GATES[key] else -1
		hold_sec = 0

func cancel_hold() -> void:
	holding = ""
	hold_sec = 0

func end_use() -> void:
	use_down = false
	cancel_hold()

func hold_time() -> float:
	return Repair.SECONDS.get(holding,HOLD)

func use_tick(dt: float) -> void:
	if holding!="" and (not free_to_act() or holding!=near()):
		cancel_hold()
	if holding!="":
		hold_sec += dt
		if hold_sec>=hold_time():
			var action := holding
			cancel_hold()
			activate(action)
	hero.reaching = move_toward(hero.reaching,1.0 if holding!="" else 0.0,dt*6)
	if holding in Traffic.STOPS:
		hero.handle = Traffic.grip(self)
	elif holding in repair.targets:
		hero.handle = repair.targets[holding]
		if holding=="chain":
			hero.handle.y += sin(hold_sec*PI*5)*8
	elif holding=="truck":
		hero.handle = station.anchors.hood-Vector2(0,12*hood_angle)
	elif holding in GATES:
		hero.handle = Vector2(GATES[holding],138)
	elif hero.reaching<=0:
		hero.handle = Vector2.ZERO

func activate(action: String) -> void:
	if action in district.spots():
		district.activate(action,self)
		return
	if action in Repair.LABELS:
		repair.activate(action,self)
		return
	if GATES.has(action):
		if door_open[action]:
			for person: Figure in [hero]+foes:
				if person.hp>0 and absf(person.position.x-GATES[action])<DOOR_GAP:
					say("Нужно освободить проход.",1.3)
					return
		door_open[action] = not door_open[action]
		sound("loaded",-8)
		return
	match action:
		"shop", "service":
			if action=="service" and not inspected:
				say("Заперто изнутри. Попробую через магазин.")
				sound("click")
				return
			transit = action
			crossing = CROSS_TIME
			look.cancel()
			focus = false
			speed = 0
			hero.weight = 0
			cancel_hold()
			sound("roll",-11)
		"shutter":
			say("Нет питания. В мастерскую можно попасть через магазин.",3.3)
			sound("click")
		"truck":
			inspected = true
			district.target = "pickup"
			say("Аккумулятор снят, фильтра нет. И бак пустой.",3.1)
			sound("loaded",-9)

func clear_doorway(at: float) -> void:
	# Make room on each side starting with the nearest pursuer. Leave
	# corpses where they fell and preserve the order of the living.
	var standing := foes.filter(func(e): return e.hp>0)
	standing.sort_custom(func(a,b): return absf(a.position.x-at)<absf(b.position.x-at))
	var left := at-55
	var right := at+55
	for e in standing:
		var upper: float = district.WIDTHS[district.room]-26 if district.room!="" else (station.width-30 if inside else ROAD_END)
		if (e.position.x<at and left>=30) or right>upper:
			e.position.x = minf(e.position.x,left)
			left = e.position.x-CONTACT
		else:
			e.position.x = maxf(e.position.x,right)
			right = e.position.x+CONTACT

func change_area() -> void:
	# Indoor and outdoor actors retain their wounds and position. Only live
	# pursuers forget the player. No temporary combat effects cross the door.
	if transit in district.spots():
		district.enter(transit,self)
		return
	crowd.suspend(self)
	inside = not inside
	select_actors()
	var at: float = station.anchors.shop_exit.x if inside else ENTRY
	if transit=="service":
		at = station.anchors.bay_exit.x if inside else SERVICE
	clear_doorway(at)
	last_dir = -1 if (inside and transit=="service") or (not inside and transit=="shop") else 1
	hero.position = Vector2(at,FLOOR_Y)
	hero.face = last_dir
	hero.yaw = last_dir
	hero.low = 0
	hero.run = 0
	hero.reaching = 0
	look.reset(last_dir)
	hero.animate(0,target())
	bullets.clear()
	gunfire.clear()
	sparks.clear()
	cut_path.clear()
	flash = 0
	note_left = 0
	protection = 1.0
	camera = camera_goal()
	if inside:
		save_point("store")
	if inside and not inspected:
		once("shop","Кассу выдвинули. На полках тоже почти пусто.",3.5)
	if not inside and inspected:
		if route.items.has("filter"):
			once("road","Впереди фургон техпомощи. Проверю, что осталось.",3.0)
		elif route.items.has("battery"):
			once("generator","За фургоном генератор. Может, там есть аккумулятор.",3.0)

func fade_tick(dt: float) -> void:
	var before := crossing
	crossing = maxf(0,crossing-dt)
	var progress := 1.0-crossing/CROSS_TIME
	fade = smoothstep(0,0.44,progress)*(1-smoothstep(0.56,1,progress))
	if before>CROSS_TIME*0.5 and crossing<=CROSS_TIME*0.5:
		change_area()
	if forest:
		forest.volume_db = lerpf(-19 if inside or district.room!="" else -7,-36,fade)
	if crossing<=0:
		fade = 0
	redraw_stage()

func traverse() -> void:
	if climbing and not pause:
		if hero.position.y==FLOOR_Y or hero.position.y==landing_y:
			leave_ladder(hero.position.y==landing_y)
		return
	if not free_to_act() or reload_time>0:
		return
	var x := hero.position.x
	if not on_highway and absf(x-RAIL)<32:
		cancel_hold()
		vault_from = x
		vault_time = 0.0
		hero.face = 1 if x<RAIL else -1
		hero.yaw = hero.face
		last_dir = hero.face
		look.reset(last_dir)
		speed = 0
		sound("roll",-12)
	elif inside:
		var stock := absf(x-station.anchors.loft_right.x)<22
		if not stock and (repair.level!=0 or repair.lowering or absf(x-LADDER)>=22):
			return
		loft_route = stock
		cancel_hold()
		look.cancel()
		climbing = true
		leaving_ladder = false
		climb_speed = 0
		hero.ladder_turn = 0
		hero.ladder_height = FLOOR_Y-landing_y
		hero.ladder_rise = FLOOR_Y-hero.position.y
		hero.pickup_time = -1
		hero.reaching = 0
		speed = 0

func leave_ladder(above: bool) -> void:
	leaving_ladder = true
	on_lift = above and not loft_route
	if hero.ladder_turn>=0.99:
		last_dir = -1 if loft_route else (1 if above or inspected else -1)
		hero.face = last_dir
		hero.yaw = last_dir
		hero.pitch = 0
		hero.ready_weight = 0.58
		look.reset(last_dir)
		sound("step",-12)

func climb_tick(dt: float) -> void:
	var x := hero.position.x
	hero.run = move_toward(hero.run,0,dt*6)
	hero.low = move_toward(hero.low,0,dt*6)
	if leaving_ladder:
		hero.ladder_turn = move_toward(hero.ladder_turn,0,dt/TURN_TIME)
		if hero.ladder_turn==0:
			if hero.position.y==FLOOR_Y:
				loft_route = false
			climbing = false
			leaving_ladder = false
			hero.ladder_rise = -1
		hero.animate(dt)
		return
	if x!=ladder_x or hero.ladder_turn<1:
		hero.position.x = move_toward(x,ladder_x,dt*57)
		if hero.stride(hero.position.x-x,dt):
			sound("step",-13)
		# Start stowing the gun during the last approach step. Keep the feet
		# under player control until centred on the actual ladder.
		var limit := 1.0 if hero.position.x==ladder_x else 0.2
		hero.ladder_turn = move_toward(hero.ladder_turn,limit,dt/TURN_TIME)
		hero.animate(dt)
		return
	var start := FLOOR_Y-hero.position.y
	climb_speed = move_toward(climb_speed,climb_axis*CLIMB_SPEED,320*dt)
	hero.position.y = clampf(hero.position.y-climb_speed*dt,landing_y,FLOOR_Y)
	var height := FLOOR_Y-hero.position.y
	hero.ladder_rise = height
	if floori(height/6)!=floori(start/6) and height>0 and hero.position.y>landing_y:
		sound("step2",-12)
	if (hero.position.y==FLOOR_Y and climb_speed<0) or (hero.position.y==landing_y and climb_speed>0):
		leave_ladder(hero.position.y==landing_y)
	hero.animate(dt)

func vault_tick(dt: float) -> void:
	vault_time += dt
	var t := minf(vault_time/VAULT_TIME,1)
	var lift := 25*sin(PI*t)
	hero.position = Vector2(lerpf(vault_from,RAIL+22*hero.face,smoothstep(0,1,t)),FLOOR_Y-lift)
	hero.animate(dt)
	hero.pose.vault(t,(RAIL-hero.position.x)*hero.face,25-lift)
	hero.book.action("vault",t)
	if t>=1:
		vault_time = -1
		hero.position.y = FLOOR_Y
		sound("step2",-7)

func road_y(x: float) -> float:
	return FLOOR_Y-RAMP_HEIGHT*clampf((x-RAMP_START)/(LEDGE-RAMP_START),0.0,1.0)

func on_boards() -> void:
	hero.position.y = road_y(hero.position.x)
	if roll_time>=0:
		return
	# Each boot samples the board beneath it, even when only one is on it.
	for leg: Array in hero.pose.legs:
		var x: float = hero.position.x+hero.face*leg[2].x
		var step := hero.position.y-road_y(x)
		leg[2].y += step
		leg[1] = hero.pose.joint(leg[0],leg[2],11.32,11.45,1)
		if x>RAMP_START and x<LEDGE:
			leg[3] += hero.face*atan2(RAMP_HEIGHT,LEDGE-RAMP_START)

func drop_tick(dt: float) -> void:
	drop = minf(1.0,drop+dt/DROP_TIME)
	var flight := clampf(drop/0.74,0,1)
	var impact := smoothstep(0.63,0.78,drop)*(1-smoothstep(0.78,1.0,drop))
	hero.position.x = lerpf(LEDGE,LANDING,1-pow(1-drop,1.55))
	hero.position.y = FLOOR_Y-RAMP_HEIGHT*(1-flight*flight)-4*sin(PI*flight)
	hero.low = 0.58*impact
	hero.run = move_toward(hero.run,0,dt*4)
	hero.weight = move_toward(hero.weight,0,dt*4.5)
	hero.animate(dt)
	hero.pose.step_off(flight)
	hero.book.action("drop",flight)
	if drop-dt/DROP_TIME<0.74 and drop>=0.74:
		sound("step2")
	if drop>=1:
		speed = 0
		on_highway = true
		select_actors()
		save_point("road")
		say("Заправка. Может, в мастерской осталась машина.",3.8)

func end_drive() -> void:
	ride = DRIVE
	camera = 0
	hero.visible = true
	hero.modulate = Color.WHITE
	hero.position = Vector2(119,FLOOR_Y)
	hero.low = 0
	hero.weight = 0
	if motor:
		motor.stop()
	hero.animate(0)
	redraw_stage()

func wagon_swing() -> float:
	return smoothstep(4.62,5.14,ride)*(1-smoothstep(5.91,6.40,ride))

func drive_tick(dt: float) -> void:
	ride += dt
	var t := clampf(ride/4.6,0,1)
	# Brake to rest after coasting with a failed engine.
	camera = -680.0*(1-t)*(1-t*0.48)
	if motor:
		motor.pitch_scale = 1.0-0.44*smoothstep(1.5,3.9,ride)
		motor.volume_db = -7-40*smoothstep(2.8,3.7,ride)
	if ride>=2.25 and ride-dt<2.25:
		sound("strike",-8)
	if ride>=3.6 and ride-dt<3.6:
		say("Да не может быть… Сегодня точно не мой день.",3.1)
	if ride>4.62:
		hero.visible = true
		var exit_step := smoothstep(4.88,5.65,ride)
		hero.modulate = Color("#536464").lerp(Color.WHITE,exit_step)
		hero.low = 0.84*(1.0-smoothstep(5.20,5.95,ride))
		hero.position.x = 110-4*sin(PI*exit_step)+9*smoothstep(5.65,6.48,ride)
		hero.weight = 0.52*sin(PI*smoothstep(5.12,6.48,ride))
		hero.phase = 0.5+0.46*smoothstep(5.10,6.46,ride)
		hero.animate(dt)
		var latch := Vector2(132-28*cos(1.22*wagon_swing()),145+9*sin(1.22*wagon_swing()))
		hero.pose.exit_wagon(ride,hero.local_point(latch-hero.position))
		hero.book.action("wagon",inverse_lerp(4.62,6.48,ride))
		if ride-dt<5.35 and ride>=5.35:
			sound("step",-11)
	if ride-dt<6.39 and ride>=6.39:
		sound("loaded",-10)
	if ride>=DRIVE:
		end_drive()
	redraw_stage()

func camera_goal() -> float:
	var lead := 0.0
	if focus:
		var dx := cursor.x-WIDTH*0.5 if using_mouse else 160.0*last_dir
		lead = clampf(dx*0.72,-100,100)
	var length: float = district.WIDTHS.get(district.room,station.width if inside else ROAD_END+126)
	var framing := WIDTH*0.5 if inside else 164.0
	return clampf(hero.position.x-framing+lead,0,length-WIDTH)

func room_at(x: float) -> String:
	return station.at(x).id

func redraw_stage() -> void:
	if inside:
		station.visit(hero.position.x)
	# Keep the fractional pan until the 384-unit canvas reaches the display.
	# At a walk each tick advances only two thirds of a world pixel.
	position.x = -camera
	landscape.cam = camera
	landscape.queue_redraw()
	effects.queue_redraw()

func _physics_process(dt: float) -> void:
	climb_axis = int(Input.is_physical_key_pressed(KEY_W))-int(Input.is_physical_key_pressed(KEY_S))
	super._physics_process(dt)

func tick(dt: float, axis: int) -> void:
	if pause or finished or page!="":
		return
	checkpoints.toast = move_toward(checkpoints.toast,0.0,dt)
	age += dt
	if repair.leaving:
		repair.ride(self,dt)
		return
	repair.update(self,dt)
	gunfire.advance(dt,self)
	note_left = maxf(0,note_left-dt)
	if ride<DRIVE:
		drive_tick(dt)
		return
	if crossing>0:
		fade_tick(dt)
		return
	if not hero.hp:
		hero.animate(dt)
		cancel_hold()
		projectiles(dt)
		redraw_stage()
		return
	crowd.tick(self,dt)
	flash = maxf(0,flash-dt)
	protection = maxf(0,protection-dt)
	focus = aiming and hero.armed and not busy() and roll_time<0 and cut_time<0 and holding==""
	if inside:
		var hood_goal := 1.0 if inspected and not repair.engine_done() else smoothstep(0.08,HOLD,hold_sec) if holding=="truck" else 0.0
		hood_angle = move_toward(hood_angle,hood_goal,dt*3.6)
		station.advance(dt,hero.position.x)
	if climbing:
		climb_tick(dt)
	elif vault_time>=0:
		vault_tick(dt)
	elif drop>0 and drop<1:
		drop_tick(dt)
	else:
		var align_dx := 0.0
		if holding in Traffic.STOPS:
			if axis!=0:
				cancel_hold()
			else:
				var stand := Traffic.handle(holding).x-15*last_dir
				align_dx = clampf(stand-hero.position.x,-64*dt,64*dt)
		elif holding in repair.targets and axis==0:
			var dock: Vector2 = repair.targets[holding]
			var reach := 16.0 if holding.begins_with("fit_") else 12.0
			move_body(hero,clampf(dock.x-reach*last_dir-hero.position.x,-52*dt,52*dt))
		elif holding=="truck" and axis==0:
			move_body(hero,clampf(HOOD+11-hero.position.x,-80*dt,80*dt))
		elif holding in GATES and axis==0 and not door_open[holding]:
			move_body(hero,clampf(GATES[holding]-13*last_dir-hero.position.x,-54*dt,54*dt))
		var reserve_before := combat.reserve
		move_man(dt,axis,align_dx)
		if combat.reserve<reserve_before:
			pack.spend("ammo",reserve_before-combat.reserve)
		ambush()
		if not on_highway and hero.position.x>=RAMP_START-20:
			on_boards()
		if not on_highway and hero.position.x>=LEDGE and axis>0 and free_to_act():
			cancel_hold()
			hero.face = 1
			hero.yaw = 1
			last_dir = 1
			drop_tick(dt)
	use_tick(dt)
	if area()=="road":
		district.traffic.advance(self,dt)
	if (holding in repair.targets or holding in Traffic.STOPS) and axis==0:
		hero.pose.service(hero.local_point(hero.handle-hero.position),hero.reaching,hold_sec/hold_time(),holding)
		if holding in ["chain","pour","terminal","donor"] or holding.begins_with("fit_"):
			var clip := "fit_filter" if holding.begins_with("fit_") else ("terminal" if holding=="donor" else holding)
			hero.book.action(clip,hold_sec/hold_time())
	if crossing>0 or repair.leaving or page!="":
		return
	projectiles(dt)
	for e in foes:
		enemy_tick(e,dt)
	if ammo==0 and combat.reserve>0 and auto_load<=0 and hero.armed and hero.pickup_time<0:
		load_clip()
	if area()=="road" and hero.position.x>ROAD_END-48:
		once("limit","Шоссе уходит за перевал. Дальше только на колёсах.",2.5)
	camera = lerpf(camera,camera_goal(),1-exp(-5.9*dt))
	redraw_stage()
