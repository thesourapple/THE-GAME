extends RefCounted

# A cycle in ticks at 60 Hz. Raise the collar first; the cap and cuffs lag.
# Let the exhale last a little longer and rest before the next inhale.
const CYCLE := [
	["pack",24,0,0,0], ["pack",14,0,0,1], ["pack",20,0,0,2],
	["pack",14,0,0,3], ["pack",28,0,0,4], ["pack",19,0,0,3],
	["pack",25,0,0,2], ["pack",20,0,0,1], ["pack",28,0,0,0]]
const POSES := ["arrival","pack","carry"]
const SIDE := 112
const COUNT := 5
var sheet: ImageTexture
var period := 0

func _init(source: Image, names: Array, columns: int) -> void:
	for key in CYCLE: period += key[1]
	# Bake whole frames once from the player's current pixel art. During
	# playback only the atlas rectangle changes. Keep the belt and legs fixed.
	var atlas := Image.create(SIDE*COUNT,SIDE*POSES.size(),false,source.get_format())
	for row in POSES.size():
		var id := names.find(POSES[row])
		assert(id>=0)
		var origin := Vector2i(id%columns,floori(float(id)/columns))*SIDE
		for stage in COUNT:
			var dest := Vector2i(stage,row)*SIDE
			atlas.blit_rect(source,Rect2i(origin,Vector2i.ONE*SIDE),dest)
			if stage==0: continue
			# Spend one row at the neck, a second in the folds of the jacket.
			var collar := 2 if stage>=3 else 1
			var cap := 1 if stage>=2 else 0
			for y in range(16,62):
				var rise := cap if y<35-collar else collar
				if y>=48: rise = 1
				if y>=54 and stage<4: rise = 0
				if y>=59: rise = 0
				if rise>0:
					atlas.blit_rect(source,Rect2i(origin+Vector2i(0,y+rise),Vector2i(SIDE,1)),dest+Vector2i(0,y))
			if stage==4:
				# The front seam opens by one texel at full inspiration.
				var chest := Rect2i(dest+Vector2i(45,39),Vector2i(17,10))
				atlas.blit_rect(atlas.get_region(chest),Rect2i(Vector2i.ZERO,chest.size),chest.position+Vector2i.RIGHT)
	sheet = ImageTexture.create_from_image(atlas)

func stage_at(ticks: int) -> int:
	var phase := posmod(ticks,period)
	for key in CYCLE:
		phase -= key[1]
		if phase<0: return key[4]
	return 0

func show_pose(sprite: Sprite2D, pose: String, stage: int) -> void:
	sprite.texture = sheet
	sprite.region_rect = Rect2(Vector2(stage,POSES.find(pose))*SIDE,Vector2.ONE*SIDE)
