extends RefCounted

const Glade := preload("res://rooms/glade.gd")
const Terrain := preload("res://rooms/terrain.gd")
const Passage := preload("res://rooms/passage.gd")
var rng := RandomNumberGenerator.new()
var maps: Array[Terrain]=[]
var passage := Passage.new()

# Use only this generator's random stream. Audio, particles and combat must not
# affect the next clearing, even when the last fight took longer than usual.
func generate(templates: Array,number: int) -> Array:
	rng.seed=number
	maps.clear()
	var result := []
	var direction := Vector2.RIGHT
	for i in templates.size():
		var accepted := false
		for attempt in 8:
			var g: Glade=templates[i].duplicate()
			var t := Terrain.new()
			if not populate(g,t,i,direction):continue
			maps.append(t)
			result.append(g)
			direction=g.outward()
			accepted=true
			break
		if not accepted:
			# Never mix a hand-built entrance with a procedurally chosen exit.
			maps.clear()
			push_warning("Using reference route for layout %d"%number)
			return templates.duplicate()
	return result

func gate(g: Glade,side: Vector2,inside: bool) -> Vector2:
	if side.x!=0:
		var inset := 60 if inside else 9
		var x := g.left+inset if side.x<0 else g.right-inset
		return Vector2(x,rng.randi_range(153,196))
	var y := 102 if inside else 62
	if side.y>0:y=353-y
	return Vector2(rng.randi_range(g.left+125,g.right-125),y)

func populate(g: Glade,t: Terrain,index: int,travel: Vector2) -> bool:
	# A short, tight middle room and a wider final stand.
	var inset: int=[32,80,8][index]+rng.randi_range(-8,8)
	g.left=22+inset+rng.randi_range(0,18)
	g.right=618-inset-rng.randi_range(0,18)
	var long := rng.randi_range(70,97)
	var short := rng.randi_range(8,32)
	var profiles := [Vector4(long,short,short,long),Vector4(short,long,long,short),
		Vector4(long,long,short,short),Vector4(short,short,long,long),
		Vector4(long,short,long,short),Vector4(short,long,short,long)]
	g.cuts=profiles[rng.randi_range(0,profiles.size()-1)]
	g.start=gate(g,-travel,true)
	var options := [Vector2.RIGHT,Vector2.UP,Vector2.DOWN,Vector2.LEFT]
	options.erase(-travel)
	if index==1:options.erase(travel)
	g.exit_side=options[rng.randi_range(0,options.size()-1)]
	g.exit=gate(g,g.exit_side,false)
	if g.exit.distance_to(g.start)<152:return false
	var entrance := passage.outside(g.start,-travel,g)
	var beyond := passage.outside(g.exit,g.exit_side,g)
	g.edges=PackedVector2Array()
	for right in [false,true]:
		for bottom in [false,true]:
			var y := rng.randi_range(82,116) if not bottom else rng.randi_range(238,275)
			var limits := g.span(y)
			g.edges.append(Vector2(limits.y-14 if right else limits.x+14,y))
	var props := PackedVector2Array()
	var count: int=[5,4,7][index]+rng.randi_range(0,1)
	for attempt in 120:
		var p := Vector2(rng.randi_range(g.left+55,g.right-55),rng.randi_range(102,268))
		var limits := g.span(p.y-12)
		if p.x<limits.x+48 or p.x>limits.y-48:continue
		if t.distance(p,entrance,g.start)<64 or t.distance(p,g.exit,beyond)<58:continue
		if near(p,g.edges,55) or near(p,props,78):continue
		props.append(p)
		if props.size()==count:break
	if props.size()<count-1:return false
	g.pines=PackedVector2Array()
	g.rocks=PackedVector2Array()
	g.stumps=PackedVector2Array()
	for j in props.size():
		match j%3:
			0:g.pines.append(props[j])
			1:g.rocks.append(props[j])
			2:g.stumps.append(props[j])
	t.setup(g,entrance,beyond)
	if t.centers.size()!=props.size():return false
	if not t.clear(entrance,g.start,26) or not t.clear(g.exit,beyond,26):return false
	if t.waypoint(g.start,g.exit)==g.start:return false
	for p in g.edges:
		if not t.inside(p) or not t.clear(p,p,14) or t.waypoint(p,g.start)==p:return false
	g.initial=PackedVector2Array()
	var enemies := 3
	if index==0:enemies=rng.randi_range(2,3)
	if index==2:enemies=rng.randi_range(3,4)
	for attempt in 180:
		var y := rng.randi_range(72,278)
		var span := g.span(y)
		var p := Vector2(rng.randi_range(int(span.x)+18,int(span.y)-18),y)
		if near(p,g.initial,68) or near(p,g.edges,39) or near(p,props,46):continue
		if p.distance_to(g.exit)<42 or not t.safe(p,[]):continue
		g.initial.append(p)
		if g.initial.size()==enemies:return true
	return false

func near(p: Vector2,points: PackedVector2Array,limit: float) -> bool:
	for other in points:
		if other.distance_squared_to(p)<limit*limit:return true
	return false

