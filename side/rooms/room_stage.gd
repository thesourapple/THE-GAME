extends SubViewport

# A room layout can be rendered independently of the highway, inventory,
# NPCs and workshop. One camera drives all the connected rooms.
const Passages := preload("res://side/rooms/passages.gd")
const Layout := preload("res://side/rooms/layout.gd")
const Partition := preload("res://side/partition.gd")
const FOCAL := Partition.FOCAL
const BOTTOM := Partition.FLOOR_Y
const BLACK := Color("#131923")
var plan := Layout.new()
var eye := Camera3D.new()
var paints := {}
var passages: Passages
var _mesh := SurfaceTool.new()

func _ready() -> void:
	passages = Passages.new(plan)
	var world := get_parent().get_viewport()
	size = world.size
	world.size_changed.connect(match_canvas)
	own_world_3d = true
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	msaa_3d = Viewport.MSAA_DISABLED
	eye.fov = rad_to_deg(2.0*atan(108.0/FOCAL))
	eye.near = 20.0
	eye.far = 800.0
	eye.environment = Environment.new()
	eye.environment.background_mode = Environment.BG_COLOR
	eye.environment.background_color = BLACK
	add_child(eye)
	eye.current = true
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	_mesh.set_uv2(Vector2.ZERO)
	for room in plan.rooms:
		var paint := room.material()
		paints[room.id] = paint
		paint.set_shader_parameter("room_span",Vector2(room.left,room.right))
		room.build(self,paint,room==plan.rooms.front(),room==plan.rooms.back())
	if DisplayServer.get_name()!="headless":
		align_camera(plan.width*0.5)

func align_camera(eye_x: float) -> void:
	eye.position = Vector3(eye_x,-Partition.HORIZON,FOCAL)
	passages.align(eye.position.x)
	for room in plan.rooms:
		paints[room.id].set_shader_parameter("floor_lock",Partition.floor_lock(room.left,room.right,eye_x))
	render_target_update_mode = SubViewport.UPDATE_ONCE

func draw_back(canvas: Node2D, cam: float, active := "", props := Callable()) -> void:
	if not is_equal_approx(eye.position.x,cam+192):
		align_camera(cam+192)
	canvas.draw_texture_rect(get_texture(),Rect2(cam,0,384,216),false)
	if props.is_valid():
		props.call()
	passages.draw_back(canvas,cam,active)

func draw_front(canvas: Node2D, cam: float, x: float, cover := Callable()) -> void:
	for room in plan.rooms:
		for fixture in room.boxes:
			fixture.draw(canvas,room.left,cam,x,cover)
		for prop in room.foreground:
			var box: Rect2 = prop.bounds(room.left,cam+192)
			if box.end.x<cam or box.position.x>cam+384 or box.position.x<room.left:
				continue
			var alpha := Partition.cover_alpha(box.position.x,box.end.x,x,cover) if prop.fade else 1.0
			if prop.shadow.has_area():
				canvas.draw_rect(Rect2(box.position+prop.shadow.position,prop.shadow.size),Color("#0a101b80"))
			canvas.draw_texture_rect_region(prop.texture,box,prop.region,Color(1,1,1,alpha))
	passages.draw_front(canvas,cam,x,cover)

func match_canvas() -> void:
	size = get_parent().get_viewport().size
	render_target_update_mode = SubViewport.UPDATE_ONCE

func finish(label: String, paint: ShaderMaterial) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	obj.name = label
	obj.mesh = _mesh.commit()
	obj.material_override = paint
	add_child(obj)
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	_mesh.set_uv2(Vector2.ZERO)
	return obj

func face(a: Vector3,b: Vector3,c: Vector3,d: Vector3,ink: Color) -> void:
	_mesh.set_color(ink)
	for point: Vector3 in [a,b,c,a,c,d]:
		_mesh.add_vertex(point)

func block(x: float,y: float,z: float,w: float,h: float,depth: float,ink: Color) -> void:
	# z gives the front surface. The camera stays on its positive side.
	var a := Vector3(x,-y,z)
	var b := a+Vector3.RIGHT*w
	var d := a+Vector3.DOWN*h
	var c := b+Vector3.DOWN*h
	var far := Vector3.FORWARD*depth
	face(a,b,c,d,ink)
	face(a,d,d+far,a+far,ink*Color(1.22,1.17,1.08))
	face(b,b+far,c+far,c,ink*Color(0.62,0.67,0.74))
	face(a,a+far,b+far,b,ink*Color(1.28,1.23,1.14))
	face(d,c,c+far,d+far,ink*Color(0.47,0.51,0.58))

func panel(texture: Texture2D,source: Rect2,center: Vector3,scale_by: float,tint := Color.WHITE) -> Sprite3D:
	var plate := Sprite3D.new()
	plate.texture = texture
	plate.modulate = tint
	plate.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	plate.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	plate.region_enabled = true
	plate.region_rect = source
	plate.pixel_size = scale_by
	plate.position = Vector3(center.x,-center.y,center.z)
	add_child(plate)
	return plate

func cable(x: float,y: float,length: float,sag: float,z: float) -> void:
	var a := Vector3(x,-y,z)
	for i in range(1,17):
		var f := float(i)/16.0
		var b := Vector3(x+f*length,-y-4.0*f*(1.0-f)*sag,z)
		face(a,b,b+Vector3.DOWN*1.5,a+Vector3.DOWN*1.5,BLACK)
		a = b

# Draw a rectangular slab with the same edge X at every depth. UV2 is
# used solely for stabilising the painted floor under the walking lane.
func floor_section(left: float, right: float, ink: Color, depth: float) -> void:
	_mesh.set_uv2(Vector2.RIGHT)
	face(Vector3(left,-BOTTOM,-depth-4),Vector3(right,-BOTTOM,-depth-4),
			Vector3(right,-BOTTOM,136),Vector3(left,-BOTTOM,136),ink*Color(1.28,1.23,1.14))
	_mesh.set_uv2(Vector2.ZERO)

func rear_partition(x: float, height: float, depth: float, ink: Color) -> void:
	# A rectangular pier ends at the hinge. The two visible faces meet
	# the projected door frame at the same world-space corners.
	var rear := maxf(-depth,Partition.REAR_Z)
	block(x-Partition.HALF_WIDTH,BOTTOM-height-16,rear,Partition.HALF_WIDTH*2,
			height+16,depth+4+rear,ink)
