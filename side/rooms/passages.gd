extends RefCounted

# The rear pier is a 3D mesh. The door and front cut share its perspective,
# but render on different sides of the actors to allow cutaway fading.
const Partition := preload("res://side/partition.gd")
const Layout := preload("res://side/rooms/layout.gd")
const OUTLINE := Color("#ffedbd")
const GLEAM := Color("#ffdb98")
const INK := Color("#0c191c")
const DOOR := Partition.HEIGHT
const GRIP := preload("res://side/world_grid.gd").HANDLE

# Inset the two ends equally from the projected hinge and stop. The
# plaque occupies the same piece of wall from every viewing direction.
const PLATE_BACK := -Partition.FOCAL*9.0/(Partition.RISE-9.0)
const PLATE_FRONT := Partition.FOCAL*9.0/(Partition.RISE+9.0)
const PLATE := Rect2(PLATE_BACK,DOOR+6.0,PLATE_FRONT-PLATE_BACK,10)
const CASING_Z := Partition.JAMB_Z+6.0

var plan: Layout
var walls := {}

func _init(layout: Layout) -> void:
	plan = layout
	for i in range(1,plan.rooms.size()):
		var room := plan.rooms[i]
		walls[room.id] = Partition.new(room.left,plan.rooms[i-1].right_wall,room.left_wall)

func align(eye_x: float) -> void:
	for wall: Partition in walls.values():
		wall.align(eye_x)

func draw_back(canvas: Node2D, cam: float, active := "") -> void:
	for key in walls:
		var wall: Partition = walls[key]
		if in_view(wall,cam):
			door_leaf(canvas,wall,key,active==key)

func draw_front(canvas: Node2D, cam: float, player_x: float, cover := Callable()) -> void:
	room_shade(canvas,cam,player_x)
	for key in walls:
		var wall: Partition = walls[key]
		if in_view(wall,cam):
			near_wall(canvas,wall,key,player_x,cover)
	canvas.draw_rect(Rect2(cam,Partition.FRONT_Y,384,216-Partition.FRONT_Y),Color("#10141f"))

static func in_view(wall: Partition, cam: float) -> bool:
	# An open leaf extends towards the preceding room even when the wall
	# itself is already just beyond the right edge of the screen.
	return maxf(wall.cut.x,wall.hinge.x)+20>=cam and minf(wall.cut.x,wall.hinge.x)-40<=cam+384

# A face seen exactly edge-on has no pixels. Its perpendicular end remains
# visible, so never force the side onto either side of the vanishing point.
func patch(canvas: Node2D, a: Vector2, b: Vector2, left: float,
		right: float, base: float, top: float, tint: Color) -> void:
	if absf(b.x-a.x)*(right-left)<0.045:
		return
	var l := a.lerp(b,left)
	var r := a.lerp(b,right)
	var u := Vector2.UP*Partition.scale_at(l)
	var v := Vector2.UP*Partition.scale_at(r)
	canvas.draw_colored_polygon(PackedVector2Array([l+u*base,r+v*base,r+v*top,l+u*top]),tint)

# Use narrow sections for the atlas print, otherwise a single pair of
# triangles kinks the lettering along the diagonal. Keep the original
# reading order on both faces. Do not draw a sliver across the cut end.
static func draw_panel(canvas: Node2D, wall: Partition, atlas: Texture2D,
		region: Rect2, bounds: Rect2, tint: Color, thickness := 0.0) -> void:
	var corners := wall.panel_corners(bounds,thickness)
	var span := corners[1].x-corners[0].x
	if span<1.0 or tint.a<=0.0:
		return
	tint.a *= smoothstep(1.0,maxf(2.0,region.size.x*0.26),span)
	var shadow := wall.panel_corners(bounds)
	for i in 4:
		shadow[i].y += 0.7+thickness*0.6
	Partition.textured_quad(canvas,shadow,region,Color(0.03,0.05,0.07,tint.a*0.58),atlas)
	# Flat paper needs only the cast shadow. Raised fittings have a
	# shaded return following the silhouette back to the mounting plane.
	var layers := ceili(thickness*2)
	for i in layers:
		var t := float(i)/layers
		var section := wall.panel_corners(bounds,thickness*t)
		var shade := lerpf(0.30,0.56,t)
		var backing := tint*Color(shade,shade,shade)
		backing.a *= tint.a
		Partition.textured_quad(canvas,section,region,backing,atlas)
	var sections := 6 if bounds.size.x>50 else 3
	var strip := region
	strip.size.x /= sections
	var top := corners[0]
	var bottom := corners[3]
	for i in sections:
		var t := (i+1.0)/sections
		var next_top := corners[0].lerp(corners[1],t)
		var next_bottom := corners[3].lerp(corners[2],t)
		Partition.textured_quad(canvas,PackedVector2Array([top,next_top,next_bottom,bottom]),strip,tint,atlas)
		strip.position.x += strip.size.x
		top = next_top
		bottom = next_bottom

