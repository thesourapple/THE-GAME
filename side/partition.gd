extends RefCounted

# Vertical plane X = gate in the room camera. Elevation is measured from
# the feet. The floor seam and the centre of the door always meet at z=0.
const FOCAL := 332.0
const HORIZON := 108.0
const FLOOR_Y := 170.0
const FRONT_Y := 206.0
const RISE := FLOOR_Y-HORIZON
const HALF_DEPTH := 10.0
const HALF_WIDTH := 7.0
const LEAF_HALF := 5.0
const HEIGHT := preload("res://side/world_grid.gd").DOOR
const REAR_Z := -FOCAL*HALF_DEPTH/(RISE-HALF_DEPTH)
const JAMB_Z := FOCAL*HALF_DEPTH/(RISE+HALF_DEPTH)
const CUT_Z := FOCAL*(FRONT_Y-FLOOR_Y)/(FRONT_Y-HORIZON)

# Wall art uses a rectangle in the wall's own plane: Z along the wall,
# then height above the floor. A print belongs to just one room.
class Fixture:
	var texture: Texture2D
	var region: Rect2
	var bounds: Rect2
	var thickness: float
	var tint: Color

class Face:
	var skin: Texture2D
	var region := Rect2()
	var cladding := Rect2()
	var upper := Color("#394450")
	var lower := Color("#23323b")
	var fixtures: Array[Fixture] = []

	func mount(atlas: Texture2D, source: Rect2, bounds: Rect2,
			thickness := 0.0, tint := Color.WHITE) -> void:
		assert(atlas and source.has_area() and Rect2(Vector2.ZERO,atlas.get_size()).encloses(source))
		assert(bounds.has_area() and bounds.position.x>=JAMB_Z and bounds.end.x<=CUT_Z)
		assert(bounds.position.y>=0 and bounds.end.y<=HEIGHT and thickness>=0)
		var fixture := Fixture.new()
		fixture.texture = atlas
		fixture.region = source
		fixture.bounds = bounds
		fixture.thickness = thickness
		fixture.tint = tint
		fixtures.append(fixture)

var from_left: Face
var from_right: Face
var center: Vector2
var hinge: Vector2
var jamb: Vector2
var cut: Vector2
var pitch: float
var side: float

func _init(x: float, left: Face, right: Face) -> void:
	from_left = left
	from_right = right
	center = Vector2(x,FLOOR_Y)
	align(x)

func align(eye_x: float) -> void:
	pitch = (center.x-eye_x)/RISE
	hinge = floor_point(FLOOR_Y-HALF_DEPTH)
	jamb = floor_point(FLOOR_Y+HALF_DEPTH)
	cut = floor_point(FRONT_Y)
	# A wall has two side faces and a cut end. When looking straight down
	# its thickness only the end is visible, there is no orientation flip.
	side = clampf(eye_x-center.x,-HALF_WIDTH,HALF_WIDTH)

func floor_point(y: float) -> Vector2:
	return Vector2(center.x+pitch*(y-FLOOR_Y),y)

static func scale_at(point: Vector2) -> float:
	return (point.y-HORIZON)/RISE

static func half_extent(point: Vector2) -> float:
	return HALF_WIDTH*scale_at(point)

func face_point(point: Vector2) -> Vector2:
	return point+Vector2.RIGHT*(side*scale_at(point))

func visible_face() -> Face:
	return from_left if side<0 else from_right

# The camera sees the cut end alone between the two surfaces.
# Collapse the projected side to exactly zero width there.
func surface_at(z: float, elevation: float, offset := 0.0) -> Vector2:
	var scale_by := FOCAL/(FOCAL-z)
	var x := center.x+side+(pitch*RISE+side)*(scale_by-1.0)
	return Vector2(x+signf(side)*offset*scale_by,HORIZON+(RISE-elevation)*scale_by)

func panel_corners(bounds: Rect2, offset := 0.0) -> PackedVector2Array:
	var left := bounds.position.x if side<=0 else bounds.end.x
	var right := bounds.end.x if side<=0 else bounds.position.x
	return PackedVector2Array([surface_at(left,bounds.end.y,offset),surface_at(right,bounds.end.y,offset),
			surface_at(right,bounds.position.y,offset),surface_at(left,bounds.position.y,offset)])

func leaf_tip(progress: float) -> Vector2:
	var angle := smoothstep(0.0,1.0,progress)*PI*0.5
	var toe := hinge.lerp(jamb,cos(angle))
	return toe-Vector2.RIGHT*37.0*sin(angle)*scale_at(toe)

# Project the side of the door visible to the camera. Its handle sits
# on the face rather than halfway inside the frame. At a right angle
# the lateral offset vanishes and the open door lies along the back.
func leaf_offset(tip: Vector2) -> float:
	var reach := tip.y-hinge.y
	if reach<0.001:
		return 0.0
	var half := LEAF_HALF*reach/(jamb.y-hinge.y)
	return clampf((hinge.x-tip.x)*RISE/reach,-half,half)

static func floor_lock(left: float, right: float, eye_x: float) -> float:
	# Paint the ground from a fixed viewpoint in this room. The correction
	# becomes zero on the walk line, including under both feet.
	return ((left+right)*0.5-eye_x)/FOCAL

static func textured_quad(canvas: Node2D, corners: PackedVector2Array, source: Rect2, tint: Color, atlas: Texture2D) -> void:
	var a := source.position/atlas.get_size()
	var b := source.end/atlas.get_size()
	var uv := PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)])
	canvas.draw_polygon(corners,PackedColorArray([tint]),uv,atlas)

static func cover_alpha(left: float, right: float, player_x: float, cover: Callable) -> float:
	if cover.is_valid():
		return cover.call(left,right,true)
	return lerpf(0.19,1.0,smoothstep(0,25,maxf(left-player_x,player_x-right)))
