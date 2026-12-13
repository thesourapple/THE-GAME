extends RefCounted

signal cue(key: String)
signal struck(direction: Vector2)
const Zombie := preload("res://zombie.gd")
const Slash := preload("res://slash.gd")
const ATTACK_DISTANCE := 28.0
const HEAD_CONTACT := 21.0
const SPACING := 27.0
const MIN_SPEED := 135.0
const MAX_SPEED := 145.0
const Terrain := preload("res://rooms/terrain.gd")
var terrain: Terrain
var speed := randf_range(MIN_SPEED,MAX_SPEED)
var step := 0.0
var detour := 0.0
var flank_hold := 0.0
var flank := 1.0
var push_from := Vector2.ZERO
var push_to := Vector2.ZERO
var pos: Vector2
var health := preload("res://combat.gd").HP
var phase := "approach"
var timer := 0.0
var target_dir := Vector2.LEFT
var flash := 0.0
var impact_dir := Vector2.ZERO

func _init(start: Vector2, side: float) -> void:
	pos=start
	flank=side

# Look ahead before contact. A clear line to the attack ring always wins.
const LOOK_AHEAD := 12.0
const RUN_FPS := 15.0
const RUN_FRAMES := 6
const FIELD_MIN := Vector2(22,52)
const FIELD_MAX := Vector2(618,301)

func can_pass(candidate: Vector2, crowd: Array) -> bool:
	if terrain and not terrain.clear(pos,candidate,Terrain.BODY):return false
	if not (terrain.inside(candidate) if terrain else candidate==candidate.clamp(FIELD_MIN,FIELD_MAX)):
		return false
	for other in crowd:
		if other==self or other.phase=="dead":
			continue
		var gap := candidate.distance_squared_to(other.pos)
		if gap<SPACING*SPACING-0.01 and gap<pos.distance_squared_to(other.pos):
			return false
	return true

# If the inner ring is occupied, circle it toward a free attack position.
func flank_target(hero: Vector2, crowd: Array, distance: float) -> Vector2:
	var radial := hero.direction_to(pos)
	var front := hero+radial*ATTACK_DISTANCE
	if can_pass(front,crowd):return hero
	for i in range(1,13):
		for side in [flank,-flank]:
			var angle: float=side*i*TAU/24.0
			var slot := hero+radial.rotated(angle)*ATTACK_DISTANCE
			if not can_pass(slot,crowd):continue
			var arc := hero+radial.rotated(clampf(angle,-0.55,0.55))*minf(56,distance+12)
			if terrain and terrain.inside(arc) and terrain.clear(pos,arc,Terrain.BODY):
				flank=side
				return arc
	return hero

func pursue(dt: float, hero: Vector2, crowd: Array, distance: float) -> void:
	var target := terrain.waypoint(pos,hero) if terrain else hero
	detour=maxf(0,detour-dt)
	if target==hero and distance<55 and crowd.size()>=3:
		var blockers := 0
		for other in crowd:
			if other!=self and other.phase!="dead" and other.pos.distance_to(hero)<29 and other.pos.distance_to(pos)<31:
				blockers+=1
		if blockers>=2:detour=0.45
	if target==hero and detour>0:
		target=flank_target(hero,crowd,distance)
	var direct := pos.direction_to(target)
	var stride := minf(speed*dt,pos.distance_to(target))
	var remaining := distance-ATTACK_DISTANCE
	var forward := pos+direct*minf(stride,remaining)
	var probe := minf(LOOK_AHEAD,remaining)
	if can_pass(pos+direct*probe,crowd) and can_pass(forward,crowd):
		pos=forward
		flank_hold=maxf(0,flank_hold-dt)
		return

	# Prefer the open side and keep it while passing a line of attackers.
	var best := -INF
	var choice := pos
	var sign_choice := flank
	for side in [flank,-flank]:
		for angle in [0.32,0.62,0.90,1.15,1.38,1.58,1.79,2.05,2.32,2.60]:
			var ray := direct.rotated(angle*side)
			var candidate := pos+ray*stride
			if candidate.distance_squared_to(hero)<ATTACK_DISTANCE*ATTACK_DISTANCE:
				candidate=hero+hero.direction_to(candidate)*ATTACK_DISTANCE
			if not can_pass(candidate,crowd):
				continue
			var score: float = direct.dot(ray)
			if can_pass(pos+ray*LOOK_AHEAD,crowd):
				score+=1.1
			if flank_hold>0 and side==flank:
				score+=0.7
			if score>best:
				best=score
				choice=candidate
				sign_choice=side
	if best>-INF:
		flank=sign_choice
		flank_hold=0.22
		pos=choice
	elif can_pass(forward,crowd):
		pos=forward

func advance(dt: float, hero: Vector2, crowd: Array) -> void:
	timer -= dt
	match phase:
		"pushed":
			var remaining := clampf(timer/Slash.PUSH_TIME,0,1)
			pos=push_from.lerp(push_to,1.0-remaining*remaining*remaining)
			if timer<=0:
				phase="approach"
		"approach":
			var distance := pos.distance_to(hero)
			# A diagonal step can stop a fraction of a pixel short in float32.
			if distance > ATTACK_DISTANCE+0.01:
				var previous := pos
				pursue(dt,hero,crowd,distance)
				if previous.distance_squared_to(pos)>0.0001:
					step = fposmod(step+dt*RUN_FPS,RUN_FRAMES)
			# Commit on arrival. Waiting another tick lets a running target
			# leave the attack radius before every windup.
			if pos.distance_to(hero)<=ATTACK_DISTANCE+0.01:
				detour=0
				target_dir = pos.direction_to(hero)
				flank_hold=0
				cue.emit("grunt")
				phase = "prepare"
				timer = Zombie.WINDUP
		"prepare":
			if timer <= 0.000001:
				phase = "strike"
				timer += Zombie.THRUST
		"strike":
			# Hit exactly once when the forehead reaches its furthest pose.
			var contact_time := Zombie.THRUST-Zombie.HIT_TIME
			if timer+dt>contact_time and timer<=contact_time:
				cue.emit("strike")
				if hero.distance_to(pos+target_dir*HEAD_CONTACT)<21 and (not terrain or terrain.clear(pos,hero)):
					struck.emit(target_dir)
			if timer <= 0.000001:
				phase = "recover"
				timer += Zombie.RECOVER
		"recover":
			if timer <= 0:
				phase = "approach"