# Parameterise the texture along the same projected line as the solid.
# No screen-space noise. The wear travels with the leaf and its latch.
static func skin(canvas: Node2D,a: Vector2,b: Vector2,low: float,high: float,
		atlas: Texture2D,src: Rect2,color: Color) -> void:
	if absf(a.x-b.x)<1 or color.a<=0: return
	var count := 1 if is_equal_approx(a.y,b.y) else 8
	var piece := src
	piece.size.x /= count
	for i in count:
		var l := a.lerp(b,float(i)/count)
		var r := a.lerp(b,float(i+1)/count)
		var u := Vector2.UP*Partition.scale_at(l)
		var v := Vector2.UP*Partition.scale_at(r)
		Partition.textured_quad(canvas,PackedVector2Array([l+u*high,r+v*high,r+v*low,l+u*low]),piece,color,atlas)
		piece.position.x += piece.size.x

func door_leaf(canvas: Node2D, wall: Partition, key: String, active: bool) -> void:
	var hinge := wall.hinge
	var jamb := wall.jamb
	var tip := wall.leaf_tip(plan.hinges[key])
	var border := OUTLINE if active else INK
	var paint: Color = plan.by_id[key].door_color
	var trim: Color = plan.by_id[key].door_trim
	var rear_scale := Partition.scale_at(hinge)
	var tip_scale := Partition.scale_at(tip)
	var far_half := Partition.half_extent(hinge)
	var near_half := Partition.half_extent(jamb)
	# Both edges of the sill slope towards the same vanishing point as the
	# rear pier, even when its projection changes direction.
	var sill := PackedVector2Array([hinge-Vector2(far_half,0),hinge+Vector2(far_half,0),
			jamb+Vector2(near_half,0),jamb-Vector2(near_half,0)])
	canvas.draw_colored_polygon(sill,Color("#25242999"))
	for direction in [-1.0,1.0]:
		canvas.draw_line(hinge+Vector2(far_half*direction,0),jamb+Vector2(near_half*direction,0),Color("#827465"),0.75)
	var shade := Vector2(13,4)
	if absf((tip-hinge).cross(shade))>0.5:
		canvas.draw_colored_polygon(PackedVector2Array([hinge,tip,tip+shade,hinge+shade]),Color("#07121a80"))
	# Recessed jamb at the back of the opening.
	var post := DOOR*rear_scale
	var metal := paint.lerp(Color("#d0c7ab"),0.38)
	canvas.draw_rect(Rect2(hinge.x-far_half,hinge.y-post,2*far_half,post),Color("#303a40"))
	for facing in [-1.0,1.0]:
		var x: float = hinge.x+facing*(far_half-1.2)
		canvas.draw_rect(Rect2(x-0.7,hinge.y-post,1.4,post),metal)
	var latch := tip
	var offset := wall.leaf_offset(tip)
	hinge.x += offset*rear_scale
	tip.x += offset*tip_scale
	patch(canvas,hinge,tip,0,1,0,DOOR,paint)
	var room = plan.by_id[key]
	if room.door_skin:
		skin(canvas,hinge,tip,0,DOOR,room.door_skin,room.door_region,Color.WHITE)
	else:
		patch(canvas,hinge,tip,0.05,0.96,2,DOOR-2,trim)
		patch(canvas,hinge,tip,0.09,0.91,4,DOOR-3,paint)
		patch(canvas,hinge,tip,0.13,0.87,35,DOOR-5,INK)
		patch(canvas,hinge,tip,0.19,0.81,37,DOOR-7,Color("#202d36"))
		patch(canvas,hinge,tip,0.19,0.81,47,DOOR-8,Color("#586260"))
		patch(canvas,hinge,tip,0.19,0.81,42,43,INK)
		patch(canvas,hinge,tip,0.18,0.84,33.8,34.4,Color("#b9b4a0"))
		patch(canvas,hinge,tip,0.12,0.88,4,10,Color("#28313a"))
		patch(canvas,hinge,tip,0.68,0.82,GRIP-5,GRIP+4,trim)
		patch(canvas,hinge,tip,0.44,0.80,GRIP-1,GRIP+1,GLEAM)
	var top := Vector2.UP*DOOR
	canvas.draw_line(hinge+top*rear_scale,tip+top*tip_scale,border,1.5)
	canvas.draw_line(hinge,tip,border,1.5)
	canvas.draw_line(hinge+top*rear_scale,hinge,border,1.5)
	canvas.draw_line(tip+top*tip_scale,tip,border,3.0)
	canvas.draw_line(tip+top*tip_scale,tip,Color("#928770"),1)
	for y in [8,DOOR-9]:
		canvas.draw_rect(Rect2(hinge.x-1,hinge.y-y*rear_scale,3,4),Color("#b79264"))
	# Show the lock stile in section as the broad face turns out of view.
	var edge := 1.0-smoothstep(5.0,24.0,absf(tip.x-hinge.x))
	if edge>0.0:
		tip = latch
		var w := Partition.LEAF_HALF*tip_scale
		var h := DOOR*tip_scale
		canvas.draw_rect(Rect2(tip.x-w,tip.y-h,2*w,h),Color(border,edge))
		canvas.draw_rect(Rect2(tip.x-w+1,tip.y-h+1,2*w-2,h-2),Color(paint,edge))
		canvas.draw_rect(Rect2(tip.x-w+2,tip.y-(DOOR-7)*tip_scale,2*w-4,16*tip_scale),Color(trim,edge))
		canvas.draw_rect(Rect2(tip.x-1,tip.y-(DOOR-8)*tip_scale,2,12*tip_scale),Color("#647679",edge))
		canvas.draw_rect(Rect2(tip.x-2,tip.y-(GRIP+4)*tip_scale,4,10*tip_scale),Color(INK,edge))
		canvas.draw_rect(Rect2(tip.x-3,tip.y-(GRIP+1)*tip_scale,6,2*tip_scale),Color(GLEAM,edge))
		canvas.draw_rect(Rect2(tip.x-w+1,tip.y-9*tip_scale,2*w-2,7*tip_scale),Color(trim,edge))

