extends RefCounted

# Cutaway room. Local X starts at the left partition, Y increases downwards,
# Z=0 is the walk line. Positive Z brings objects closer to the viewer.
const Metrics := preload("res://side/world_grid.gd")
const Partition := preload("res://side/partition.gd")
const ProjectedBox := preload("res://side/rooms/projected_box.gd")
const BOTTOM := Partition.FLOOR_Y
const BASE_LIGHT := preload("res://side/rooms/room_light.gdshader")

var id: String
var width: float
var height: float
var depth: float
var left := 0.0
var right: float:
	get: return left+width
var floor_color := Color("#827568")
var ceiling_color := Color("#303744")
var wall_color := Color("#53606a")
var return_color := Color("#28333d")
var ceiling_front := 94.0
var light_color := Color("#ffe6c5")
var door_color := Color("#426560")
var door_trim := Color("#284043")
var door_prompt := "Открыть дверь"
# The two rooms sharing an opening can have different wall finishes.
var left_wall := Partition.Face.new()
var right_wall := Partition.Face.new()
var door_skin: Texture2D
var door_region := Rect2()
var sign_texture: Texture2D
var sign_region := Rect2()
var openings: Array[Rect2] = []
var anchors := {}
var boxes: Array[ProjectedBox] = []
var foreground: Array[ForegroundProp] = []

# Projected sprites in front of the walk line use painted dimensions.
# Parallax moves them across the screen, shadows stay on the floor.
class ForegroundProp:
	var texture: Texture2D
	var region: Rect2
	var origin: Vector2
	var parallax: float
	var fade: bool
	var shadow: Rect2
	var scale_by: float

	func bounds(room_x: float, eye_x: float) -> Rect2:
		var x := eye_x+(room_x+origin.x-eye_x)*parallax
		return Rect2(Vector2(x,origin.y),region.size*scale_by)

var _stage

func _init(key: String, span: float, clear_height := 152.0, rear_depth := 128.0) -> void:
	assert(not key.is_empty() and span>0 and clear_height>0 and rear_depth>0)
	id = key
	width = span
	height = clear_height
	depth = rear_depth

func world_x(local_x: float) -> float:
	return left+local_x

func front_box(texture: Texture2D, body: Rect2, back: float, front: float,
		face: Rect2, side: Rect2, top: Rect2) -> void:
	boxes.append(ProjectedBox.new(texture,body,back,front,face,side,top))

func front_sprite(texture: Texture2D, region: Rect2, pos: Vector2, parallax := 1.25,
		fade := true, shadow := Rect2(), scale_by := Metrics.UNIT) -> void:
	var prop := ForegroundProp.new()
	prop.texture = texture
	prop.region = region
	prop.origin = pos
	prop.parallax = parallax
	prop.fade = fade
	prop.shadow = shadow
	prop.scale_by = scale_by
	foreground.append(prop)

func material() -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = BASE_LIGHT
	paint.set_shader_parameter("light_tint",light_color)
	return paint

# The layout owns the room, the viewport owns all meshes. No shared live
# node is kept in a room description after construction.
func build(stage, paint: ShaderMaterial, first: bool, last: bool) -> void:
	_stage = stage
	stage.floor_section(left,right,floor_color,depth)
	block(0,BOTTOM-height-42,ceiling_front,width,42,ceiling_front+depth+2,ceiling_color)
	back_wall()
	side_walls(first,last)
	furnish()
	stage.finish(id,paint)
	moving_parts(paint)
	_stage = null

# Windows and rear doors may open all the way to the floor. Adjacent
# openings must not overlap horizontally.
func back_wall() -> void:
	var top := BOTTOM-height-32.0
	var x := 0.0
	for opening in openings:
		assert(opening.has_area() and opening.position.x>=x and opening.end.x<=width)
		assert(opening.position.y>=top and opening.end.y<=BOTTOM)
		rear_panel(x,top,opening.position.x-x,BOTTOM-top)
		rear_panel(opening.position.x,top,opening.size.x,opening.position.y-top)
		rear_panel(opening.position.x,opening.end.y,opening.size.x,BOTTOM-opening.end.y)
		x = opening.end.x
	rear_panel(x,top,width-x,BOTTOM-top)

func rear_panel(x: float,y: float,w: float,h: float) -> void:
	if w>0 and h>0:
		block(x,y,-depth,w,h,8,wall_color)

func side_walls(first: bool,last: bool) -> void:
	if first:
		block(0,BOTTOM-height-16,0,8,height+16,depth+2,return_color)
	else:
		_stage.rear_partition(left,height,depth,return_color)
	if last:
		block(width-8,BOTTOM-height-16,0,8,height+16,depth+2,return_color)

func furnish() -> void:
	pass

func moving_parts(_paint: ShaderMaterial) -> void:
	pass

func block(x: float,y: float,z: float,w: float,h: float,d: float,ink: Color) -> void:
	_stage.block(world_x(x),y,z,w,h,d,ink)

func panel(texture: Texture2D,region: Rect2,center: Vector3,scale_by := Metrics.UNIT,tint := Color.WHITE) -> void:
	_stage.panel(texture,region,center+Vector3.RIGHT*left,scale_by,tint)

# Fixed shelving, appliances and cabinets. The anchor is the middle of the
# front bottom edge. Both artwork regions use the same native grid.
func cabinet(texture: Texture2D,front: Rect2,side: Rect2,foot: Vector3,body: Color) -> void:
	assert(front.size.y==side.size.y)
	var size := Metrics.size_of(front)
	var reach := Metrics.size_of(side).x
	var center := foot-Vector3.UP*size.y*0.5
	block(foot.x-size.x*0.5,foot.y-size.y,foot.z,size.x,size.y,reach,body)
	panel(texture,front,center+Vector3.BACK*0.05)
	for dir: float in [-1.0,1.0]:
		var pos := center+Vector3.RIGHT*(left+dir*(size.x*0.5+0.05))+Vector3.FORWARD*reach*0.5
		var tint := Color.WHITE if dir<0 else Color("#abb9cb")
		var plate: Sprite3D = _stage.panel(texture,side,pos,Metrics.UNIT,tint)
		plate.rotation.y = dir*PI*0.5

func cable(x: float,y: float,length: float,sag: float,z: float) -> void:
	_stage.cable(world_x(x),y,length,sag,z)

func volume_lights(paint: ShaderMaterial, layers: Array, top: float) -> void:
	for z in layers:
		_stage.face(Vector3(left,-top,z),Vector3(right,-top,z),
				Vector3(right,-BOTTOM,z),Vector3(left,-BOTTOM,z),Color.WHITE)
		_stage.finish(id+"_light_"+str(-z),paint)
