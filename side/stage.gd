extends Node2D

const Figure := preload("res://side/figure.gd")
const Impact := preload("res://side/impact.gd")
const Gait := preload("res://side/gait.gd")
const Combat := preload("res://combat.gd")
const Look := preload("res://side/aim_motion.gd")
const Hall := preload("res://side/relay.gd")
const FLOOR_Y := Hall.FLOOR_Y
const START := 109.0
const EXIT := 828.0
const WIDTH := 384.0
const LAST_CAMERA := 888.0-WIDTH
const CONTACT := 17.0
const Knife := preload("res://side/knife.gd")
const SURVIVOR := preload("res://side/survivor.png")
const WALK_SPEED := Gait.STRIDE/Gait.WALK_TIME

@onready var hero: Figure = $Man
@onready var initial_skin := hero.skin
@onready var foes: Array[Figure] = [$Guard,$Operator]
@onready var landscape := $Landscape
@onready var effects: Node2D = $Effects
var look := Look.new()
var hall: Hall
var inside := false
var crossing := 0.0
var speed := 0.0
var sprint := false
var crouch := false
var focus := false
var field_rules := false
var firing_stride := 0.0
var combat := Combat.new()
var ammo := Combat.CLIP
var reload_time := 0.0
var auto_load := 0.0
var roll_time := -1.0
var roll_dir := 1
var roll_end_x := 0.0
var roll_rest := 0.0
var last_dir := 1
var cut_time := -1.0
var cut_path: Array[Vector2] = []
var blade_contact := false
var protection := 0.0
var camera := 0.0
var age := 0.0
var door := 0.0
var finished := false
var pause := false
var cursor := Vector2(301,135)
var using_mouse := false
var bullets: Array[Dictionary] = []
var sparks: Array[Dictionary] = []
var flash := 0.0
var flash_at := Vector2.ZERO
var muzzle_dir := Vector2.RIGHT
var sounds := {}
var voices: Array[AudioStreamPlayer] = []
var audio_index := 0
var walked := false
var fired := false
var cut_once := false
var forest: AudioStreamPlayer
var runner: Figure

func _ready() -> void:
	effects.draw.connect(_draw_effects)
	hall = Hall.new()
	hall.z_index = -2
	add_child(hall)
	runner = Figure.new()
	runner.infected = true
	runner.skin = $Guard.skin
	add_child(runner)
	if DisplayServer.get_name() != "headless":
		setup_audio()
	reset()

func toggle_survivor() -> void:
	hero.skin = initial_skin if hero.skin==SURVIVOR else SURVIVOR
	hero.queue_redraw()

func setup_audio() -> void:
	for name_id in ["step","step2","step3","shot","shot2","click","loaded","roll","swish","strike","hit","cut","fall","grunt"]:
		sounds[name_id] = load("res://art/%s.wav" % name_id)
	for n in 8:
		var v := AudioStreamPlayer.new()
		add_child(v)
		voices.append(v)
	forest = AudioStreamPlayer.new()
	add_child(forest)
	forest.stream = preload("res://art/forest.wav")
	forest.finished.connect(forest.play)
	forest.play()

func sound(id: String, volume := -5.0) -> void:
	if voices.is_empty():
		return
	var v := voices[audio_index]
	audio_index = (audio_index+1)%voices.size()
	v.stream = sounds[id]
	v.pitch_scale = randf_range(0.94,1.04)
	v.volume_db = volume
	v.play()

