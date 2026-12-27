extends Node2D

const Enemies := preload("res://side/actors/enemies.gd")
const EnemyType := preload("res://side/actors/enemy_type.gd")
const Pose := preload("res://side/locomotion.gd")
const Gait := preload("res://side/gait.gd")
const Combat := preload("res://combat.gd")
const Knife := preload("res://side/knife.gd")
const LadderPose := preload("res://side/ladder_pose.gd")
const Impact := preload("res://side/impact.gd")
const Collapse := preload("res://side/collapse.gd")
const GRAB_TIME := 0.36
enum Tile { HEAD, CHEST, THIGH, SHIN, FOOT, UPPER, LOWER, FIST, OPEN, NECK, PISTOL, KNIFE, PACK, BLINK, TIE, SHEATH, TURN, EMPTY }
const Sheet := preload("res://side/actors/actor_sheet.gd")
const TEST_SKIN := preload("res://side/mannequin.png")

const Flipbook := preload("res://side/actors/flipbook.gd")
var book := Flipbook.new()

@export var skin: Texture2D = TEST_SKIN:
	set(value):
		skin = value
		book.outfit(value)
		material = null if value==TEST_SKIN or not book.clips.is_empty() else Sheet.FLAT
		queue_redraw()
@export var infected := false
@export var low_arm := false
@export var slow_stride := 1.0
var pose := Pose.new()
var roll_edge: Pose
var face := 1
var hp := Combat.HP
var clock := 0.0
var phase := 0.0
var weight := 0.0
var hurt := 0.0
var push := 0.0
var push_dir := 0.0
var travel := 0.0
var impact: Impact
var collapse: Collapse
var death := 0.0
var windup := -1.0
var awake := false
var kick := 0.0
var ink := Color("#151f23")
var enemy: EnemyType = Enemies.WALKER
var spawn_type: EnemyType
var outfit_override: Texture2D
var kind: int:
	get: return enemy.id
	set(value):
		enemy = Enemies.by_id(value)
		if spawn_type:
			skin = outfit_override if outfit_override else enemy.texture
var run := 0.0
var low := 0.0
var yaw := 1.0
var pitch := 0.0
var forward := 0.0
var ready_weight := 1.0
var unsheathed := 0.0
var alert := 0.0
var sleeping := false
var rising := 0.0
var armed := true
var has_knife := true
var backpack := false
var feeding := false
var prone := false
var reaching := 0.0
var handle := Vector2.ZERO
var ladder_rise := -1.0
var ladder_height := LadderPose.TOP

var ladder_turn := 0.0
var ground_shadow := true
var contact_draw := Callable()
var pickup_time := -1.0
var pickup_target := Vector2.ZERO
var pickup_armed := false
var picking_knife := false

# The sheet includes one mount and dismount. On taller ladders repeat
# only complete left/right cycles, preserving the world position of each grip.
func climb_frame() -> float:
	var extra := ladder_height-LadderPose.TOP
	if extra<=0 or ladder_rise<30:
		return ladder_rise
	if ladder_rise>=30+extra:
		return ladder_rise-extra
	return 18.0+fposmod(ladder_rise-30,2*LadderPose.RUNG)

func configure_enemy(profile: EnemyType, outfit: Texture2D = null) -> void:
	infected = true
	spawn_type = profile
	outfit_override = outfit
	enemy = profile
	skin = outfit if outfit else profile.texture

func place(at: float, floor_y: float) -> void:
	position = Vector2(at, floor_y)
	book.tick(-1,-1,-1)
	clock = at * 0.05
	face = -1 if infected else 1
	hp = Combat.HP
	phase = 0.0
	weight = 0.0
	hurt = 0.0
	push = 0.0
	push_dir = 0
	travel = 0
	impact = null
	collapse = null
	death = 0.0
	windup = -1.0
	awake = false
	kick = 0.0
	z_index = 0
	if spawn_type:
		enemy = spawn_type
		skin = outfit_override if outfit_override else enemy.texture
	else:
		enemy = Enemies.LIMPING if low_arm else Enemies.WALKER
	run = 0
	low = 0
	yaw = 1
	pitch = 0
	forward = 0
	roll_edge = null
	ready_weight = 1.0
	alert = 0
	sleeping = false
	rising = 0
	feeding = false
	prone = false
	reaching = 0.0
	handle = Vector2.ZERO
	ladder_rise = -1
	ladder_height = LadderPose.TOP
	ladder_turn = 0
	pickup_time = -1

