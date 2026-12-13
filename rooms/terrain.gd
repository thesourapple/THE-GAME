extends RefCounted

const SAFE := 180.0
# Actor coordinates are at torso height. Compare footprints on the ground.
const FEET := Vector2(0,20)
const BASE := Vector2(0,8)
const BODY := 10.0
const DEPTH := Vector2(1,0.5)
var draw_order: Array[int]=[]
const LOW := Vector2(22,52)
const HIGH := Vector2(618,301)
const RADII := [13.0,17.0,12.0]
var centers := PackedVector2Array()
var kinds := PackedInt32Array()
var graph := AStar2D.new()
const Glade := preload("res://rooms/glade.gd")
var glade: Glade
var trail := Vector2.ZERO
var start := Vector2.ZERO

func constrain(p: Vector2) -> Vector2:
	return glade.constrain(p) if glade else p.clamp(LOW,HIGH)

func inside(p: Vector2) -> bool:
	return p.distance_squared_to(constrain(p))<0.000001

func setup(layout, entrance: Vector2, beyond: Vector2) -> void:
	glade=layout
	trail=entrance
	start=layout.start
	for kind in 3:
		for p in [layout.pines,layout.rocks,layout.stumps][kind]:
			var margin: float=RADII[kind]+BODY+14
			if distance(p,trail,start)<margin or distance(p,layout.exit,beyond)<margin:
				continue
			if not clear(p+BASE-FEET,p+BASE-FEET,margin):continue
			centers.append(p)
			kinds.append(kind)
	# Connect visible points around each obstacle once per glade.
	for i in centers.size():
		draw_order.append(i)
		for j in 12:
			var p := ground_center(i)+Vector2.from_angle(TAU*j/12)*DEPTH*(radius(i)+BODY+3)
			if inside(p) and clear(p,p,BODY):
				connect_point(graph.get_point_count()+2,p)

	draw_order.sort_custom(func(a,b):return centers[a].y<centers[b].y)

func ground_center(i: int) -> Vector2:
	return centers[i]+BASE-FEET

func normal_at(i: int,point: Vector2) -> Vector2:
	return ((point-ground_center(i))/(DEPTH*DEPTH)).normalized()

func radius(i: int) -> float:
	return RADII[kinds[i]]

func distance(p: Vector2,a: Vector2,b: Vector2) -> float:
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b)) if a!=b else p.distance_to(a)

func clear(a: Vector2,b: Vector2,margin:=0.0) -> bool:
	for i in centers.size():
		if distance(ground_center(i)/DEPTH,a/DEPTH,b/DEPTH)<radius(i)+margin-0.001:return false
	return true

func connect_point(id: int,p: Vector2) -> void:
	graph.add_point(id,p)
	for other in graph.get_point_ids():
		if other!=id and clear(p,graph.get_point_position(other),BODY):
			graph.connect_points(id,other)

func waypoint(a: Vector2,b: Vector2) -> Vector2:
	if clear(a,b,BODY):return b
	connect_point(0,a)
	connect_point(1,b)
	var path := graph.get_point_path(0,1)
	graph.remove_point(0)
	graph.remove_point(1)
	return path[1] if path.size()>1 else a

func outside(p: Vector2) -> Vector2:
	for i in centers.size():
		var r := radius(i)+BODY
		var delta := (p-ground_center(i))/DEPTH
		if delta.length()<r:
			var normal := delta.normalized() if not delta.is_zero_approx() else Vector2.RIGHT
			p=ground_center(i)+normal*r*DEPTH
	return p

func safe(p: Vector2,others: Array) -> bool:
	if not inside(p) or distance(p,trail,start)<SAFE or not clear(p,p,BODY+4):return false
	for e in others:
		if e.pos.distance_to(p)<45:return false
	return waypoint(p,start)!=p

func spawn(preferred: Vector2,others: Array) -> Vector2:
	if safe(preferred,others):return preferred
	var best := Vector2.INF
	var cost := INF
	for x in range(48,600,24):
		for y in range(68,292,24):
			var p := Vector2(x,y)
			var d := preferred.distance_squared_to(p)
			if d<cost and safe(p,others):
				best=p
				cost=d
	return best

# Swept circle contact, also used on the short segment before the first shot frame.
func hit(a: Vector2,b: Vector2,margin:=0.0) -> Vector2:
	# Project movement into footprint space. Shots stay at their visual height.
	var scale := DEPTH if margin>0 else Vector2.ONE
	var segment := (b-a)/scale
	var ray := segment.normalized()
	var travel := segment.length()
	var index := -1
	for i in centers.size():
		var center := ground_center(i) if margin>0 else centers[i]
		var v := (center-a)/scale
		var along := v.dot(ray)
		if along<=0.0001:continue
		var r := radius(i)+margin
		var disc := r*r-v.length_squared()+along*along
		if disc<=0:continue
		var t := maxf(0,along-sqrt(disc))
		if t<travel:
			travel=t
			index=i
	return Vector2((ray*travel*scale).length() if index>=0 else a.distance_to(b),index)
