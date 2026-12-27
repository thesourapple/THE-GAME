extends "res://side/store.gd"

const LANDING := 88.0
const ACCESS := 202.0
const START := 34.0

func _init() -> void:
	super("stock",269)
	stockroom = true
	anchors = {"water":Vector2(73,124),"cache":Vector2(137,126),
			"loft_left":Vector2(START,LANDING),"loft_right":Vector2(ACCESS,LANDING),
			"loft_can":Vector2(79,LANDING-6)}
	floor_color = Color("#757b84")
	wall_color = Color("#55606c")
	return_color = INK
	door_prompt = "Открыть склад"
	sign_texture = TRIM
	sign_region = Rect2(337,190,52,15)
	lamp_positions = [74.0,175.0]

func furnish() -> void:
	super.furnish()
	cable(11,18,114,20,0)
	cable(126,18,80,7,0)
	block(0,109,-126,266,61,3,FRAME)
	block(0,102,-125,266,7,4,Color("#8a6b49"))
	for x in [3,53,170,239]:
		block(x,15,-122,4,153,7,INK)
		block(x,24,-121,1,139,1,FRAME)
	# A high louvred window faces the shadowed side of the building.
	block(61,42,-122,106,53,6,INK)
	block(64,45,-120,100,47,3,Color("#c5e2ea"))
	for x in [97,130]:
		block(x,45,-116,3,47,6,FRAME)
	for y in [53,64,75,86]:
		block(63,y,-114,102,3,9,FRAME)
		block(63,y,-113,102,1,1,Color("#96abc0"))
	block(59,93,-112,110,3,17,INK)
	# Staff notices are within reach, on the wall beside the end of the rack.
	panel(TRIM,Rect2(230,108,79,54),Vector3(194,116,-119),0.74)
	# Back rack and cartons. Blue lift uprights repeat the steelwork
	# visible through the second door.
	for x in [17,112,148]:
		block(x,89,-73,4,81,38,INK)
		block(x,89,-72,2,80,3,Color("#5d7788"))
	for y in [103,139]:
		block(15,y,-71,140,4,41,FRAME)
		block(15,y,-70,140,1,1,Color("#9fa5a2"))
	mezzanine()
	panel(TRIM,Rect2(377,225,40,14),Vector3(86,132,-81),1.0)
	panel(TRIM,Rect2(316,107,107,76),Vector3(209,132,-34),1.0)
	block(48,130,-5,98,4,35,Color("#916749"))
	panel(TRIM,Rect2(370,40,98,47),Vector3(48+49,145.5,0),1)
	panel(TRIM,Rect2(377,225,40,14),Vector3(154,163,-8),1.0)

func mezzanine() -> void:
	# Keep the front edge on the actor plane. Recess the boxes behind it.
	var a := START-12
	var span := ACCESS+12-a
	var beam := Color("#455865")
	var ochre := Color("#bb743a")
	var light := Color("#e8b261")
	block(a,LANDING,-1,span,6,69,FRAME)
	block(a,LANDING,0,span,1,2,LIP)
	block(a,LANDING+1,0,span,4,2,beam)
	block(a,LANDING+5,0,span,1,2,INK)
	for x in [a+3,ACCESS-25]:
		block(x,LANDING+6,-8,6,BOTTOM-LANDING-6,7,INK)
		block(x+1,LANDING+6,-7,3,BOTTOM-LANDING-6,2,beam)
		block(x-2,LANDING+6,-6,10,4,10,FRAME)
		block(x-2,BOTTOM-3,-6,10,3,10,FRAME)
	for x in range(int(a)+5,int(ACCESS),16):
		block(x,LANDING+2,0.4,1.2,1.2,1,INK)
		block(x,LANDING+2,0.6,1,0.5,1,LIP)
	for x in [a,62,103,144,187]:
		block(x,LANDING-25,0,2.4,25,3,ochre)
		block(x,LANDING-24,0.5,0.6,23,1,light)
		block(x-1,LANDING-3,1,4,3,4,FRAME)
	for y in [LANDING-25,LANDING-13]:
		block(a,y,1,168,2,2.5,ochre)
		block(a,y,1.5,168,0.6,2,light)
		for x in [46,82,146,149,167]:
			block(x,y+0.5,1.6,2,1,1,FRAME)
	panel(TRIM,Rect2(418,218,39,21),Vector3(44,LANDING-10.5,-38),1.0)
	for cargo in [[132,0,0],[161,0,1],[155,1,0]]:
		var w := 46*Metrics.UNIT
		var h := 33*Metrics.UNIT
		var y: float = LANDING-(cargo[1]+1)*h
		block(cargo[0]-w/2,y,-32,w,h,21,Color("#896044"))
		panel(preload("res://side/station_apron.png"),Rect2(cargo[2]*48,64,46,33),
				Vector3(cargo[0],y+h/2,-31.8))
	var steel := preload("res://side/station_detail.png")
	# Continue the hand rails above the landing at the same six-unit rung pitch.
	panel(steel,Rect2(110,90,44,154),Vector3(ACCESS,121.2,2))
	panel(steel,Rect2(110,90,44,40),Vector3(ACCESS,63,2))