func local_point(p: Vector2) -> Vector2:
	return Vector2(p.x*face,-p.y)

func point(p: Vector2) -> Vector2:
	return position + local_point(p)

func muzzle() -> Vector2:
	return point(pose.lead_hand + Vector2(8.5,2.75).rotated(pose.weapon_angle))

func stride(moved: float, dt: float) -> bool:
	if infected and dt>0:
		travel = moved/dt
	var before := floori(phase * 2)
	if not infected and moved!=0:
		forward = move_toward(forward,1.0 if moved*face>0 else 0.0,dt*9.0)
	var length := Gait.STRIDE * 0.80 if infected else pose.stride_length(run,low,forward)
	phase = fposmod(phase + moved*face/length, 1.0)
	weight = move_toward(weight,1.0 if absf(moved)>0.001 else 0.0,dt*8.0)
	return before != floori(phase*2)

func animate_roll(time: float, target: Vector2, breath: float) -> void:
	# Keep the last displayed pose while folding into the first compact key.
	# On recovery use the current crouch input and available headroom.
	if roll_edge == null:
		roll_edge = pose
		pose = Pose.new()
	pose.tumble(maxf(time,0.08),local_point(target-position))
	# At 40 ms the root starts moving. By then most of the tuck must
	# already be complete, including when one tick spans that boundary.
	var blend := pow(1.0-smoothstep(0.0,0.08,time),2.0)
	if time>0.46:
		roll_edge.stand(0.75,0,breath,false,0)
		roll_edge.locomote(0.75,0,0,low,forward,yaw)
		if armed:
			roll_edge.weapon(pitch,yaw,1,0,-1)
		else:
			roll_edge.free_hands(phase,0,0,low)
		blend = smoothstep(0.46,Gait.ROLL_TIME-0.04*low,time)
	if blend<=0:
		return
	pose.hip = pose.hip.lerp(roll_edge.hip,blend)
	pose.chest = pose.chest.lerp(roll_edge.chest,blend)
	pose.head = pose.head.lerp(roll_edge.head,blend)
	pose.tilt = lerp_angle(pose.tilt,roll_edge.tilt,blend)
	for i in 2:
		for j in 3:
			pose.legs[i][j] = pose.legs[i][j].lerp(roll_edge.legs[i][j],blend)
			pose.arms[i][j] = pose.arms[i][j].lerp(roll_edge.arms[i][j],blend)
		pose.legs[i][3] = lerp_angle(pose.legs[i][3],roll_edge.legs[i][3],blend)
	pose.weapon_angle = lerp_angle(pose.weapon_angle,roll_edge.weapon_angle,blend)
	pose.lead_hand = pose.arms[1][2]

func receive_impact(contact: Impact, limits: Vector2) -> void:
	if hp==0:
		impact = null
		collapse = Collapse.new(self,contact,limits)
		z_index = -1
		push = 0
	else:
		impact = contact
		impact.capture(pose,face)