# Pixel clusters are drawn at the same scale as the characters.
const PALETTE := {
	"a":"#122124","b":"#182e30","c":"#204040","d":"#30564b","e":"#4a7055","f":"#86a467",
	"g":"#28242b","h":"#483338","i":"#80513c","j":"#b67a4b","k":"#ebbc78",
	"l":"#2c3943","m":"#40525a","n":"#607276","o":"#95a29a"
}
const PINE := [
"...........e...........",
"..........ada..........",
"..........edc..........",
".........dedca.........",
"........aeddbca........",
".........dccba.........",
"........eddcbca........",
".......fedcccbba.......",
"......edccbccbbca......",
"........bcabbba........",
".......dddcacbca.......",
"......eedccdcbbba......",
".....eddcbccccbcba.....",
"....decbacdbbabcbca....",
".......addbccbba.......",
"......dedccacbcba......",
".....eedccbcccbbca.....",
"....edccbbcdccbbbba....",
"...dcbadeccccbcabbca...",
"..ecbaadccbbbccbaaba...",
"......dedbcacbbba......",
".....eedccbcccbbba.....",
"....eddcbbaccbbcbba....",
"...ddccbddbccbbbcbca...",
"..edcbaccdccbbbacbbaa..",
".dcbaadccbbaccbbaabbaa.",
"aba..cbbbaacbbbbb....aa",
"....aba..gihhgaaba.....",
".........gijhg.........",
".........gihhg.........",
"........giihhhg........",
".......giihghhhg.......",
"......gha....aahg......"]
const ROCK := [
".......aaaaaaa.......",
".....aaooonnnnaa.....",
"....aonnnnnmmmmla....",
"...aonnnnommmmllla...",
"..aednnnmmmmmllllla..",
"..dfednmmmmllllllla..",
".aeddmmmmmlmnnnmmmla.",
".adcmmmmllmnnmmmllla.",
"alclmllllmnmmmmllllla",
"allllllllmmmlllllbbba",
".abbbllllllbbbbbbaba.",
"..aaabbbbbbaaaaaaa...",
".....aaaaaa.........."]
const STUMP := [
".....ggggggg.....",
"...gkkkjjjjjjg...",
"..gkjjiijjjjjig..",
"..gkjiijjijijig..",
"..gijkjjjjjiihg..",
"..ghiiijjiihhhg..",
"..gihhiiihhhghg..",
"..gjhgijhhihghg..",
".gijhgiihgihghhg.",
".gihhgihhghhghhg.",
"gijhgiiihghhghhhg",
"ghggihhhgghhggghg",
"...ghggg..ggg...."]
var textures: Array[Texture2D]=[]

func make_textures() -> void:
	for rows in [PINE,ROCK,STUMP]:
		var image := Image.create(rows[0].length(),rows.size(),false,Image.FORMAT_RGBA8)
		for y in rows.size():
			for x in rows[y].length():
				var key: String=rows[y][x]
				if key!=".":image.set_pixel(x,y,Color(PALETTE[key]))
		textures.append(ImageTexture.create_from_image(image))

# Merge obstacles and characters by their ground line, keeping shadows below.
func draw_shadows(room) -> void:
	for i in centers.size():
		room.draw_set_transform(centers[i]+BASE,0,Vector2(1,0.35))
		room.draw_circle(Vector2.ZERO,radius(i)+7,Color("#111d22a0"))
		room.draw_set_transform(Vector2.ZERO)

func covers(rect: Rect2, base_y: float, actor: Vector2) -> bool:
	return base_y>actor.y+FEET.y and rect.intersects(Rect2(actor-Vector2(15,23),Vector2(30,43)))

func draw_until(room,index: int,feet_y: float) -> int:
	if centers.is_empty():return index
	if textures.is_empty():make_textures()
	while index<draw_order.size():
		var i := draw_order[index]
		var p := centers[i]
		if p.y+BASE.y>feet_y:break
		var tex := textures[kinds[i]]
		var size := tex.get_size()*2
		var rect := Rect2(p+Vector2(-size.x*0.5,12-size.y),size)
		var tint: Color=room.route[room.stage].tint
		if covers(rect,p.y+BASE.y,room.hero):tint.a=0.42
		for e in room.enemies:
			if e.phase!="dead" and covers(rect,p.y+BASE.y,e.pos):tint.a=0.42
		room.draw_texture_rect(tex,rect,false,tint)
		index+=1
	return index

# Forest silhouettes follow the same diagonal boundaries as movement.
func draw_border(room) -> void:
	if not glade or glade.cuts==Vector4.ZERO:return
	if textures.is_empty():make_textures()
	var pine := textures[0]
	for y in range(40,380,15):
		var limits := glade.span(clampf(y-20,52,301))
		for side in [-1,1]:
			var edge := limits.x if side<0 else limits.y
			var width := edge if side<0 else 640-edge
			var outer := 0.0 if side<0 else 640-width+23
			room.draw_rect(Rect2(outer,y,maxf(0,width-23),15),Color("#132023")*glade.tint)
			for j in range(0,int(width)+12,20):
				var k := absi(hash(Vector3i(y,j,side)))
				var x: float=edge+side*(j+8+k%12)
				var h := 40+((k>>5)%6)*6
				var w := roundf(h*0.69)
				var tone := 0.66-minf(0.33,j*0.004)+float((k>>9)%7)*0.045
				var tint := Color(tone,tone,tone,1)*glade.tint
				room.draw_texture_rect(pine,Rect2(roundf(x-w*0.5),y-h+(k>>13)%13,w,h),false,tint)