func room_shade(canvas: Node2D, cam: float, player_x: float) -> void:
	for i in plan.rooms.size():
		var room := plan.rooms[i]
		if room.right+96<cam or room.left>cam+480:
			continue
		var darkness := plan.darkness(room.id,player_x)
		if darkness<=0:
			continue
		var left := Vector2(room.left,Partition.FLOOR_Y)
		var right := Vector2(room.right,Partition.FLOOR_Y)
		var bottom_l := Vector2(left.x,Partition.FRONT_Y)
		var bottom_r := Vector2(right.x,Partition.FRONT_Y)
		# The shade starts on the far side of the frame. Keep the lock
		# and the door edge in the light when viewed along the wall.
		if i>0:
			var wall: Partition = walls[room.id]
			left = wall.jamb if wall.pitch>=0 else wall.hinge
			left.x += Partition.half_extent(left)
			bottom_l = wall.cut+Vector2.RIGHT*Partition.half_extent(wall.cut)
		if i+1<plan.rooms.size():
			var wall: Partition = walls[plan.rooms[i+1].id]
			right = wall.jamb if wall.pitch<=0 else wall.hinge
			right.x -= Partition.half_extent(right)
			bottom_r = wall.cut-Vector2.RIGHT*Partition.half_extent(wall.cut)
		var corners := PackedVector2Array([Vector2(left.x,0),Vector2(right.x,0),
				right,bottom_r,bottom_l,left])
		canvas.draw_colored_polygon(corners,Color("#080c15",darkness))

# Intersect the foot ellipse with the actor's side of the closed sill.
# In unit-circle space the cut is a chord. Keep the arc facing the actor.
func contact_patch(at_x: float, radius: Vector2) -> PackedVector2Array:
	for key in walls:
		var wall: Partition = walls[key]
		var axis := Vector2(radius.x,-wall.pitch*radius.y)
		var extent := axis.length()
		var dx: float = at_x-wall.center.x
		if absf(dx)>=extent:
			continue
		var dist := absf(dx)+extent*smoothstep(0,0.45,plan.hinges[key])
		if dist>=extent:
			continue
		var normal := axis if dx>=0 else -axis
		var angle := acos(-dist/extent)
		var arc := PackedVector2Array()
		for i in 33:
			var point := Vector2.from_angle(normal.angle()+angle*(i/16.0-1.0))
			arc.append(point*radius)
		return arc
	return PackedVector2Array()

