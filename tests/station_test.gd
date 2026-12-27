extends SceneTree

const Station := preload("res://Station.tscn")
const Road := preload("res://side/stage.gd")
const Gait := preload("res://side/gait.gd")
var road: Road
var failures := 0
var checks := 0

func _initialize() -> void:
	run.call_deferred()

func verify(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(description)

func step(count: int, axis := 0) -> void:
	for i in count:
		road.tick(1.0/60.0,axis)

func check_sprint() -> void:
	var hero := road.hero
	for axis in [-1,1]:
		road.reset()
		road.using_mouse=true
		road.cursor=Vector2(358,138)
		hero.position.x=180
		# Keep the measured stretch of road free. Body collisions have their own test.
		road.foes[0].position.x=510
		road.sprint=true
		step(1,axis)
		verify(absf(road.speed)>40 and absf(road.speed)<92,"ramp into sprint")
		step(14,axis)
		var start := hero.position.x
		var grip_min := INF
		var grip_max := -INF
		var shoulders := 0.0
		var gap := 0.0
		var flight := false
		var longest_shin := 0.0
		var slip := 0.0
		var last_foot := -INF
		for i in 60:
			step(1,axis)
			var pose := hero.pose
			var dx := pose.lead_hand.x-pose.chest.x
			grip_min=minf(grip_min,dx)
			grip_max=maxf(grip_max,dx)
			shoulders=maxf(shoulders,absf(pose.arms[1][0].x-pose.chest.x))
			gap=maxf(gap,pose.arms[0][2].distance_to(pose.arms[1][2]))
			flight = flight or (pose.legs[0][2].y>2.75 and pose.legs[1][2].y>2.75)
			for leg in pose.legs:
				longest_shin=maxf(longest_shin,leg[1].distance_to(leg[2]))
			var foot := hero.point(pose.legs[1][2])
			if foot.y>=road.FLOOR_Y-2.26:
				if is_finite(last_foot):
					slip=maxf(slip,absf(foot.x-last_foot))
				last_foot=foot.x
			else:
				last_foot=-INF
		var distance := hero.position.x-start
		if axis==1:
			verify(absf(distance-110)<0.01,"forward sprint speed")
			verify(flight,"aerial phase in forward stride")
			verify(longest_shin<11.5,"forward push-off keeps the anatomical length of the shin")
			verify(grip_max-grip_min>1.5 and shoulders>1.5,"grip travel and shoulder swing")
		else:
			verify(absf(distance+92)<0.01 and grip_max-grip_min<0.01,"unchanged backwards sprint")
		verify(gap<2 and slip<0.05,"connected hands and planted stance foot")
		road.sprint=false
		step(12,axis)
		verify(absf(road.speed)==40 and hero.run==0,"release sprint into ordinary stride")

func check_roll_clearance() -> void:
	var h := road.hero
	# Start upright against the shutter, land under it, then reverse from a squat.
	road.reset(true)
	h.position.x=327
	step(48,1)
	verify(h.position.x==332 and not road.hall.raised,"standing body blocked")
	road.dodge(1)
	var top := 0.0
	for i in 39:
		step(1)
		if road.hall.under_shutter(h.position.x):
			top=maxf(top,h.pose.head.y+5.0)
	verify(absf(h.position.x-387)<0.01 and h.low==1 and road.roll_time<0,"roll in and land low")
	verify(top<=road.FLOOR_Y-road.Hall.LOW_EDGE,"head below shutter throughout roll")
	step(21)
	verify(h.low==1 and h.pose.head.y<32,"stay down without holding crouch")
	road.dodge(-1)
	verify(road.roll_time==0,"roll while under metal")
	top=0
	for i in 39:
		step(1,1)
		if road.hall.under_shutter(h.position.x):
			top=maxf(top,h.pose.head.y+5.0)
	verify(top<=road.FLOOR_Y-road.Hall.LOW_EDGE and absf(h.position.x-332)<0.01,"low reversal with fixed direction")
	step(22,-1)
	verify(h.low==0 and not road.hall.raised,"recover on entry side")
	# Keep the original slow passage possible, and roll out while Ctrl is held.
	road.reset(true)
	h.position.x=327
	road.crouch=true
	step(61,1)
	verify(h.position.x>340 and road.hall.under_shutter(h.position.x),"low passage")
	road.crouch=false
	step(21,1)
	verify(h.low==1 and road.roll_time<0,"automatic head protection")
	road.dodge(1)
	step(20)
	road.crouch=true
	step(19)
	verify(road.hall.raised and h.low==1 and h.pose.head.y<32,"hold crouch on roll exit")
	road.crouch=false
	road.sprint=true
	step(14,1)
	verify(h.low==0 and h.run==1 and road.speed==110,"sprint on exit")
	step(42)
	verify(road.hall.opening==1,"shutter opens after rolling out")
	verify(not road.hall.blocks(Vector2(330,90),Vector2(390,90)),"open shutter clears line of fire")
	# One continuous input: keep Shift+D held through takeoff and landing.
	road.reset(true)
	road.foes[0].hp=0
	h.position.x=278
	road.sprint=true
	step(25,1)
	var takeoff := h.position.x
	verify(h.run==1 and road.speed==110,"approach shutter sprinting")
	road.dodge(1)
	step(39,1)
	verify(absf(h.position.x-takeoff-55)<0.01 and h.low==1 and h.run==0,"sprint into roll into squat")
	step(98,1)
	verify(h.low==0 and h.run==1 and road.hall.raised,"auto resume sprint after clearing shutter")
	# A zombie prevents reaching the expected landing point beyond the gate.
	road.reset(true)
	h.position.x=359
	road.foes[1].position.x=402
	step(1)
	road.dodge(1)
	step(39)
	verify(h.position.x==402-road.CONTACT and h.low==1 and not road.hall.raised,"blocked roll lands crouched at actual position")
	road.dodge(-1)
	verify(road.roll_time<0,"roll cooldown still applies in a low passage")
	# Reach the passage on the very last pixel. Never start standing up
	# only to snap down again when the root finally crosses the threshold.
	road.reset(true)
	road.foes[0].hp=0
	h.position.x=278
	road.dodge(1)
	step(27)
	top=0
	for i in 12:
		step(1)
		top=maxf(top,h.pose.head.y+5)
	verify(h.position.x==333 and h.low==1 and top<=38,"low landing x=%f low=%f height=%f"%[h.position.x,h.low,top])

func check_appearance(hud: Node) -> void:
	road.reset()
	var h := road.hero
	var base := h.skin
	var key := InputEventKey.new()
	key.physical_keycode = KEY_F3
	key.pressed = true
	road.slash(h.position+Vector2(90,-30))
	step(8)
	var tip := h.blade_tip()
	var time := road.cut_time
	hud._input(key)
	verify(h.skin==Road.SURVIVOR and h.skin.get_size()==base.get_size(),"alternate atlas uses the same rig")
	verify(road.foes[0].skin==base and road.foes[1].skin==base and road.runner.skin==base,"only the hero changes")
	verify(h.pose.blade and road.cut_time==time and h.blade_tip()==tip,"switch during cut preserves grip, tip and clock")
	step(20)
	verify(h.pose.gun and road.cut_time<0,"pistol returns in survivor outfit")
	road.reset(true)
	verify(h.skin==Road.SURVIVOR,"room reset keeps selected outfit")
	hud._input(key)
	verify(h.skin==base,"switch back to starting texture")

func check_uppercut() -> void:
	var h := road.hero
	var guard := road.foes[0]
	for direction in [1,-1]:
		road.reset()
		road.using_mouse=true
		road.cursor=h.position+Vector2(direction*120,-35)
		guard.position.x=h.position.x+direction*30
		guard.face=-direction
		var rounds := road.ammo
		road.slash(road.target())
		step(4)
		verify(not h.pose.gun and h.pose.blade and h.pose.lead_hand.distance_to(Road.Knife.belt(h.pose))<0.5,"grasp hilt before draw")
		step(3)
		var low_tip := h.blade_tip()
		verify(h.face==direction and h.unsheathed==1 and low_tip.y>h.point(h.pose.hip).y,"start below belt in selected direction")
		road.fire(road.target())
		road.load_clip()
		road.dodge(-direction)
		road.slash(h.position-Vector2(120*direction,0))
		step(2)
		verify(guard.hp==100 and road.roll_time<0 and road.reload_time==0 and road.ammo==rounds,"windup, no early hit or action overlap")
		step(1)
		var contact := h.blade_tip()
		verify(guard.hp==70 and road.blade_contact and (contact.x-h.position.x)*direction>33,"one hit at forward reach")
		verify(not road.cut_path.is_empty() and road.cut_path[-1].distance_to(contact)<0.6,"trail attached to real tip")
		step(1)
		verify(h.blade_tip().distance_to(contact)<0.6,"short hold on impact")
		step(3)
		verify(h.blade_tip().y<contact.y-18 and h.blade_tip().y<h.point(h.pose.head).y,"upward follow-through")
		step(8)
		verify(guard.hp==70 and h.pose.blade and h.unsheathed<0.5 and not h.pose.gun,"sheathe without a second hit")
		step(5)
		verify(road.cut_time<0 and h.pose.gun and not h.pose.blade and h.pose.arms[0][2].distance_to(h.pose.arms[1][2])<2,"return to two-handed aim")
		verify(road.cut_path.is_empty() and road.ammo==rounds,"no residual trail or ammo loss")
	road.reset(true)
	h.position.x=360
	road.cursor=Vector2(380,136)
	step(15)
	road.slash(road.target())
	var highest := INF
	var lowest := -INF
	for frame in 27:
		step(1)
		if h.pose.blade:
			highest=minf(highest,h.blade_tip().y)
			lowest=maxf(lowest,h.blade_tip().y)
	verify(highest>road.hall.shutter_bottom() and lowest<road.FLOOR_Y and lowest-highest>15,"shorter rising arc under shutter")
	verify(h.low==1 and not road.blade_contact and h.pose.gun,"miss stays crouched without contact pause")
	road.reset()
	road.using_mouse=false

func run() -> void:
	var scene := Station.instantiate()
	root.add_child(scene)
	road = scene.get_node("Frame/Pixels/Road")
	road.set_physics_process(false)
	var hero := road.hero
	var guard := road.foes[0]
	var operator := road.foes[1]
	step(240)
	verify(guard.position.x==311 and not guard.awake and not operator.awake,"safe spawn")
	verify(hero.skin==guard.skin and guard.skin==operator.skin,"shared base texture")
	verify(hero.pose.arms[0][2].distance_to(hero.pose.arms[1][2])<2.5,"two hand grip")
	verify(guard.pose.arms[0][2].y-guard.pose.chest.y > -9 and operator.pose.arms[0][2].y-operator.pose.chest.y < -11,"two distinct zombie silhouettes")
	var start := hero.position.x
	step(72,1)
	verify(absf(hero.position.x-start-Gait.STRIDE)<0.01,"two steps in 1.20 s")
	verify(guard.awake and not operator.awake,"first encounter")
	road.reset()
	road.fire(guard.position+Vector2(0,-30))
	road.load_clip()
	road.dodge(1)
	step(10,-1)
	road.fire(guard.position)
	road.slash(guard.position)
	verify(road.ammo==5 and road.cut_time<0 and hero.face==1,"fixed roll and action lock")
	step(28,-1)
	verify(road.roll_time>0,"roll is still active at frame 38")
	step(1,-1)
	verify(road.roll_time<0 and absf(hero.position.x-start-55)<0.01,"roll duration and displacement")
	verify(road.ammo==6 and road.combat.reserve==23,"reload during roll")
	verify(guard.hp==60,"moving target hit")
	road.reset()
	guard.position.x = start+34
	road.dodge(1)
	step(39)
	verify(guard.position.x-hero.position.x>=Road.CONTACT-0.01,"roll blocked by enemy")
	road.reset()
	guard.position.x = start+20
	road.fire(guard.position+Vector2(0,-30))
	step(1)
	verify(guard.hp==60,"hit inside barrel length")
	road.reset()
	guard.position.x = start+26
	road.slash(guard.position)
	step(10)
	verify(guard.hp==70,"first cut")
	step(20)
	verify(guard.position.x>start+30,"blade knockback")
	guard.position.x = start+26
	guard.hp = 25
	road.slash(guard.position)
	step(65)
	verify(guard.hp==0 and road.combat.reserve==26,"knife kill drops two rounds")
	road.reset()
	road.using_mouse = true
	road.cursor=hero.position+Vector2(-60,-30)
	for i in 6:
		road.fire(road.cursor)
		step(18)
	step(55)
	verify(road.ammo==6 and road.combat.reserve==18 and guard.hp==100,"empty clip refills")
	road.reset()
	guard.position.x=start+26
	step(26)
	verify(hero.hp==75,"headbutt")
	step(180)
	verify(hero.hp==0 and hero.death>0,"player death")
	road.reset()
	guard.position.x=start+26
	step(7)
	road.dodge(-1)
	step(36)
	verify(hero.hp==100,"moving out of reach")
	road.reset()
	road.cursor=Vector2(335,139)
	step(42,-1)
	verify(hero.face==1 and hero.position.x<start,"walk back while aiming")
	road.pause=true
	var freeze := hero.position.x
	step(30,1)
	verify(hero.position.x==freeze,"pause")
	road.reset()
	var flips := 0
	var peak := 0.0
	for i in 90:
		var previous := hero.pitch
		road.cursor=hero.position+Vector2(75 if i%2 else -75, -150 if i%2 else 23)
		step(1)
		if hero.face<0: flips+=1
		peak=maxf(peak,absf(hero.pitch-previous))
	verify(flips==0,"ignore one-frame reversals")
	verify(peak<0.255,"bounded vertical aim")
	road.cursor = hero.position+Vector2(-4,-120)
	step(15)
	verify(hero.face==1,"vertical dead band")
	road.cursor = hero.position+Vector2(-72,-31)
	road.fire(road.cursor)
	step(1)
	verify(road.look.waiting and road.ammo==6 and hero.face==1,"opposite click is held during pivot")
	step(12)
	verify(hero.face==-1 and road.ammo==5 and not road.look.waiting,"one buffered click, one shot")
	verify(road.muzzle_dir.x<0,"correct discharge side")
	road.reset()
	road.crouch=true
	road.cursor=hero.position+Vector2(0,-120)
	step(24)
	road.cursor=hero.position+Vector2(-2,-120)
	step(50)
	verify(hero.face==1 and hero.pitch>1,"low stance aiming vertically stays on the same side")
	var hand_delta := 0.0
	var heel_delta := 0.0
	road.cursor=hero.position+Vector2(-110,-25)
	for i in 18:
		var prev_grip := hero.point(hero.pose.lead_hand)
		var prev_heel := hero.point(hero.pose.legs[1][2])
		step(1)
		hand_delta=maxf(hand_delta,prev_grip.distance_to(hero.point(hero.pose.lead_hand)))
		heel_delta=maxf(heel_delta,prev_heel.distance_to(hero.point(hero.pose.legs[1][2])))
	verify(hero.face==-1 and hand_delta<8.0 and heel_delta<1.0,"stationary turn, continuous hands and planted feet")
	road.reset()
	road.sprint=true
	road.cursor=Vector2(300,137)
	step(28,1)
	road.fire(road.target())
	step(12,1)
	verify(road.ammo==5 and hero.run>0.99 and road.muzzle_dir.x>0,"draw during sprint, one round")
	road.reset(true)
	road.using_mouse=false
	verify(road.foes.size()==3 and road.foes[0].sleeping and road.foes[2].kind==2,"hall population")
	road.sprint=true
	step(60,1)
	verify(hero.position.x>146 and hero.run>0.99,"sprint")
	verify(road.foes[0].rising>0,"alert to rise")
	road.reset(true)
	road.sprint=true
	road.crouch=true
	step(60,1)
	verify(absf(hero.position.x-83)<0.01 and hero.low>0.99 and hero.run==0,"low profile wins over sprint")
	verify(hero.pose.head.y<32 and hero.pose.hip.y<16,"crouch changes real joints")
	check_sprint()
	check_roll_clearance()
	check_appearance(scene.get_node("HUD"))
	check_uppercut()
	road.reset(true)
	verify(road.hall.blocks(Vector2(330,90),Vector2(390,90)) and not road.hall.blocks(Vector2(330,145),Vector2(390,145)),"closed shutter masks only high shots")
	verify(road.hall.blocks(Vector2(363,145),Vector2(363,85)),"upward shots meet underside of shutter")
	verify(not road.hall.blocks(Vector2(325,150),Vector2(325,86)),"clear shot beside shutter")
	road.interact()
	verify(not road.hall.powered,"panel inaccessible from spawn")
	# Exercise the whole route with actual movement, ammo, gate and collisions.
	road.reset()
	road.using_mouse=true
	var arrival := false
	for i in 2800:
		road.crouch = road.inside and hero.position.x>318 and hero.position.x<395
		road.sprint = true
		var axis := 1
		for e in road.foes:
			if e.hp and e.position.x-hero.position.x<110 and road.same_section(e):
				axis = 0
				road.cursor=e.point(e.pose.chest)-Vector2(roundf(road.camera),0)
				if i%16==0:
					road.fire(road.target())
				break
		if road.at_panel():
			road.interact()
		step(1,axis)
		if road.inside and not arrival:
			arrival = true
			verify(road.ammo+road.combat.reserve<=24,"preserve spent rounds")
		if road.finished or hero.hp<=0:
			break
	print("Final position ",hero.position," health ",hero.hp," ammo ",road.ammo,"/",road.combat.reserve)
	verify(arrival and road.inside,"road to interior")
	verify(road.finished and road.cleared() and road.hall.powered,"both rooms and exit")
	verify(road.door==1 and road.camera>735 and road.camera<=736,"opening and camera limits")
	road.reset()
	verify(road.hero.hp==100 and road.ammo==6 and road.combat.reserve==24 and not road.finished and road.camera==0 and not road.inside,"retry")
	print("Station: ",checks," checks, ",failures," failures")
	scene.queue_free()
	await process_frame
	quit(1 if failures else 0)
