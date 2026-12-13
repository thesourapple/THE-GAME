extends RefCounted

signal head_landed(point: Vector2)

# All poses use unscaled pixels from the same Pilot atlas as the player.
const SWATCH := {
	0xf7ce77: Color("#accc69"), 0x894000: Color("#647c38"),
	0x4e0400: Color("#203138"), 0x721100: Color("#bc4b62"),
	0xe14b31: Color("#ff9387"), 0x111113: Color("#652735"),
	0x817e52: Color("#bc503e"), 0x394f78: Color("#515079"),
	0x00102d: Color("#322f4b"), 0xf0c602: Color("#df9965"),
	0xddcc10: Color("#df9965"), 0x000000: Color("#352539")
}
const SKIN := 0xf7ce77
const DARK := 0x4e0400
const TORN := 0x111113
const NEIGHBOURS := [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
const SCALE := 2
const GROUND := Vector2(0,20)
const WINDUP := 0.20
const THRUST := 0.12
const HIT_TIME := THRUST/3.0
const RECOVER := 0.40
const FALL := 0.48
const HOLD := 2.4
const DUST := 1.15
const LAND := 0.46
const BOUNCE := 0.20
const PUSH_TIME := preload("res://slash.gd").PUSH_TIME
var poses := {}
var heads := []
var bodies := []
var corpses: Array[Dictionary] = []
var palette := {}


func _init(clips: Dictionary) -> void:
	for name in ["unarmed","unarmed_walk","death"]:
		var rows := []
		for r in clips[name].size():
			var frames := []
			for frame in clips[name][r]:
				var img := reskin(frame.get_image(),r<2 and name!="death")
				frames.append(ImageTexture.create_from_image(img))
			rows.append(frames)
		poses[name]=rows
	for r in 4:
		var base: Image = poses.unarmed[r][0].get_image()
		var cut: int = [13,12,13,13][r]
		heads.append(ImageTexture.create_from_image(base.get_region(Rect2i(0,0,base.get_width(),cut))))
		bodies.append(ImageTexture.create_from_image(base.get_region(Rect2i(0,cut,base.get_width(),base.get_height()-cut))))

# The death strip uses a slightly different palette. Match its colours to the
# same ramps once instead of applying a green filter to the whole character.
func source_color(pixel: Color) -> int:
	if pixel.a==0:
		return -1
	var key := pixel.to_rgba32() >> 8
	if SWATCH.has(key):
		return key
	if not palette.has(key):
		var best := INF
		palette[key] = key
		for k in SWATCH:
			var c := Color.hex((k<<8)|255)
			var dist := Vector3(c.r,c.g,c.b).distance_squared_to(Vector3(pixel.r,pixel.g,pixel.b))
			if dist<best:
				best = dist
				palette[key] = k
	return palette[key]

func reskin(source: Image, face: bool) -> Image:
	var out := source.duplicate() as Image
	var eyes: Array[Vector2i] = []
	var bounds := Rect2i(Vector2i.ZERO,source.get_size())
	var hairline := source.get_used_rect().position.y+4
	for y in source.get_height():
		for x in source.get_width():
			var p := Vector2i(x,y)
			var key := source_color(source.get_pixelv(p))
			if key<0:
				continue
			var colour: Color = SWATCH[key]
			if key==DARK and face and x>=3:
				var skin := 0
				var isolated := true
				for offset in NEIGHBOURS:
					var q: Vector2i = p+offset
					if bounds.has_point(q):
						var near := source_color(source.get_pixelv(q))
						if near==DARK:
							isolated=false
						if near==SKIN:
							skin+=1
				if isolated and skin>=3:
					eyes.append(p)
			# Broaden the pink patch at the hairline without adding pixels outside the head.
			if key==DARK and y<=hairline and x>0 and x+1<source.get_width():
				if source_color(source.get_pixel(x-1,y))==0x721100 or source_color(source.get_pixel(x+1,y))==0xe14b31:
					colour=Color("#e16c72") if (x+y)%3 else Color("#ffa299")
			if key==TORN and y+1<source.get_height():
				var below := source_color(source.get_pixel(x,y+1))
				if below in [-1,0x394f78,0x00102d] and x%4==1:
					colour=SWATCH[SKIN]
				elif below==0x817e52 and x%3==0:
					colour=Color("#df7952")
			out.set_pixelv(p,colour)
	for p in eyes:
		var above := p+Vector2i.UP
		if bounds.has_point(above) and source_color(source.get_pixelv(above))==SKIN:
			out.set_pixelv(above,Color("#68853a"))
		out.set_pixelv(p,Color.WHITE)
	return out

func shadow(canvas: Node2D, ground: Vector2, radius: float) -> void:
	canvas.draw_set_transform(ground.round(),0,Vector2(1,0.3))
	canvas.draw_circle(Vector2.ZERO,radius,Color("#16222999"))
	canvas.draw_set_transform(Vector2.ZERO)

func view_row(ray: Vector2) -> int:
	var row := 0 if ray.y>0.68 else 1
	if ray.y< -0.35:
		row = 2 if ray.y< -0.85 else 3
	return row

func draw_live(canvas: Node2D, pos: Vector2, ray: Vector2, phase: String, timer: float, flash: float, impact: Vector2, step: float) -> void:
	var side := -1 if ray.x<0 else 1
	var row := view_row(ray)
	var ground := pos+GROUND
	var base := (ground+impact*3*clampf(flash/0.1,0,1)).round()
	var tint := Color(1.75,1.34,1.2) if flash>0.035 else Color.WHITE
	var scale := Vector2(side*SCALE,SCALE)
	shadow(canvas,ground,14)
	if phase=="pushed":
		var tex: Texture2D=poses.unarmed[row][0]
		var recoil := clampf(timer/PUSH_TIME,0,1)
		var lift := sin(recoil*PI)*4.0
		canvas.draw_set_transform((ground-Vector2.DOWN*lift).round(),impact.x*0.28*recoil,scale)
		canvas.draw_texture(tex,Vector2(-floorf(tex.get_width()*0.5),-tex.get_height()),tint)
	elif phase=="idle" or phase=="approach" or phase=="recover" and timer<RECOVER-0.24:
		var walking := phase=="approach"
		var frames: Array = poses.unarmed_walk[row] if walking else poses.unarmed[row]
		var idx := int(step) if walking else int((RECOVER-timer-0.24)*9)
		var tex: Texture2D = frames[idx%frames.size()]
		canvas.draw_set_transform(base,0,scale)
		canvas.draw_texture(tex,Vector2(-floorf(tex.get_width()*0.5),-tex.get_height()),tint)
	else:
		# Discrete poses. Feet stay planted, then the shoulders follow the forehead.
		var index := 0
		if phase=="prepare":
			index=clampi(int((1-timer/WINDUP)*6),0,5)
		elif phase=="strike":
			index=6+clampi(int((THRUST-timer+0.00001)/HIT_TIME),0,2)
		else:
			index=9+clampi(int((RECOVER-timer)/0.08),0,2)
		var reach: float = [0,-1,-2,-3,-4,-4,1,6,5,3,1,0][index]
		var lift: float = [0,0,-1,-2,-2,-2,0,3,3,2,1,0][index]
		var tilt: float = [0,-0.05,-0.12,-0.24,-0.33,-0.33,0.04,0.51,0.43,0.26,0.12,0][index]
		var head: Texture2D = heads[row]
		var body: Texture2D = bodies[row]
		var offset := (ray*reach).round()
		# Compress depth in the overhead view. The whole body follows a vertical lunge.
		offset.y *= 0.6
		lift *= absf(ray.x)
		var body_shift := Vector2(offset.x*0.34,offset.y*0.78).round()*SCALE
		var neck := base+Vector2(0,-body.get_height()*SCALE)
		var head_pos := neck+Vector2(0,-floorf(head.get_height()/2.0)*SCALE)+(offset+Vector2.DOWN*lift).round()*SCALE
		var shoulder := neck+body_shift
		canvas.draw_set_transform(base+body_shift,0,scale)
		canvas.draw_texture(body,Vector2(-floorf(body.get_width()/2.0),-body.get_height()),tint)
		canvas.draw_set_transform(Vector2.ZERO)
		# Stepped folds bridge the collar and the moving head.
		for n in 4:
			var fold := shoulder.lerp(head_pos,n/4.0).round()
			canvas.draw_rect(Rect2(fold-Vector2(5,2),Vector2(10,4)),Color("#752d38")*tint)
		canvas.draw_set_transform(head_pos,tilt*ray.x,scale)
		var head_tint := tint
		if phase=="prepare" and timer<0.1 and flash<=0.035:
			head_tint=Color(1.5,0.65,0.58)
		canvas.draw_texture(head,Vector2(-floorf(head.get_width()/2.0),-ceilf(head.get_height()/2.0)),head_tint)
	canvas.draw_set_transform(Vector2.ZERO)

# Sample exactly the final pose so that the pixels don't jump when ash starts.
func add_ash(pixels: Array, tex: Texture2D, center: Vector2, side: int, rotation: float) -> void:
	var last := tex.get_image()
	var rect := last.get_used_rect()
	for y in range(rect.position.y,rect.end.y):
		for x in range(rect.position.x,rect.end.x):
			var color := last.get_pixel(x,y)
			if color.a==0:
				continue
			var local := (Vector2(x+0.5,y+0.5)-tex.get_size()*0.5)*Vector2(side*SCALE,SCALE)
			pixels.append({"pos":(center+local.rotated(rotation)-Vector2.ONE).round(),"color":color,
				"delay":randf_range(0,0.34)+0.22*(y-rect.position.y)/rect.size.y,
				"drift":Vector2(randf_range(-6,17),-randf_range(13,37))})

func kill(pos: Vector2, direction: Vector2) -> void:
	var side := -1 if direction.x<0 else 1
	var ground := (pos+GROUND+direction*13).clamp(Vector2(26,47),Vector2(614,319)).round()
	var last: Texture2D=poses.death[0].back()
	var pixels := []
	add_ash(pixels,last,ground+Vector2(side*(last.get_width()%2),-last.get_height()),side,0.0)
	corpses.append({"age":0.0,"start":pos+GROUND,"end":ground,"side":side,"pixels":pixels})

# Knife finish. Use the same two sprite layers as the headbutt, with separate
# ground positions and heights. Slide along a wall if the landing is obstructed.
func finish(pos: Vector2, direction: Vector2) -> void:
	var side := -1 if direction.x>0 else 1
	var row := view_row(-direction)
	var head: Texture2D=heads[row]
	var body: Texture2D=bodies[row]
	var start := pos+GROUND
	var low := Vector2(20,49)
	var high := Vector2(620,319)
	var body_end := (start+direction*17).clamp(low,high).round()
	var skew := direction.orthogonal()*9.0
	var head_end := (start+direction*65+skew).clamp(low,high).round()
	if head_end.distance_to(body_end)<34:
		var left := (body_end+direction.orthogonal()*48).clamp(low,high)
		var right := (body_end-direction.orthogonal()*48).clamp(low,high)
		head_end=(left if left.distance_to(body_end)>right.distance_to(body_end) else right).round()
	var pixels := []
	var tilt := -side*PI/2
	add_ash(pixels,body,body_end-Vector2.DOWN*body.get_width(),side,tilt)
	add_ash(pixels,head,head_end-Vector2.DOWN*head.get_width(),side,tilt)
	corpses.append({"age":0.0,"start":start,"end":body_end,"side":side,"pixels":pixels,
		"head":head,"body":body,"head_end":head_end,"tilt":tilt})

func draw_piece(canvas: Node2D, tex: Texture2D, ground: Vector2, height: float, angle: float, side: int) -> void:
	canvas.draw_set_transform((ground-Vector2.DOWN*height).round(),angle,Vector2(side*SCALE,SCALE))
	canvas.draw_texture(tex,-tex.get_size()*0.5)
	canvas.draw_set_transform(Vector2.ZERO)

func draw_finish(canvas: Node2D, c: Dictionary, ash: float) -> void:
	var head: Texture2D=c.head
	var body: Texture2D=c.body
	var t := clampf(c.age/0.31,0,1)
	var flight := clampf(c.age/LAND,0,1)
	var bounce := clampf((c.age-LAND)/BOUNCE,0,1)
	var ground: Vector2=c.start.lerp(c.end,1.0-(1.0-t)*(1.0-t))
	var landing: Vector2=c.start.lerp(c.head_end,flight*0.84+bounce*0.16)
	var shadow_size := 1.0-clampf(ash*1.5,0,1)
	shadow(canvas,ground,12*shadow_size)
	shadow(canvas,landing,(6+6*flight)*shadow_size)
	if ash>0:
		return
	var lift := lerpf(body.get_height(),body.get_width(),t)+sin(t*PI)*4.0
	var height := lerpf(body.get_height()*2+head.get_height(),head.get_width(),flight)
	var arc_height := clampf(landing.y-46,8,30)
	height+=4.0*flight*(1.0-flight)*arc_height+4.0*bounce*(1.0-bounce)*6.0
	draw_piece(canvas,body,ground,lift,c.tilt*smoothstep(0,1,t),c.side)
	draw_piece(canvas,head,landing,height,c.tilt*(4.4*flight+0.6*bounce),c.side)

func tick(dt: float) -> void:
	for i in range(corpses.size()-1,-1,-1):
		var c := corpses[i]
		if c.has("head") and c.age<LAND and c.age+dt>=LAND:
			head_landed.emit(c.start.lerp(c.head_end,0.84))
		corpses[i].age+=dt
		if corpses[i].age>=fall_time(corpses[i])+HOLD+DUST:
			corpses.remove_at(i)

func fall_time(c: Dictionary) -> float:
	return LAND+BOUNCE if c.has("head") else FALL

func draw_dead(canvas: Node2D) -> void:
	var frames: Array=poses.death[0]
	for corpse in corpses:
		var ash: float = (corpse.age-fall_time(corpse)-HOLD)/DUST
		if corpse.has("head"):
			draw_finish(canvas,corpse,ash)
		else:
			var t := clampf(corpse.age/FALL,0,1)
			var ground: Vector2 = corpse.start.lerp(corpse.end,1.0-(1.0-t)*(1.0-t))
			shadow(canvas,ground,lerpf(14,19,t)*(1.0-clampf(ash*1.5,0,1)))
			if ash<=0:
				var image: Texture2D=frames[mini(int(t*frames.size()),frames.size()-1)]
				canvas.draw_set_transform(ground.round(),0,Vector2(corpse.side*SCALE,SCALE))
				canvas.draw_texture(image,Vector2(-floorf(image.get_width()/2.0),-image.get_height()))
				canvas.draw_set_transform(Vector2.ZERO)
		if ash>0:
			for pixel in corpse.pixels:
				var f := clampf((ash-pixel.delay)/0.44,0,1)
				if f>=1:
					continue
				var c: Color=pixel.color.lerp(Color("#b8afa0"),minf(1,f*6))
				c.a=1-smoothstep(0.2,1.0,f)
				var p: Vector2=pixel.pos+pixel.drift*f+Vector2.RIGHT*sin(f*8)*f*3
				canvas.draw_rect(Rect2(p.round(),Vector2.ONE*(1 if f>0.45 else SCALE)),c)

