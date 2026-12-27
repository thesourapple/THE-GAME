extends "res://side/store.gd"

const EQUIPMENT := preload("res://side/bay_trim.png")
const SHOP := preload("res://side/shop_detail.png")
const AISLES := [203.0,371.0]

func _init() -> void:
	super("shop",478)
	door_prompt = "Открыть магазин"
	sign_texture = SHOP
	sign_region = Rect2(0,382,112,27)
	floor_color = Color("#95857a")
	anchors = {"can":Vector2(162,152),"gun":Vector2(252,158),"ammo":Vector2(303,157),
			"clerk":Vector2(439,BOTTOM),"shop_exit":Vector2(64,BOTTOM)}
	wall_color = Color("#a58a73")
	# Steel cradle with a pressure gauge and a small fire safety plate.
	right_wall.upper = Color("#465058")
	right_wall.lower = Color("#293c42")
	right_wall.mount(EQUIPMENT,Rect2(136,60,21,16),Rect2(68,37,36,11))
	right_wall.mount(EQUIPMENT,Rect2(136,76,21,34),Rect2(68,14,36,23),2.0)
	openings = [Rect2(86,54,310,80)]
	lamp_positions = [95.0,283.0]
	for i in AISLES.size():
		var u := 175.0*i
		var end := Rect2(u,265,53,92)
		var size := Metrics.size_of(end)
		front_box(SHOP,Rect2(Vector2(AISLES[i]-size.x*0.5,BOTTOM-size.y),size),29,29+113*Metrics.UNIT,
				end,Rect2(u+55,265,113,92),Rect2(350+55*i,265,53,113))

func furnish() -> void:
	super.furnish()
	cable(28,20,102,12,4)
	cable(319,19,149,17,4)
	panel(SKY,Rect2(0,0,600,152),Vector3(227,66,-298),1.38)
	block(0,134,-127.5,width,36,1,TILE)
	block(0,52,-127.5,86,82,1,FRAME)
	block(396,52,-127.5,82,82,1,Color("#836958"))
	block(0,39,-125,478,9,3,RUST)
	block(0,48,-124,478,2,4,LIP)
	block(81,132,-121,322,5,9,TILE)
	block(81,131,-118,322,2,12,LIP)
	for x in [84,145,207,266,331,394]:
		block(x,52,-122,4,81,7,FRAME)
		block(x,53,-121,1,78,1,LIP)
	block(84,74,-121,314,4,7,FRAME)
	block(84,77,-120,313,1,2,LIP)
	panel(SHOP,Rect2(0,0,524,134),Vector3(241.2,92.2,-119))
	block(206,34,-109,9,136,20,INK)
	block(207,57,-108,2,109,1,TILE)
	# The pump canopy is outside, separated from the moving camera.
	block(18,60,-202,268,9,26,Color("#995337"))
	block(18,67,-201,268,4,27,FRAME)
	for x in [68,247]:
		block(x,71,-207,9,118,10,FRAME)
	panel(TRIM,Rect2(42,171,61,34),Vector3(122,67,-114),1.12)
	panel(TRIM,Rect2(152,171,64,31),Vector3(357,63,-115),1.0)
	# Cooler bank, low shelf and bare end-panels. The goods visible
	# through the glass belong to the back wall, not the interaction line.
	cabinet(SHOP,Rect2(0,140,245,106),Rect2(420,140,45,106),Vector3(272.5,BOTTOM,-73),FRAME)
	cabinet(SHOP,Rect2(250,140,100,116),Rect2(355,140,60,116),Vector3(416.5,BOTTOM,-56),FRAME)
	# Ceiling brackets, suspension rods and enamel number panel.
	for x in [372,426]:
		block(x-1,20,-88,3,3,21,FRAME)
		block(x,22,-89,0.8,39,1,FRAME)
		block(x-1,58,-88,3,3,3,INK)
	block(358.5,59.5,-88,81,27,3,FRAME)
	panel(SHOP,Rect2(307,382,135,45),Vector3(399,73,-87.95))
	# Recess the entrance beside the checkout. Its front is at z=0
	# so the highlight and the handle keep their interaction coordinates.
	block(0,8,-4,88,162,128,Color("#675e57"))
	block(0,96,-3,89,74,1,TILE)
	block(0,91,-2,88,5,2,RUST)
	block(0,5,1,11,165,132,INK)
	block(85,7,-1,5,163,127,FRAME)
	block(87,34,0,1,128,1,LIP)
	panel(TRIM,Rect2(0,0,48,91),Vector3(64,121.5,0),1)
	panel(TRIM,Rect2(230,108,79,54),Vector3(25,119,-1),0.36)
	block(88,137,-3,89,31,46,Color("#344248"))
	block(87,135,-2,92,3,49,Color("#a3835c"))
	panel(TRIM,Rect2(52,0,92,72),Vector3(133,132,0),1)
	# A lockbox lies open on the tiles; ammo rests on the second lid.
	panel(TRIM,Rect2(370,0,45,36),Vector3(251,152,0),1)
	panel(TRIM,Rect2(418,27,21,7),Vector3(303,165.5,0),1)