func reset(room := false, carry := false) -> void:
	var hp := hero.hp
	inside = room
	landscape.visible = not room
	hall.visible = room
	hall.reset()
	if forest:
		forest.volume_db = -16 if room else -6
	runner.visible = room
	foes.assign([$Guard,$Operator,runner] if room else [$Guard,$Operator])
	camera = 0
	age = 0
	crossing = 0
	door = 0
	finished = false
	pause = false
	protection = 0
	speed = 0
	sprint = false
	crouch = false
	look.reset()
	if not carry:
		combat = Combat.new()
		ammo = Combat.CLIP
	else:
		combat.drops.clear()
	auto_load = 0
	reload_time = 0
	cut_time = -1
	cut_path.clear()
	blade_contact = false
	roll_time = -1
	roll_rest = 0
	last_dir = 1
	flash = 0
	walked = false
	fired = false
	cut_once = false
	bullets.clear()
	sparks.clear()
	hero.place(62 if room else START,FLOOR_Y)
	if carry:
		hero.hp = hp
	foes[0].place(258 if room else 311,FLOOR_Y)
	foes[1].place(564 if room else 628,FLOOR_Y)
	if room:
		foes[0].sleeping = true
		runner.place(858,FLOOR_Y)
		runner.kind = 2
	for e in foes:
		e.animate(0)
	hero.animate(0,Vector2(314,134))
	redraw_stage()

