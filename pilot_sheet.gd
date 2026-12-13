extends RefCounted

# Rectangles are in the unscaled 1032 x 853 Pilot sheet. Each row keeps
# its own baseline so a lifted foot stays above the ground.
const IDLE := [[39,62],[66,90],[93,117],[120,144]]
const WALK := [[186,212],[215,242],[244,271],[273,300]]
const ROLL := [[314,339],[342,369],[371,399],[400,427]]
const REGIONS := {
	"idle":[152,257,IDLE + [[149,173]]],
	"walk":[152,268,WALK],
	"roll":[20,197,ROLL],
	"unarmed":[20,126,IDLE],
	"unarmed_walk":[20,150,WALK],
	"two_hands":[284,390,IDLE],
	"two_hands_walk":[284,403,WALK],
	"table_flip":[209,327,[[314,340],[343,374],[375,402]]],
	"table_slide":[362,385,[[314,337],[338,359],[360,380],[381,395]]],
	"kick":[20,172,[[440,464],[466,490],[492,517]]],
	"chest":[20,164,[[537,565]]],
	"mimic":[20,124,[[619,643]]],
	"mimic_jump":[126,353,[[617,644]]],
	"tumble":[20,175,[[660,684]]],
	"pit":[20,90,[[701,721],[725,744]]],
	"death":[183,403,[[764,788]]],
	"revive":[183,290,[[804,829]]],
	"item":[183,340,[[737,760]]],
	"select":[365,447,[[421,445]]],
	"draw":[365,568,[[459,483]]],
	"dance":[365,477,[[495,521]]],
	"thumbs_up":[365,523,[[536,560]]],
	"selection":[365,527,[[579,604]]],
	"fly":[272,359,[[439,463],[464,486],[488,511],[513,540]]],
	"descend":[183,304,[[552,573]]],
	"enter":[183,289,[[587,610]]],
	"blank":[483,536,[[337,362]]],
	"ghost":[465,559,[[208,236],[237,261],[262,288],[289,317]]],
	"pet":[766,839,[[577,602]]],
	"pet_respawn":[766,836,[[614,626]]],
	"pit_respawn":[184,284,[[697,718]]],
	"spit_out":[22,165,[[758,813]]],
	"chest_item":[20,125,[[579,605]]],
	"alt_idle":[737,841,IDLE],
	"alt_walk":[737,853,WALK],
	"alt_roll":[605,782,ROLL],
	"alt_unarmed":[605,696,IDLE],
	"alt_unarmed_walk":[605,723,WALK],
	"alt_two_hands":[870,960,IDLE],
	"alt_two_hands_walk":[870,989,WALK]
}

static func read_sheet(image: Image) -> Dictionary:
	if image == null or image.get_size() != Vector2i(1032,853):
		push_warning("Pilot sheet must be 1032 x 853")
		return {}
	image.convert(Image.FORMAT_RGBA8)
	var background := image.get_pixel(0,0)
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x,y)==background:
				image.set_pixel(x,y,Color.TRANSPARENT)
	# Special-effect cells on the sheet have their own matte and separators.
	for area in [Rect2i(22,758,143,55),Rect2i(126,618,227,25)]:
		var matte := image.get_pixel(area.position.x,area.position.y)
		for x in range(area.position.x,area.end.x):
			for y in range(area.position.y,area.end.y):
				var pixel := image.get_pixel(x,y)
				if pixel == matte or (pixel.g > pixel.r and pixel.b > pixel.r and pixel.g > 0.75):
					image.set_pixel(x,y,Color.TRANSPARENT)
	var clips := {}
	for key in REGIONS:
		var region: Array = REGIONS[key]
		var rows := []
		for band in region[2]:
			var frames := []
			if key in ["mimic_jump","spit_out"]:
				var cells := 8 if key=="mimic_jump" else 6
				for i in cells:
					var x := roundi(lerpf(region[0],region[1],float(i)/cells))
					var end := roundi(lerpf(region[0],region[1],float(i+1)/cells))
					var cell := image.get_region(Rect2i(x,band[0],end-x,band[1]-band[0]))
					frames.append(ImageTexture.create_from_image(cell))
			else:
				frames = read_row(image,region[0],region[1],band[0],band[1])
			if frames.is_empty():
				break
			rows.append(frames)
		if rows.size()==region[2].size():
			clips[key] = rows
	for key in ["idle","walk","roll"]:
		if not clips.has(key):
			push_warning("Missing Pilot clip: "+key)
			return {}
	return clips

static func read_row(image: Image, left: int, right: int, top: int, bottom: int) -> Array:
	var row := image.get_region(Rect2i(left,top,right-left,bottom-top))
	var bounds := row.get_used_rect()
	var frames := []
	var start := -1
	for x in range(row.get_width()+1):
		var occupied := false
		if x<row.get_width():
			for y in row.get_height():
				if row.get_pixel(x,y).a>0:
					occupied = true
					break
		if occupied and start<0:
			start = x
		if not occupied and start>=0:
			if x-start>=3:
				var frame := row.get_region(Rect2i(start,bounds.position.y,x-start,bounds.size.y))
				frames.append(ImageTexture.create_from_image(frame))
			start = -1
	return frames
