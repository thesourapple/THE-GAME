extends SceneTree

const Impact := preload("res://side/impact.gd")
const Z := Impact.Zone
const DT := 1.0/60
var g
var e
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func reset_enemy(moving := false) -> void:
	e.place(1440,170)
	e.kind = 1
	e.awake = true
	if moving:
		e.stride(-4.0,0.12)
	e.animate(0)
	g.sparks.clear()
	g.bullets.clear()

func fire_at(at: Vector2) -> void:
	var from := at-Vector2(30,0)
	g.bullets.append({"start":from,"pos":from,"v":Vector2(2400,0),"aim":at})
	g.fly_bullets(DT)
	check(g.bullets.is_empty() and not g.sparks.is_empty(),"shot reached enemy")

func reactions() -> void:
	reset_enemy()
	var wrist: Vector2 = e.pose.arms[1][2]
	var other: Vector2 = e.pose.arms[0][2]
	var target: Vector2 = e.point(wrist)
	fire_at(target)
	check(e.hp==75 and e.impact.zone==Z.ARM and e.impact.limb==1,"exposed forearm targeted")
	check(g.sparks[0].pos.distance_to(target)<1,"particles start at contact")
	e.animate(0.06)
	check(e.pose.arms[1][2].distance_to(wrist)>e.pose.arms[0][2].distance_to(other)+2,"struck wrist recoils first")
	e.animate(0.28)
	check(e.impact==null and not e.collapse,"recovery releases the pose")

	reset_enemy()
	var boot: Vector2 = e.pose.legs[1][2]
	var pelvis: Vector2 = e.pose.hip
	fire_at(e.point(boot))
	check(e.hp==75 and e.impact.zone==Z.LEG and e.impact.limb==1,"near leg hit")
	e.animate(0.08)
	check(e.pose.legs[1][2].y>boot.y+2 and e.pose.hip.y<pelvis.y-3,"struck foot lifts as hip drops")
	check(e.pose.legs[0][2].y<3,"other foot supports the body")

	reset_enemy()
	# A forearm intercepting a partial tick must not steal a shot aimed
	# at the torso. A bullet that stops there must not hit the torso either.
	var body: Vector2 = e.point(e.pose.chest.lerp(e.pose.hip,0.55))
	e.pose.arms[1][2] = e.local_point(body-e.position)+Vector2(14,0)
	var a := body-Vector2(32,0)
	var b := body-Vector2(12,0)
	check(Impact.trace(e,a,b,body)==null,"no early damage through a wrist")
	check(Impact.trace(e,b,body,body).zone==Z.TORSO,"second sweep reaches torso")
	check(Impact.trace(e,a,body,body).zone==Z.TORSO,"same hit in a single sweep")
	check(Impact.trace(e,body,body)==null,"zero length trace")
	var chest: Vector2 = e.pose.chest
	fire_at(body)
	e.animate(0.06)
	check(e.hp==50 and e.impact.zone==Z.TORSO and e.pose.chest.x<chest.x-3,"torso flinch follows shot")
	var neck: Vector2 = e.pose.head
	fire_at(e.point(neck))
	check(e.hp==0 and not e.impact and e.collapse.zone==Z.HEAD,"fatal hit interrupts an existing flinch")
	check(e.collapse.start[e.collapse.HEAD].is_equal_approx(neck),"no reset between shots")

func fall_test(label: String, part: Impact.Zone, dir: Vector2, expected_side: int) -> void:
	var hip: Vector2 = e.pose.hip
	var head: Vector2 = e.pose.head
	var hit := Impact.new(part,e.point(head),dir,1,1)
	g.damage(e,100,part==Z.BLADE,hit)
	var s = e.collapse
	check(s.side==expected_side,label+" direction")
	check(e.windup<0 and e.hp==0 and e.push==0,label+" cancels attack and knockback")
	var inside := true
	var height := 0.0
	var contacts := 0
	var max_step := 0.0
	var contact_time := 0.0
	for i in 104:
		var prev: PackedVector2Array = s.points.duplicate()
		g.enemy_tick(e,DT)
		if s.landed:
			contacts += 1
			contact_time = s.age
		for j in s.points.size():
			var q: Vector2 = s.points[j]
			var r: float = s.RADIUS[j]-0.01
			max_step = maxf(max_step,q.distance_to(prev[j]))
			inside = inside and q.is_finite() and q.y>=r and q.x>=s.limits.x+r and q.x<=s.limits.y-r
		height = maxf(height,e.pose.hip.y)
	check(inside,label+" floor and room bounds")
	check(max_step<4.1,label+" no sudden joint jumps")
	check(contacts==1 and contact_time>0.08 and contact_time<0.8,label+" single delayed landing")
	check(height<hip.y+0.5,label+" no upward launch")
	check(s.settled and e.pose.head.y<9 and e.pose.hip.y<6,label+" comes to rest")
	var frozen: PackedVector2Array = s.points.duplicate()
	e.animate(1.0)
	check(frozen==s.points and not s.landed,label+" no drift or repeat thud")

func run() -> void:
	var scene = load("res://Highway.tscn").instantiate()
	root.add_child(scene)
	g = scene.get_node("Frame/Pixels/Road")
	g.set_physics_process(false)
	scene.get_node("HUD").set_process_input(false)
	g.end_drive()
	g.restart(true)
	g.camera = 1230
	e = g.street
	reactions()
	reset_enemy()
	fall_test("standing",Z.HEAD,Vector2.RIGHT,-1)
	reset_enemy(true)
	fall_test("moving",Z.HEAD,Vector2.RIGHT,1)
	reset_enemy()
	fall_test("from behind",Z.HEAD,Vector2.LEFT,1)
	reset_enemy(true)
	fall_test("knee",Z.LEG,Vector2.RIGHT,1)
	reset_enemy()
	e.windup = 0.47
	e.animate(0)
	fall_test("mid attack",Z.HEAD,Vector2.RIGHT,1)
	reset_enemy()
	e.sleeping = true
	e.feeding = true
	e.animate(0)
	fall_test("kneeling",Z.BLADE,Vector2.RIGHT,1)
	reset_enemy()
	g.damage(e,100,false)
	g.change_area()
	check(e.collapse.settled,"exiting during fall leaves a settled body")
	e = g.clerk
	e.place(g.GATES.stock-10,170)
	e.animate(0)
	fall_test("closed door",Z.TORSO,Vector2.RIGHT,1)
	e.place(g.GATES.stock-10,170)
	e.face = 1
	e.sleeping = true
	e.feeding = true
	e.animate(0)
	fall_test("kneeling against door",Z.HEAD,Vector2.RIGHT,1)
	g.restart(true)
	check(e.hp==100 and not e.collapse and not e.impact,"restart clears impacts")
	print("Impacts: ",checks," checks, ",failures," failures")
	scene.queue_free()
	await process_frame
	quit(1 if failures else 0)