func _physics_process(dt: float) -> void:
	var axis := int(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))
	axis -= int(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	sprint = Input.is_key_pressed(KEY_SHIFT)
	crouch = Input.is_key_pressed(KEY_CTRL) or Input.is_physical_key_pressed(KEY_S)
	tick(dt,axis)

func redraw_stage() -> void:
	position.x = -roundf(camera)
	if not inside:
		landscape.redraw(camera,age,door)
	effects.queue_redraw()

func busy() -> bool:
	return pause or finished or hero.hp <= 0 or crossing>0

func target() -> Vector2:
	if using_mouse:
		return cursor + Vector2(camera if field_rules else roundf(camera),0)
	return hero.position + Vector2(130*last_dir,-36+hero.low*10)

func cleared() -> bool:
	return foes.all(func(e): return e.hp<=0)

func at_panel() -> bool:
	return inside and not hall.powered and cleared() and absf(hero.position.x-Hall.PANEL)<28

func interact() -> void:
	if at_panel() and not busy() and roll_time<0:
		hall.powered = true
		sound("loaded")
		sound("roll",-10)

func dodge(direction: int = 0) -> void:
	if busy() or roll_rest > 0 or roll_time >= 0 or cut_time >= 0:
		return
	roll_time = 0
	roll_dir = last_dir if direction == 0 else signi(direction)
	roll_end_x = hero.position.x + roll_dir*Gait.distance(Gait.ROLL_TIME)
	last_dir = roll_dir
	hero.face = roll_dir
	hero.weight = 0.0
	hero.run = 0
	hero.ready_weight = 1.0
	hero.yaw = roll_dir
	speed = 0
	look.reset(roll_dir)
	look.pitch = hero.pitch
	sound("roll")

func load_clip() -> void:
	if busy() or reload_time>0 or ammo==Combat.CLIP or combat.reserve<=0 or cut_time>=0:
		return
	look.cancel()
	auto_load = 0.0
	reload_time = Combat.LOAD_TIME

func fire(point: Vector2) -> void:
	if busy() or roll_time>=0 or cut_time>=0 or hero.kick>0.035 or look.waiting:
		return
	if reload_time>0 or ammo==0:
		sound("click")
		if ammo==0:
			load_clip()
		return
	look.request(point)
	var origin := hero.point(hero.pose.chest)
	var close := origin.distance_to(point)<26 and look.yaw*hero.face>0.85 and (point-origin).normalized().dot((hero.muzzle()-origin).normalized())>0.75
	if (close or look.can_fire(origin)) and hero.ready_weight>0.89 and (point.x-hero.position.x)*hero.face>0:
		discharge()

func discharge() -> void:
	var point := look.locked_point
	if field_rules:
		firing_stride = 0.30
	look.cancel()
	hero.kick = 0
	hero.animate(0,point)
	flash_at = hero.muzzle()
	var origin := hero.point(hero.pose.chest)
	var axis := hero.local_point(Vector2.RIGHT.rotated(hero.pose.weapon_angle))
	muzzle_dir = (point-flash_at).normalized() if (point-flash_at).dot(axis)>0.1 else axis
	flash = 0.062
	# Also sweep a near target when it lies inside the length of the gun.
	var start := point if origin.distance_to(point)<26 and (point-flash_at).dot(axis)<=0 else origin
	bullets.append({"pos":flash_at,"start":start,"v":muzzle_dir*460.0,"aim":point})
	ammo -= 1
	hero.kick = 0.16
	fired = true
	shot_sound()
	if ammo == 0 and combat.reserve>0:
		auto_load = 0.17
	for e in foes:
		if e.hp and absf(e.position.x-hero.position.x)<250 and same_section(e):
			wake(e)

func shot_sound() -> void:
	sound("shot" if ammo%2 else "shot2")

func slash(point: Vector2) -> void:
	if busy() or roll_time>=0 or cut_time>=0 or reload_time>0:
		return
	look.cancel()
	if absf(point.x-hero.position.x)>Look.BAND:
		look.side = 1 if point.x>hero.position.x else -1
	cut_time = 0
	cut_once = true
	cut_path.clear()
	blade_contact = false

func swing() -> void:
	for e in foes:
		var dx := (e.position.x-hero.position.x)*hero.face
		if e.hp>0 and dx>0 and dx<=36 and same_section(e):
			blade_contact = true
			damage(e,Combat.blade_damage(e.hp),true)

func same_section(e: Figure) -> bool:
	return not inside or hall.raised or e.position.x<Hall.LOW_LEFT

func wake(e: Figure) -> void:
	if e.awake:
		return
	e.awake = true
	e.alert = 0.44
	if e.sleeping:
		e.sleeping = false
		e.rising = 0.56
	sound("grunt",-15)

func fall_limits(e: Figure) -> Vector2:
	var span := Vector2(15,Hall.EXIT+20 if inside else EXIT+20)
	if inside and hall.needs_low_stance():
		if e.position.x<Hall.LOW_LEFT:
			span.y = Hall.LOW_LEFT
		elif e.position.x>Hall.LOW_RIGHT:
			span.x = Hall.LOW_RIGHT
	return span

func damage(e: Figure, amount: int, knife: bool, contact: Impact = null) -> void:
	if e.hp<=0:
		return
	if contact==null:
		var toward := 1 if e.position.x>hero.position.x else -1
		contact = Impact.new(Impact.Zone.BLADE if knife else Impact.Zone.TORSO,
				e.point(e.pose.chest),Vector2(toward,-0.3 if knife else 0.0))
	e.hp = maxi(0,e.hp-amount)
	if e.hp>0:
		wake(e)
	e.hurt = 0.21
	e.windup = -1
	e.push = 130 if knife else 38
	e.push_dir = signf(contact.direction.x)
	e.receive_impact(contact,fall_limits(e))
	spray(contact.point,1 if contact.direction.x>=0 else -1,12 if knife else 7)
	sound("cut" if knife else "hit")
	if e.hp==0 and knife and not field_rules:
		combat.drop(e.position)

func spray(at: Vector2, direction: int, count: int, metal := false) -> void:
	for n in count:
		var vel := Vector2(direction*randf_range(9,68),-randf_range(0,68))
		var color := Color("#ffcd72") if metal else (Color("#f65b42") if n%2==0 else Color("#bc3731"))
		sparks.append({"pos":at,"v":vel,"ttl":randf_range(0.24,0.55),"color":color})

func blocks_shot(a: Vector2, b: Vector2) -> bool:
	return inside and hall.blocks(a,b)

func shot_limit() -> float:
	return (1027 if inside else 789) if door<1 else INF

func shot_damage(e: Figure, a: Vector2, b: Vector2) -> int:
	return Combat.SHOT if Impact.trace(e,a,b)!=null else 0

func projectiles(dt: float) -> void:
	fly_bullets(dt)
	for i in range(sparks.size()-1,-1,-1):
		var s := sparks[i]
		s.v.y += 215*dt
		s.pos += s.v*dt
		s.ttl -= dt
		if s.ttl<=0 or s.pos.y>=FLOOR_Y:
			sparks.remove_at(i)

func fly_bullets(dt: float) -> void:
	for i in range(bullets.size()-1,-1,-1):
		var b := bullets[i]
		var dest: Vector2 = b.pos + b.v*dt
		var hit := blocks_shot(b.start,dest)
		if hit:
			spray(dest,-1,5,true)
		for e in foes:
			if not e.hp or hit:
				continue
			var contact: Impact = Impact.trace(e,b.start,dest,b.get("aim",Vector2.INF))
			if contact!=null:
				damage(e,Combat.SHOT,false,contact)
				hit = true
		if not hit and (dest.y>=FLOOR_Y or (dest.x>shot_limit() and dest.y>=89)):
			spray(dest,-1,5,true)
			hit = true
		if hit or dest.x < camera-8 or dest.x > camera+WIDTH+8 or dest.y < 0:
			bullets.remove_at(i)
		else:
			b.pos = dest
			b.start = dest

func reachable_x(body: Figure, delta_x: float) -> float:
	var x := body.position.x
	var edge := (Hall.EXIT if inside else EXIT) if door>=1 else (1008.0 if inside else 772.0)
	var next := clampf(x+delta_x,24,edge)
	var fits := body==hero and (roll_time>=0 or hero.low>=0.96)
	if inside and not fits and hall.needs_low_stance():
		if x<=Hall.LOW_LEFT:
			next = minf(next,Hall.LOW_LEFT)
		elif x>=Hall.LOW_RIGHT:
			next = maxf(next,Hall.LOW_RIGHT)
	return space_bodies(body,next)

func space_bodies(body: Figure, next: float) -> float:
	var x := body.position.x
	for other: Figure in [hero] + foes:
		if other==body or other.hp<=0:
			continue
		if other.position.x>x:
			next = minf(next,other.position.x-CONTACT)
		else:
			next = maxf(next,other.position.x+CONTACT)
	return next

func move_body(body: Figure, delta_x: float) -> float:
	var x := body.position.x
	var next := reachable_x(body,delta_x)
	body.position.x = next
	return next-x

func low_ceiling(x: float) -> bool:
	return inside and hall.under_shutter(x)

func update_stance(dt: float, approaching_low := false) -> bool:
	if low_ceiling(hero.position.x):
		hero.low = 1.0
		return true
	var low := crouch or approaching_low
	hero.low = move_toward(hero.low,1.0 if low else 0.0,dt*5.8)
	return low

func walk(dt: float, axis: int,align_dx := 0.0) -> void:
	var low := update_stance(dt)
	var run := sprint and not focus and not low and axis!=0 and cut_time<0
	firing_stride = maxf(0,firing_stride-dt)
	hero.run = move_toward(hero.run,1.0 if run else 0.0,dt*6.5)
	if axis!=0:
		last_dir = axis
		walked = true
	if not hero.armed and cut_time<0:
		look.update(dt,hero.position+Vector2(last_dir*90,-34),hero.point(hero.pose.chest),hero.position.x)
	elif cut_time<0:
		look.update(dt,target(),hero.point(hero.pose.chest),hero.position.x)
	else:
		# Pass through the centre while the hand is still empty at the belt.
		look.yaw = move_toward(look.yaw,float(look.side),dt*2/Knife.FREE)
	hero.yaw = look.yaw
	hero.pitch = look.pitch
	if hero.face*look.yaw<0:
		hero.face = -hero.face
		# Reflect about the current support interval, preserving foot placement.
		var support := lerpf(lerpf(0.45,0.37,hero.run),0.5,hero.low)
		hero.phase = fposmod(support-hero.phase,1.0)
	var ready := 1.0 if look.waiting or hero.kick>0 or cut_time>=0 or reload_time>0 else 1.0-hero.run
	if field_rules:
		ready = 1.0 if focus or firing_stride>0 or look.waiting or reload_time>0 or cut_time>=0 else 0.58*(1-hero.run)
	hero.ready_weight = move_toward(hero.ready_weight,ready,dt*9)
	var desired := 30.0 if focus else WALK_SPEED
	if low:
		desired = hero.pose.SNEAK
	elif run:
		desired = hero.pose.RUN if axis==hero.face else hero.pose.BACK_RUN
		if firing_stride>0 or look.waiting:
			desired = 75.0
	# Preserve instant ordinary steps. Only the extra sprint speed has inertia.
	if axis==0 or signf(speed)!=axis:
		speed = axis * minf(WALK_SPEED,desired)
	speed = move_toward(speed,axis*desired,dt*405.0)
	var stride_speed := speed
	if hero.pickup_time>=0:
		stride_speed *= smoothstep(0.13,0.31,hero.pickup_time)
	# Let the feet follow small interaction steps without changing aim or sprint.
	var delta_x := move_body(hero,stride_speed*dt+align_dx)
	if hero.stride(delta_x,dt):
		sound("step" if hero.phase<0.5 else "step2",-9.0+hero.run*3.0-hero.low*11.0)
	if cut_time>=0:
		if cut_time<Knife.FREE and cut_time+dt>=Knife.FREE:
			sound("swish")
		if cut_time<Knife.HIT and cut_time+dt>=Knife.HIT:
			swing()
		cut_time += dt
		if cut_time+0.000001>=Knife.DURATION:
			cut_time = -1
			cut_path.clear()
			blade_contact = false

func move_man(dt: float, axis: int,align_dx := 0.0) -> void:
	if auto_load>0:
		auto_load = maxf(0,auto_load-dt)
		if auto_load<=0:
			load_clip()
	if reload_time>0:
		reload_time = maxf(0,reload_time-dt)
		if reload_time<=0:
			var added := mini(Combat.CLIP-ammo,combat.reserve)
			ammo += added
			combat.reserve -= added
			sound("loaded")
	roll_rest = maxf(0,roll_rest-dt)
	if roll_time>=0:
		var after := minf(Gait.ROLL_TIME,roll_time+dt)
		# Work back from the endpoint so rounding the transform each frame
		# can't put a landing on the wrong side of the clearance boundary.
		var remaining := roll_dir*(Gait.distance(Gait.ROLL_TIME)-Gait.distance(after))
		var desired_x := roll_end_x-remaining
		var next := reachable_x(hero,desired_x-hero.position.x)
		hero.position.x = next
		roll_end_x -= desired_x-next
		# Pick the recovery pose before the last few pixels of travel. Recheck
		# the path because a moving zombie can shorten the roll at any point.
		update_stance(dt,low_ceiling(reachable_x(hero,roll_end_x-hero.position.x)))
		roll_time = after
		if roll_time>=Gait.ROLL_TIME:
			roll_time = -1
			roll_rest = 0.32
			hero.phase = 0.75
	else:
		walk(dt,axis,align_dx)
	var stroke := Knife.stroke_time(cut_time,blade_contact)
	hero.animate(dt,target(),roll_time,1-reload_time/Combat.LOAD_TIME if reload_time>0 else -1,stroke)
	if stroke>=Knife.SWEEP-0.005 and stroke<=Knife.HIGH:
		var tip := hero.blade_tip()
		if cut_path.is_empty() or tip.distance_squared_to(cut_path[-1])>0.25:
			cut_path.append(tip)
	if look.can_fire(hero.point(hero.pose.chest)) and hero.ready_weight>0.89:
		discharge()

func enemy_tick(e: Figure, dt: float) -> void:
	if not e.hp:
		e.animate(dt)
		if e.collapse and e.collapse.landed:
			sound("fall",-9)
		return
	var dx := hero.position.x-e.position.x
	var profile := e.enemy
	if not e.awake and absf(dx)<profile.notice_radius(e.sleeping) and same_section(e):
		wake(e)
	var moved := 0.0
	e.rising = maxf(0,e.rising-dt)
	if e.push>0:
		move_body(e,e.push_dir*e.push*dt)
		e.push = maxf(0,e.push-dt*490)
	if e.awake and hero.hp>0 and e.hurt<=0 and e.rising<=0:
		if e.windup>=0:
			var old := e.windup
			e.windup += dt / profile.attack_seconds
			if old<0.50 and e.windup>=0.50:
				sound("strike",-10)
				if dx*e.face>0 and absf(dx)<=profile.reach+2 and protection<=0:
					hero.hp = maxi(0,hero.hp-profile.damage)
					hero.hurt = 0.21
					protection = 0.77
					spray(hero.point(hero.pose.chest),e.face,8)
					sound("fall" if hero.hp==0 else "hit")
			if e.windup>=1:
				e.windup = -1
		elif absf(dx)<=profile.reach:
			e.windup = 0.0
		else:
			moved = move_body(e,e.face*profile.step(e.phase)*dt*e.slow_stride)
	if e.stride(moved,dt):
		sound("step3",-16)
	e.animate(dt)

func tick(dt: float, axis: int) -> void:
	if pause or finished:
		return
	if crossing>0:
		crossing = maxf(0,crossing-dt)
		if crossing==0:
			reset(true,true)
		return
	if not hero.hp:
		if hero.death<1.3:
			hero.animate(dt)
		return
	age += dt
	flash = maxf(0,flash-dt)
	protection = maxf(0,protection-dt)
	move_man(dt,axis)
	projectiles(dt)
	for e in foes:
		enemy_tick(e,dt)
	combat.tick(dt,hero.position)
	if ammo==0 and combat.reserve>0 and auto_load<=0:
		load_clip()
	if inside:
		hall.tick(dt,hero.position.x)
		door = hall.gate
		if hero.position.x>=Hall.EXIT and hero.hp>0:
			finished = true
	else:
		if cleared():
			door = minf(1.0,door+dt*0.89)
		if hero.position.x>=EXIT:
			crossing = 0.30
	var desired := clampf(hero.position.x - 136,0,Hall.MAX_SCROLL if inside else LAST_CAMERA)
	camera = lerpf(camera,desired,1-exp(-5.75*dt))
	redraw_stage()

func _draw_effects() -> void:
	if not inside:
		landscape.front(effects)
	for d in combat.drops:
		var a: Vector2 = d.pos-Vector2(3,6+sin(d.age*4))
		for i in 2:
			effects.draw_rect(Rect2(a+Vector2(i*3,0),Vector2(2,5)),Color("#f8b95b"))
			effects.draw_rect(Rect2(a+Vector2(i*3,0),Vector2(2,1)),Color("#ffefbd"))
	draw_gunfire()
	for s in sparks:
		effects.draw_rect(Rect2(s.pos.round(),Vector2(2,1)),s.color)
	if cut_path.size()>1 and hero.hp>0 and cut_time<Knife.RECOVER+0.02:
		draw_cut_trail()

func draw_gunfire() -> void:
	if flash>0:
		effects.draw_circle(flash_at,10,Color("#ffbf471e"))
		effects.draw_circle(flash_at,5,Color("#ffae5666"))
		effects.draw_line(flash_at,flash_at+muzzle_dir*8,Color("#fff2ac"),2)
	for b in bullets:
		var trail: Vector2 = b.v.normalized()
		effects.draw_line(b.pos-trail*9,b.pos,Color("#ffad4f94"),2)
		effects.draw_line(b.pos-trail*4,b.pos,Color("#fff8c6"),1)

func draw_cut_trail() -> void:
	# Sample the real tip in world space so the sweep follows a moving wrist.
	var fade := 1.0-smoothstep(Knife.HIGH-0.02,Knife.RECOVER+0.02,cut_time)
	var center := hero.point(hero.pose.chest)
	var last := cut_path.size()-1
	for i in range(1,last+1):
		var u := float(i-1)/last
		var v := float(i)/last
		var a := cut_path[i-1]
		var b := cut_path[i]
		var inner_a := a.lerp(center,0.04+0.23*sin(u*PI))
		var inner_b := b.lerp(center,0.04+0.23*sin(v*PI))
		var steel := Color(0.60,0.94,1.0,0.65*v*fade)
		effects.draw_primitive(PackedVector2Array([a,b,inner_b,inner_a]),
			PackedColorArray([steel,steel,Color(steel,0),Color(steel,0)]),PackedVector2Array())
		effects.draw_line(a,b,Color(0.96,1.0,0.94,fade*(0.24+0.76*v)),1.0+sin(u*PI))