func animate(dt: float, target := Vector2.ZERO, tumble := -1.0, loading := -1.0, cut := -1.0) -> void:
	book.tick(tumble,loading,cut)
	if collapse:
		hurt = maxf(0,hurt-dt)
		death += dt
		var repaint := not collapse.settled or death<1.2+dt
		collapse.advance(pose,dt)
		if repaint:
			queue_redraw()
		return
	clock += dt
	if pickup_time>=0:
		pickup_time += dt
		if pickup_time>=GRAB_TIME or tumble>=0 or cut>=0 or kick>0 or reaching>0 or loading>=0:
			pickup_time = -1
	hurt = maxf(0, hurt-dt)
	kick = maxf(0, kick-dt)
	alert = maxf(0,alert-dt)
	var breath := sin(clock * (2.68 if infected else 2.22))
	if tumble >= 0 and hp > 0:
		animate_roll(tumble,target,breath)
	else:
		roll_edge = null
		pose.stand(phase,weight,breath,infected,0.0 if impact else sin(PI * hurt/0.21))
		if hp <= 0:
			death += dt
			pose.fall(minf(1.0,death / 0.60))
			z_index = -1
		elif infected:
			var swing := phase*TAU + 0.30*breath
			pose.variant(enemy.pose,swing,breath,windup,weight)
			if sleeping or rising>0.0:
				pose.kneel(1.0 if sleeping else smoothstep(0,0.56,rising),breath)
			if feeding:
				pose.feed(clock)
			elif prone:
				pose.fall(1.0 if sleeping else smoothstep(0.34,0.93,rising))
			if impact and not impact.recoil(pose,face,dt):
				impact = null
		else:
			pose.locomote(phase,weight,run,low,forward,yaw)
			if armed and (pickup_time<0 or pickup_armed or pickup_time>=0.18):
				var recoil := pow(kick/0.16,2.0)*(1.48 if backpack else 1.0)
				pose.weapon(pitch,yaw,ready_weight,recoil,loading)
			else:
				pose.free_hands(phase,weight,run,low)
			if cut>=0:
				Knife.animate(pose,cut,low)
				unsheathed = Knife.exposed(cut)
			elif reaching>0:
				pose.reach_for_handle(reaching,local_point(handle-position) if handle!=Vector2.ZERO else Vector2.ZERO)
			elif pickup_time>=0:
				var weight_now := smoothstep(0,0.15,pickup_time)*(1-smoothstep(0.18,GRAB_TIME,pickup_time))
				pose.collect(local_point(pickup_target-position),weight_now,pickup_armed or (armed and pickup_time>=0.18))
			elif ladder_turn>0 and armed:
				pose.holster(smoothstep(0,LadderPose.TURN_AT,ladder_turn))
	if not armed:
		pose.gun = false
	queue_redraw()

func blade_tip() -> Vector2:
	return point(pose.lead_hand+Vector2.RIGHT.rotated(pose.weapon_angle)*Knife.TIP)

func knife_part(anchor: Vector2, angle: float, row: int, width := 40.0) -> void:
	draw_set_transform(local_point(anchor),-angle*face,Vector2(0.5*face,0.5))
	draw_texture_rect_region(Knife.ART,Rect2(-Knife.GRIP.x,-Knife.GRIP.y,width,16),Rect2(0,row*16,width,16))
	draw_set_transform(Vector2.ZERO)

func part(tile: int, anchor: Vector2, rot: float, tint: Color, pivot := Vector2(20,20), stretch := 1.0, width := 1.0) -> void:
	Sheet.paint(self,skin,tile,local_point(anchor),rot*face,Vector2(0.5*face*width,0.5*stretch),pivot,tint)

func bone(tile: int, a: Vector2, b: Vector2, nominal: float, tint: Color) -> void:
	var v := b-a
	part(tile,a,atan2(-v.x,-v.y),tint,Vector2(20,6),v.length()/nominal)

func leg(i: int, tint: Color) -> void:
	var pts: Array = pose.legs[i]
	bone(Tile.THIGH,pts[0],pts[1],11.45,tint)
	bone(Tile.SHIN,pts[1],pts[2],11.45,tint)
	part(Tile.FOOT,pts[2],-pts[3],tint,Vector2(20,20),1,0.66+0.34*absf(yaw))

func arm(i: int, tint: Color) -> void:
	var pts: Array = pose.arms[i]
	bone(Tile.UPPER,pts[0],pts[1],8.45,tint)
	bone(Tile.LOWER,pts[1],pts[2],8.1,tint)
	if i and pose.gun:
		part(Tile.PISTOL,pts[2],-pose.weapon_angle,Color.WHITE)
	elif i and pose.blade:
		knife_part(pts[2],pose.weapon_angle,0,lerpf(Knife.GUARD_END,Knife.EDGE_END,unsheathed))
	if infected:
		var drop: Vector2 = pts[2]-pts[1]
		var hand_angle := clampf(-drop.angle()+0.22,0.05,1.75)
		if collapse:
			hand_angle = lerp_angle(hand_angle,-drop.angle(),smoothstep(0,0.14,death))
		part(Tile.OPEN,pts[2],hand_angle,tint)
	else:
		part(Tile.FIST,pts[2],-pose.weapon_angle if pose.gun else 0.0,tint)

func underlay() -> void:
	draw_line(local_point(pose.hip),local_point(pose.chest),ink,9)
	draw_circle(local_point(pose.head),4.7,ink)
	for i in 2:
		var l: Array = pose.legs[i]
		var a: Array = pose.arms[i]
		draw_line(local_point(l[0]),local_point(l[1]),ink,6)
		draw_line(local_point(l[1]),local_point(l[2]),ink,4)
		draw_line(local_point(a[0]),local_point(a[1]),ink,5)
		draw_line(local_point(a[1]),local_point(a[2]),ink,4)
		draw_circle(local_point(a[2]),2.4,ink)

