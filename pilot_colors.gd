extends RefCounted

# The Pilot shares dark brown between hair and facial features.
# Only recolor connected hair, keeping isolated eyes and mouths intact.
const HAIR := {0x4e0400:Color("#2b1c23"),0x721100:Color("#613329"),0xe14b31:Color("#ae6040")}
const CLOTH := {0x817e52:Color("#8ca64d"),0x111113:Color("#3d6139"),0x394f78:Color("#52648b")}
const GUN := {
	0x171d2a:Color("#100f19"), 0x34394a:Color("#252231"),
	0x50586b:Color("#292938"), 0x8798a5:Color("#454758"),
	0xcbd7d4:Color("#808697"), 0x53312c:Color("#35212a"),
	0x9a744d:Color("#6c4433"), 0xc59e60:Color("#c28d49")
}

static func dark_sidearm(texture: Texture2D) -> Texture2D:
	var pixels := texture.get_image()
	for y in pixels.get_height():
		for x in pixels.get_width():
			var pixel := pixels.get_pixel(x,y)
			var rgb := pixel.to_rgba32() >> 8
			if pixel.a>0 and rgb in GUN:
				pixels.set_pixel(x,y,GUN[rgb])
	return ImageTexture.create_from_image(pixels)

static func recolor(texture: Texture2D, action: String, row: int) -> Texture2D:
	var image := texture.get_image()
	var hair := {}
	var front := (action=="idle" and row<2) or (action=="walk" and row==0)
	var profile := (action=="idle" and row==2) or (action=="walk" and row==1)
	# Reuse the original lapels. The lit panels at the edges belong to sleeves.
	var mid := floori(image.get_width()/2.0)
	for y in image.get_height():
		for x in image.get_width():
			var pixel := image.get_pixel(x,y)
			if pixel.a == 0:
				continue
			var rgb := pixel.to_rgba32() >> 8
			if rgb in CLOTH:
				var color: Color = CLOTH[rgb]
				if rgb==0x817e52 and (front and abs(x-mid)<=1 or profile and x-mid in [2,3]):
					color = Color("#e5d6aa")
				elif rgb==0x111113 and y+1<image.get_height():
					var below := image.get_pixel(x,y+1)
					if below.a==0 or (below.to_rgba32() >> 8) in [0x394f78,0x00102d]:
						color = Color("#23352c")
				image.set_pixel(x,y,color)
			elif rgb==0 and action=="roll":
				# Some tucked frames use solid black for the underside of the coat.
				image.set_pixel(x,y,Color("#23352c"))
			elif rgb in HAIR:
				hair[Vector2i(x,y)] = rgb
	while not hair.is_empty():
		var start: Vector2i = hair.keys()[0]
		var group := {start:hair[start]}
		var pending: Array[Vector2i] = [start]
		hair.erase(start)
		while not pending.is_empty():
			var point := pending.pop_back() as Vector2i
			for step in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				var next: Vector2i = point + step
				if hair.has(next):
					group[next] = hair[next]
					hair.erase(next)
					pending.append(next)
		if group.size() > 6 or group.values().has(0xe14b31) or group.values().has(0x721100):
			for point in group:
				image.set_pixelv(point,HAIR[group[point]])
	return ImageTexture.create_from_image(image)
