extends "res://side/rooms/room_25d.gd"

# Roof, daylight and dusty air shared by the two retail rooms.
const TRIM := preload("res://side/store_trim.png")
const SKY := preload("res://side/bay_view.png")
const LIGHT := preload("res://side/store_light.gdshader")
const DUST := preload("res://side/store_dust.gdshader")
const INK := Color("#141b27")
const FRAME := Color("#363f48")
const LIP := Color("#bbb298")
const RUST := Color("#a55635")
const TILE := Color("#527171")

var stockroom := false
var lamp_positions: Array[float] = []

func _init(key: String, span: float) -> void:
	super(key,span)
	ceiling_color = FRAME

func material() -> ShaderMaterial:
	var light := ShaderMaterial.new()
	light.shader = LIGHT
	light.set_shader_parameter("marks",TRIM)
	light.set_shader_parameter("stockroom",stockroom)
	light.set_shader_parameter("art_offset",(478 if stockroom else 0)-left)
	return light

func moving_parts(_paint: ShaderMaterial) -> void:
	var air := ShaderMaterial.new()
	air.shader = DUST
	air.set_shader_parameter("art_offset",(478 if stockroom else 0)-left)
	volume_lights(air,[-97,-39],39)

func furnish() -> void:
	for z in [-107,-48,9]:
		block(0,15,z,width,8,11,INK)
		block(0,22,z,width,1,4,FRAME)
	for x in range(12,int(width)-3,48):
		block(x,14,61,4,6,187,INK)
	for y in [31,35]:
		block(0,y,-95,width,2,4,Color("#685046"))
	var lamp_y := 24 if stockroom else 36
	for x in lamp_positions:
		for xx in [x+4,x+41]:
			block(xx,15,-20,1,lamp_y-14,1,INK)
		block(x,lamp_y,-14,46,4,12,INK)
		block(x+1,lamp_y+3,-13,44,2,11,Color("#888480"))
		block(x+3,lamp_y+5,-15,40,1,8,LIP)
