extends RefCounted

# All outfits share the same 12 pose sockets. Accessories and expressions
# are kept on a companion strip, outside the saved outfit and combat state.
const GEAR := preload("res://side/field_gear.png")
const TRAVELER := preload("res://side/survivor.png")
const FLAT := preload("res://side/actors/flat_pixels.tres")
const SIZE := 40
const EXTRAS := 12
static var corners := PackedVector2Array([Vector2.ZERO,Vector2(SIZE,0),Vector2(SIZE,SIZE),Vector2(0,SIZE)])
static var cells := uv_cells()

static func uv_cells() -> Array[PackedVector2Array]:
	var tiles: Array[PackedVector2Array] = []
	for strip: Texture2D in [TRAVELER,GEAR]:
		for i in int(strip.get_width()/float(SIZE)):
			var uv := PackedVector2Array()
			for corner in corners:
				uv.append((Vector2(i*SIZE,0)+corner)/strip.get_size())
			tiles.append(uv)
	return tiles

static func paint(canvas: Node2D, skin: Texture2D, tile: int, at: Vector2, angle: float, scale_by: Vector2, pivot: Vector2, tint: Color) -> void:
	var basis := Transform2D(angle,scale_by,0,at)
	basis.origin -= basis.basis_xform(pivot)
	canvas.draw_primitive(basis*corners,PackedColorArray([tint]),cells[tile],GEAR if tile>=EXTRAS else skin)

# Hold the profile steady while breathing. Stronger rotations (looking up,
# falling, rolling) follow the live skeleton, including its direction of impact.
static func profile_angle(tilt: float, rest: float) -> float:
	var offset := wrapf(tilt-rest,-PI,PI)
	return offset*smoothstep(0.15,0.48,absf(offset))+rest*smoothstep(0.75,1.4,absf(offset))