func _draw() -> void:
	if pose.legs[0].is_empty():
		return
	var flat := skin!=TEST_SKIN
	if book.clips.is_empty() and ladder_rise>=0 and ladder_turn>=LadderPose.TURN_AT and hp>0:
		LadderPose.paint(self,climb_frame(),not flat,ladder_turn)
		return
	var tint := Color.WHITE
	if hp <= 0:
		tint = tint.lerp(Color("#80878a"),smoothstep(0.4,1.2,death))
	if hurt > 0.15:
		tint = Color(1.55,1.30,1.22)
	if ground_shadow:
		var footprint := collapse.shadow if collapse else Vector2(-17,17)
		var center := (footprint.x+footprint.y)*0.5*face
		var half := maxf(8,(footprint.y-footprint.x)*0.5)
		if contact_draw.is_valid():
			contact_draw.call(self,Vector2(center,0),position.x+center,Vector2(half,2.7),Color("#07101888"))
		else:
			draw_set_transform(Vector2(center,0),0,Vector2(1.0,2.7/half))
			draw_circle(Vector2.ZERO,half,Color("#07101888"))
			draw_set_transform(Vector2.ZERO)
	if not book.clips.is_empty():
		book.paint(self,tint)
	else:
		draw_study(flat,tint)
	if infected and hp>0:
		draw_marker()

# The original Station test scene still supports the F3 joint mannequin.
func draw_study(flat: bool,tint: Color) -> void:
	if not flat:
		underlay()
	leg(0,tint*Color("#a0a6b6"))
	arm(0,tint*Color("#a29da2"))
	bone(Tile.NECK,pose.chest,pose.head,7.0,tint)
	if backpack and skin==Sheet.TRAVELER:
		var back := pose.hip-pose.chest
		part(Tile.PACK,pose.chest,atan2(-back.x,-back.y),tint,Vector2(21,4))
	bone(Tile.CHEST,pose.chest,pose.hip,14.0,tint)
	leg(1,tint)
	if infected and enemy.pose==1 and flat:
		var neck := pose.chest+Vector2(3.3,-0.55)
		var sway := 0.1+sin(TAU*phase)*0.19*weight
		var rest := (pose.hip-pose.chest).normalized()
		# Pose space is Y-up. Keep the tie hanging down until the torso lies flat.
		var hanging := Vector2(0,-1).rotated(sway)
		if sleeping or rising>0 or collapse or prone or feeding:
			hanging = rest
		part(Tile.TIE,neck,atan2(-hanging.x,-hanging.y),tint,Vector2(20,6))
	if not infected and has_knife and not (picking_knife and pickup_time>=0 and pickup_time<0.18):
		var grip := Knife.belt(pose)
		var rest := Knife.sheath_angle(pose)
		if flat:
			part(Tile.EMPTY if pose.blade else Tile.SHEATH,grip,-rest-PI*0.5,tint)
		else:
			if not pose.blade:
				knife_part(grip,rest,0,Knife.GUARD_END)
			knife_part(grip,rest,1)
	var tilt := pose.tilt
	var head := Tile.HEAD
	if flat:
		tilt = Sheet.profile_angle(tilt,0.55+0.10*enemy.pose if infected else 0.15)
		if not infected and hp>0:
			if absf(yaw)<0.32 and not pose.blade:
				head = Tile.TURN
			elif fposmod(clock,4.7)<0.10 or kick>0.11:
				head = Tile.BLINK
	part(head,pose.head.round() if flat else pose.head,tilt,tint)
	arm(1,tint)
	draw_set_transform(Vector2.ZERO)

func draw_marker() -> void:
	var p := local_point(pose.head).round()
	if hp < Combat.HP:
		var bar := p-Vector2(9,11)
		draw_rect(Rect2(bar-Vector2.ONE,Vector2(20,4)),Color("#192222"))
		draw_rect(Rect2(bar,Vector2(ceilf(18*hp/100.0),2)),Color("#ef8855"))
	elif alert>0:
		var top := p - Vector2(1,15+roundi(2*alert))
		draw_rect(Rect2(top,Vector2(2,5)),Color("#ffca71"))
		draw_rect(Rect2(top+Vector2(0,6),Vector2(2,2)),Color("#ffca71"))
