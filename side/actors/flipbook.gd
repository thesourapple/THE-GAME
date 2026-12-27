extends RefCounted
# Gameplay picks a single pre-drawn image. World contacts and the collision
# solver can move continuously without rotating or stretching the artwork.
const HERO := preload("res://side/actors/frames/hero.png")
const TABLE := preload("res://side/actors/frames/clips.json")
const Knife := preload("res://side/knife.gd")
const Gait := preload("res://side/gait.gd")
const Impact := preload("res://side/impact.gd")

var clips: Dictionary = {}
var selected := ""
var index := 0
var special := ""
var progress := 0.0
var rolling := -1.0
var loading := -1.0
var cutting := -1.0

func outfit(texture: Texture2D) -> void:
	clips = {}
	if texture and texture.resource_path.get_base_dir()=="res://side/actors/frames":
		clips = TABLE.data[texture.resource_path.get_file().get_basename()]

func tick(roll: float, reload_phase: float, cut: float) -> void:
	special = ""
	rolling = roll
	loading = reload_phase
	cutting = cut

func action(key: String,t: float) -> void:
	special = key
	progress = t

func frame(key: String, t := 0.0, cycle := false) -> Array:
	var cells: Array = clips[key]
	selected = key
	index = posmod(roundi(t*cells.size()),cells.size()) if cycle else roundi(clampf(t,0,1)*(cells.size()-1))
	return cells[index]

func hero(a) -> Array:
	if a.hp<=0:
		return frame("dead",a.death/0.6)
	if a.ladder_rise>=0 and a.ladder_turn>=0.23:
		if a.ladder_turn<0.95:
			var pivot := "pivotLeft" if a.face<0 else "pivot"
			return frame(pivot+("1" if a.ladder_rise>a.ladder_height*0.5 else "0"),inverse_lerp(0.23,1.0,a.ladder_turn))
		return frame("climb",a.climb_frame()/58.0)
	if special!="":
		return frame(special,progress)
	var low := int(a.low>=0.5)
	var armed := int(a.armed and (a.pickup_time<0 or a.pickup_armed or a.pickup_time>=0.18))
	if rolling>=0:
		return frame("roll%d_%d"%[low,armed],rolling/Gait.ROLL_TIME)
	if cutting>=0:
		return frame("cut"+str(low),cutting/Knife.DURATION)
	if loading>=0:
		return frame("load"+str(low),loading)
	if a.pickup_time>=0:
		var reach := smoothstep(0,0.15,a.pickup_time)*(1-smoothstep(0.18,a.GRAB_TIME,a.pickup_time))
		var height := clampi(roundi((a.position.y-a.pickup_target.y-5)/10),0,3)
		return frame("collect"+str(height),reach)
	if a.reaching>0:
		var target: Vector2 = a.local_point(a.handle-a.position) if a.handle!=Vector2.ZERO else Vector2(14,33)
		var level := clampi(roundi((target.y-18)/7),0,4)
		var ahead := clampi(roundi((target.x-4)/6),0,2)
		return frame("reach%d_%d"%[level,ahead],a.reaching)
	if a.hurt>0.0:
		return frame("stun",sin(PI*clampf(a.hurt/0.21,0,1)))
	if a.low>0.12 and a.low<0.88:
		return frame("duck"+str(armed),a.low)
	var aim := clampi(roundi(a.pitch/0.105)+14,1,27)
	if armed and a.kick>0.076:
		return frame("kick%d_%d"%[low,aim],(0.16-a.kick)/0.084)
	if not low and absf(a.yaw)<0.68 and a.weight<0.45:
		return frame("turn"+str(armed),absf(a.yaw)/0.68)
	var mode := "low" if low else "idle"
	var walking: bool = a.weight>=0.33
	if walking:
		mode = "sneak" if low else ("run" if a.run>=0.55 else "walk")
	var angle := -1
	if armed:
		if not walking and not low and a.kick<=0 and a.ready_weight>0.62 and a.ready_weight<0.94:
			return frame("raise"+str(aim),inverse_lerp(0.62,0.94,a.ready_weight))
		angle = aim if a.ready_weight>0.65 or a.kick>0 else 0
	var t: float = a.phase if walking else float(sin(a.clock*2.22)>0.28)
	return frame(mode+str(angle),t,walking)

func infected(a) -> Array:
	if a.collapse:
		var fall = a.collapse
		if fall.start[0].y<14:
			return frame("fold",a.death/0.64)
		var zone := mini(fall.zone,Impact.Zone.LEG) if fall.zone!=Impact.Zone.BLADE else Impact.Zone.TORSO
		return frame("fall%d_%d"%[int(fall.side),zone],a.death/0.92)
	if a.hp<=0:
		return frame("dead",a.death/0.60)
	if a.impact:
		var direction := 1 if a.impact.direction.x*a.face>=0 else -1
		var zone: int = Impact.Zone.TORSO if a.impact.zone==Impact.Zone.BLADE else a.impact.zone
		return frame("hit%d_%d"%[direction,zone],a.impact.age/0.3)
	if a.feeding:
		return frame("feed",a.clock*5.4/TAU,true)
	if a.prone:
		return frame("prone",1.0 if a.sleeping else smoothstep(0.34,0.93,a.rising))
	if a.sleeping or a.rising>0:
		return frame("kneel",1.0 if a.sleeping else smoothstep(0,0.56,a.rising))
	if a.windup>=0:
		return frame("strike",a.windup)
	if a.weight>0.24:
		return frame("walk",a.phase,true)
	return frame("idle",a.clock*2.68/TAU,true)

func paint(a, tint: Color) -> void:
	var cell := infected(a) if a.infected else hero(a)
	var src := Rect2(cell[0],cell[1],cell[2],cell[3])
	var at := Vector2(cell[4],cell[5])
	var direction: int = a.face
	if selected=="climb":
		direction = 1
		# Body moves continuously between integer keys, planted palms do not.
		at.y += a.ladder_rise-roundf(a.ladder_rise)
	elif a.collapse:
		# Do not let the printed silhouette go through a closed door.
		at.x = clampf(at.x,a.collapse.limits.x,a.collapse.limits.y-src.size.x)
	a.draw_set_transform(Vector2.ZERO,0,Vector2(direction,1))
	a.draw_texture_rect_region(a.skin,Rect2(at,src.size),src,tint)
	a.draw_set_transform(Vector2.ZERO)
