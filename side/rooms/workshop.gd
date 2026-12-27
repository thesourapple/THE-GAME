extends "res://side/rooms/room_25d.gd"

const Store := preload("res://side/store.gd")
const SKYLINE := preload("res://side/bay_view.png")
const TRIM := preload("res://side/bay_trim.png")
const DAYLIGHT := preload("res://side/bay_daylight.gdshader")
const HAZE := preload("res://side/bay_haze.gdshader")
const SLATE := Color("#2c3543")
const IRON := Color("#202735")
const BLACK := Color("#131923")
const STEEL := Color("#505e69")
const SILVER := Color("#93969a")
const PAINT := Color("#b46737")
const GOLD := Color("#db9b51")

var haze := ShaderMaterial.new()
var shutter: MeshInstance3D
var platform: MeshInstance3D

func _init() -> void:
	super("bay",473,167)
	ceiling_front = 66.0
	ceiling_color = IRON
	floor_color = Color("#78777a")
	door_color = Color("#894a36")
	door_trim = Color("#542d2b")
	door_prompt = "Открыть мастерскую"
	sign_texture = Store.TRIM
	sign_region = Rect2(405,190,52,15)
	anchors = {
		"tools":Vector2(46,158),"kit":Vector2(343,130),"bay_exit":Vector2(414,BOTTOM),
		"ladder":Vector2(105,BOTTOM),"deck_left":Vector2(92,112),"deck_right":Vector2(321,112),
		"hood":Vector2(285,69),"pickup":Vector2(140,46),
		"pour":Vector2(181,74),"fit_filter":Vector2(270,75),"fit_battery":Vector2(279,75),
		"release":Vector2(156,131),"chain":Vector2(62,130),"depart":Vector2(214,130)
	}
	front_sprite(TRIM,Rect2(0,88,60,40),Vector2(73,162),1.32,false,Rect2(0,37,64,7),1.0)
	front_sprite(TRIM,Rect2(67,86,51,42),Vector2(351,161),1.35,false,Rect2(-6,40,61,6),1.0)

func material() -> ShaderMaterial:
	var light := ShaderMaterial.new()
	light.shader = DAYLIGHT
	light.set_shader_parameter("surfaces",TRIM)
	light.set_shader_parameter("art_offset",747.0-left)
	return light

func furnish() -> void:
	panel(SKYLINE,Rect2(0,0,600,152),Vector3(239,66,-332),2.0)
	ceiling()
	equipment()

func moving_parts(paint: ShaderMaterial) -> void:
	rolling_door()
	shutter = _stage.finish("RollingDoor",paint)
	lift()
	platform = _stage.finish("Runways",paint)
	haze.shader = HAZE
	haze.set_shader_parameter("art_offset",747.0-left)
	volume_lights(haze,[-99,-51],40)

func back_wall() -> void:
	# Rear wall pierced by a rolling door and a bank of fixed windows.
	block(0,-23,-depth,473,75,8,Color("#505861"))
	block(0,51,-depth,23,120,8,SLATE)
	block(197,51,-depth,25,120,8,STEEL)
	block(390,51,-depth,83,120,8,STEEL)
	block(222,136,-depth,168,35,8,SLATE)
	block(23,51,-depth,174,11,8,IRON)
	for i in range(7,473,20):
		block(i,1,-127,2,39,1,SLATE)
	for y in [29,35,48]:
		block(0,y,-123,473,2,6,IRON)
	block(0,36,-125,473,11,2,PAINT)
	for x in [16,197,390,461]:
		block(x,2,-115,9,168,13,IRON)
		block(x,4,-114,2,165,1,STEEL)
		block(x,140,-112,11,30,4,BLACK)
	for x in [276,332]:
		block(x,53,-122,4,83,7,SLATE)
	block(222,92,-122,168,4,7,SLATE)
	block(222,95,-121,168,1,1,SILVER)
	block(222,135,-120,168,4,8,SILVER)
	# Plants only at the broken glazing. The left shutter must roll freely.
	panel(TRIM,Rect2(201,0,81,39),Vector3(344,75,-117),1.30)
	panel(TRIM,Rect2(201,53,82,29),Vector3(337,128,-112),1.15)
	block(20,51,-111,181,9,14,SLATE)
	block(21,59,-110,180,1,5,SILVER)
	for i in 2:
		panel(TRIM,Rect2(130,i*25,42,22),Vector3(82+i*262,38,-108),1.0)

func side_walls(first: bool,last: bool) -> void:
	if not first:
		_stage.rear_partition(left,height,depth,SLATE)
	var ends := []
	if first:
		ends.append(-5.0)
	if last:
		ends.append(width)
	for x: float in ends:
		block(x,-18,5,5,188,138,Color("#676567"))
		for y in range(34,99,14):
			block(x-0.5,y,4,6,1,137,STEEL)
		block(x-1,95,5,7,8,136,PAINT)
		block(x-1,103,5,7,67,136,SLATE)
		for z in [-98,-49,2]:
			block(x-2,0,z,9,170,6,IRON)
	# The exit is set into a short return projecting from the right wall.
	block(383,18,-7,90,152,117,Color("#606064"))
	block(383,95,-6,90,7,1,PAINT)
	block(383,102,-6,90,68,1,Color("#364452"))
	block(381,18,-4,8,152,124,IRON)
	block(387,46,-3,2,103,3,STEEL)
	for y in [48,52,75]:
		block(389,y,-4,85,2,4,SLATE)
	block(451,24,-2,10,146,6,SLATE)
	# Overhead storage loft and open lower shelf.
	block(372,63,5,101,9,138,IRON)
	block(372,63,6,101,2,3,SILVER)
	# The open crate still has its flaps. A tin and a crushed box are all
	# that survived next to it, at various depths along the same ledge.
	panel(Store.TRIM,Rect2(418,218,39,21),Vector3(393,52.5,0),1.0)
	panel(Store.TRIM,Rect2(377,225,40,14),Vector3(435,56,-9),1.0)
	panel(Store.TRIM,Rect2(479,224,12,15),Vector3(451,55.5,-2),1.0)
	panel(TRIM,Rect2(201,0,81,39),Vector3(441,75,7),0.76)