func draw_contact(canvas: Node2D, center: Vector2, at_x: float, radius: Vector2, tint: Color) -> void:
	var patch := contact_patch(at_x,radius)
	if patch.is_empty():
		canvas.draw_set_transform(center,0,Vector2(1.0,radius.y/radius.x))
		canvas.draw_circle(Vector2.ZERO,radius.x,tint)
	else:
		canvas.draw_set_transform(center)
		canvas.draw_colored_polygon(patch,tint)
	canvas.draw_set_transform(Vector2.ZERO)

func near_wall(canvas: Node2D, wall: Partition, key: String, player_x: float, cover: Callable) -> void:
	var hinge := wall.face_point(wall.hinge)
	var jamb := wall.face_point(wall.jamb)
	var end := wall.face_point(wall.cut)
	var cap := Partition.half_extent(wall.cut)
	var post := Partition.half_extent(wall.jamb)
	var lo := minf(wall.jamb.x-post,wall.cut.x-cap)
	var hi := maxf(wall.jamb.x+post,wall.cut.x+cap)
	var opacity := Partition.cover_alpha(lo,hi,player_x,cover)
	var gap := maxf(lo-player_x,player_x-hi)
	opacity = minf(opacity,lerpf(0.04,1.0,smoothstep(0,24,gap)))
	var surface := wall.visible_face()
	var paint: Color = plan.by_id[key].door_color
	var cap_base := wall.cut.y-DOOR*Partition.scale_at(wall.cut)
	var cut_left := wall.cut.x-cap
	var cut_right := wall.cut.x+cap
	for strip in [[DOOR,107,Color("#252f3c")],[107,110,INK],[110,216,Color("#1b252e")]]:
		patch(canvas,hinge,end,0,1,strip[0],strip[1],strip[2])
	for strip in [[0,8,INK],[8,37,surface.lower],[37,41,paint],[41,DOOR,surface.upper]]:
		patch(canvas,jamb,end,0,1,strip[0],strip[1],Color(strip[2],opacity))
	if surface.skin:
		skin(canvas,jamb,end,0,DOOR,surface.skin,surface.region,Color(1,1,1,opacity*0.32))
		skin(canvas,hinge,end,DOOR,107,surface.skin,surface.region,Color(1,1,1,0.23))
		if surface.cladding.has_area():
			var mid := hinge.lerp(end,0.5)
			for pair in [[hinge,mid],[mid,end]]:
				skin(canvas,pair[0],pair[1],107,182,surface.skin,surface.cladding,Color.WHITE)
	# The stop is on the visible face, not a cross-section through the
	# entire wall. Its outer edge and the head meet at the same corner.
	var stop := wall.surface_at(CASING_Z,0)
	var steel := paint.lerp(Color("#d0c7ab"),0.38)
	patch(canvas,jamb,stop,0,1,0,DOOR,Color("#293339",opacity))
	patch(canvas,jamb,stop,0.22,0.85,0,DOOR,Color(steel,opacity))
	patch(canvas,hinge,stop,0,1,DOOR,DOOR+2.7,Color("#293339"))
	patch(canvas,hinge,stop,0,1,DOOR+0.6,DOOR+2.3,steel)
	for fixture in surface.fixtures:
		var tint: Color = fixture.tint
		tint.a *= opacity
		draw_panel(canvas,wall,fixture.texture,fixture.region,fixture.bounds,tint,fixture.thickness)
	var room := plan.destination(key,wall.side>0)
	if room.sign_texture:
		draw_panel(canvas,wall,room.sign_texture,room.sign_region,PLATE,Color.WHITE)
	# The cut face and its two steel edge trims never exchange positions.
	for part in [[0,cap_base,1.0],[cap_base,wall.cut.y,opacity]]:
		var a: float = part[2]
		var y: float = part[0]
		var h: float = part[1]-y
		canvas.draw_rect(Rect2(cut_left,y,2*cap,h),Color("#0f1721",a))
		canvas.draw_rect(Rect2(cut_left+2,y,2*cap-4,h),Color("#1b2835",a))
		canvas.draw_rect(Rect2(cut_left+2,y,1,h),Color("#47525b",a))
		canvas.draw_rect(Rect2(cut_right-4,y,1,h),Color("#2e3b47",a))
