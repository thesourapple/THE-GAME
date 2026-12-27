extends RefCounted

# The game always uses 384 x 216 world units. RoomStage tracks Pixels.size_changed.
# Set the sampling grid once for the entire world, without resizing the HUD.
const Metrics := preload("res://side/world_grid.gd")
const WORLD := Metrics.WORLD
const DISPLAY := Vector2i(1920,1080)
const DENSE := Metrics.NATIVE

static func legacy_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = FileAccess.get_file_as_string("res://side/source/survivor/texel.gdshader")
	material.shader = shader
	return material

static func apply(frame: SubViewportContainer, dense: bool) -> void:
	var view: SubViewport = frame.get_node("Pixels")
	frame.set_process(not dense)
	if dense:
		view.size = DENSE
		frame.size = Vector2(DENSE)
		frame.scale = Vector2(DISPLAY)/Vector2(DENSE)
	else:
		frame.set("window_size",Vector2i.ZERO)
		frame.call("_process",0.0)

static func texel(dense: bool) -> float:
	return float(WORLD.x)/DENSE.x if dense else 1.0