func rolling_door() -> void:
	# Runs behind the lintel, which masks the stowed slats.
	block(22,60,-129,176,2,3,STEEL)
	for x in [23,80,138,194]:
		block(x,61,-129,3,58,3,SLATE)
	block(23,88,-129,174,4,3,SLATE)
	block(23,91,-128,174,1,2,SILVER)
	block(23,119,-129,174,51,3,Color("#74777a"))
	for y in range(119,169,10):
		block(23,y,-127,174,2,4,SLATE)
		block(23,y+2,-128,174,1,2,SILVER)
	block(23,166,-126,174,4,5,BLACK)
	block(101,147,-124,18,4,4,IRON)

func ceiling() -> void:
	for x in range(11,473,26):
		block(x,2,56,3,5,186,BLACK)
	for z in [-90,-38,12]:
		block(0,4,z,473,10,7,SLATE)
		block(0,12,z+2,473,3,11,BLACK)
		block(0,14,z+2,473,1,10,STEEL)
	for y in [18,23]:
		block(0,y,-66,473,3,3,Color("#935137"))
		for x in range(12,463,65):
			block(x,y-1,-64,4,5,6,IRON)
	for x in [43,333]:
		for xx in [x,x+32]:
			block(xx,9,-37,1.3,24,1,BLACK)
		block(x-4,31,-33,41,4,13,BLACK)
		block(x-3,34,-34,39,2,10,SILVER)
		block(x-3,36,-36,39,1.5,6,Color("#ccc5a5"))
	cable(-3,17,65,10,4)
	cable(62,17,81,15,4)
	cable(298,17,93,8,-9)
	cable(391,17,66,21,-9)

func equipment() -> void:
	# Lift towers sit behind the car and are visible through the gap below.
	for x in [137,293]:
		block(x-4,162,-23,24,8,25,BLACK)
		block(x,19,-27,15,146,15,IRON)
		block(x+2,20,-26,9,141,2,Color("#405369"))
		block(x+1,24,-25,2,133,2,Color("#99adaf"))
		block(x+9,29,-24,3,130,3,SLATE)
		block(x-2,19,-24,19,8,20,SLATE)
		for y in [29,34,132,151,158]:
			block(x+3,y,-24,4,2,2,SILVER)
		for y in [111,117,123]:
			block(x+2,y,-23,9,3,2,PAINT)
	block(137,19,-27,171,7,15,IRON)
	block(137,19,-26,171,1,15,STEEL)
	block(134,25,-24,177,2,19,BLACK)
	# Steel stalk to the pressure release on the playable side of the post.
	for y in [124,136]:
		block(142,y,1,17,4,31,SLATE)
		block(142,y,2,13,1,2,SILVER)
	block(148,121,0,16,20,8,IRON)
	# Pulley beam. The hand chain hangs at x=62, in front of the shutter.
	block(55,11,2,13,27,12,IRON)
	block(58,14,3,3,21,1,STEEL)
	block(58,34,1,8,43,8,SLATE)
	block(58,36,2,1,39,1,SILVER)
	panel(TRIM,Rect2(130,54,30,63),Vector3(452,130,1),0.87)
	panel(Store.TRIM,Rect2(377,225,40,14),Vector3(377,163,4),1.0)
	panel(Store.TRIM,Rect2(458,221,36,18),Vector3(184,161,-12),1.0)
	# Feet and tyres touch the floor either side of the roller door.
	# Leave a clear path through the middle for the pickup.
	var shade := Color("#b3bbc6")
	panel(TRIM,Rect2(149,128,80,64),Vector3(46,BOTTOM-32,-78),1.0,shade)
	panel(TRIM,Rect2(0,130,142,54),Vector3(262,BOTTOM-27,-80),1.0,shade)
	panel(Store.TRIM,Rect2(418,218,39,21),Vector3(359,156,-80),1.32)

func lift() -> void:
	block(83,106,5,247,6,56,SLATE)
	block(83,106,6,247,1,3,SILVER)
	block(83,111,6,247,3,6,IRON)
	for x in [94,114,143,300,322]:
		block(x,107,7,4,6,3,STEEL)
		block(x+1,108,8,2,2,1,SILVER)
	for x in [129,289]:
		block(x,100,-15,26,20,19,IRON)
		block(x+1,101,-14,24,14,10,PAINT)
	for x in [148,247]:
		block(x,104,3,37,2,46,BLACK)
		block(x,104,4,37,1,3,GOLD)
	for x in [84,308]:
		block(x,107,6,21,4,3,PAINT)
