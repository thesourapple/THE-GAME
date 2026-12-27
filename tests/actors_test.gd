extends SceneTree

const Figure := preload("res://side/figure.gd")
const Sheet := Figure.Sheet
const Enemies := Figure.Enemies
const Book := Figure.Flipbook
const COLS := 6
const PHASES := [0.5,0.95,0.25,0.02,0.78,0.15]
const PIXELS := 5
var checks := 0
var failures := 0

func _initialize() -> void:
	review.call_deferred()

func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",what)

func check_clips() -> void:
	# Check the actual source pixels even on machines using the dummy driver.
	for name: String in Book.TABLE.data:
		var pic := Image.new()
		var bytes := FileAccess.get_file_as_bytes("res://side/actors/frames/%s.png"%name)
		var result := pic.load_png_from_buffer(bytes)
		check(result==OK,"missing atlas "+name)
		if result!=OK:
			continue
		var bounds := Rect2i(Vector2i.ZERO,pic.get_size())
		var clips: Dictionary = Book.TABLE.data[name]
		for key: String in clips:
			check(not clips[key].is_empty(),"empty animation "+key)
			for cell: Array in clips[key]:
				var rect := Rect2i(cell[0],cell[1],cell[2],cell[3])
				check(rect.has_area() and bounds.encloses(rect),"outside %s: %s"%[name,key])
				if key=="climb" or key.begins_with("pivot") or key=="idle-1":
					# Hands can rise above the crown. Measure the middle of the head.
					var crown := 0
					for y in range(rect.position.y,rect.end.y):
						for dx in range(-3,4):
							if pic.get_pixel(rect.position.x-int(cell[4])+dx,y).a>0.5:
								crown = y-rect.position.y+int(cell[5])
								break
						if crown:
							break
					check(crown in [-51,-50],"height changed during "+key)
	var who := Figure.new()
	who.skin = Book.HERO
	var book := who.book
	check(book.clips.climb.size()==59,"one complete pose per pixel of ascent")
	for facing in [-1,1]:
		who.face = facing
		for end in [0,58]:
			who.ladder_rise = end
			who.ladder_turn = 0.7
			book.hero(who)
			var expected := "pivotLeft" if facing<0 else "pivot"
			check(book.selected==expected+str(int(end==58)),"turn faces approach")
			who.ladder_turn = 0.99
			var cell := book.hero(who)
			check(book.selected=="climb" and book.index==end,"shared landing pose")
			check(cell[3]+cell[5]==0,"feet on the landing")
		who.ladder_turn = 1.0
		for rise in 59:
			who.ladder_rise = rise
			var key := book.hero(who)
			who.clock += 0.53
			check(book.index==rise and book.hero(who)==key,"hold the rung while stopped")
	who.ladder_height = 82
	for rise in range(83):
		who.ladder_rise = rise
		book.hero(who)
		check(book.index<=58 and (rise-book.index)%12==0,"loft hand and foot cycle")
		if rise>58 and rise<82:
			check(book.index<58,"avoid frozen landing frame")
	check(book.index==58,"loft dismount")
	who.free()

func check_outfits() -> void:
	var who := Figure.new()
	var textures := [Book.HERO]
	for profile in Enemies.TYPES:
		who.configure_enemy(profile)
		check(not textures.has(who.skin),"each type has its own art")
		textures.append(who.skin)
		check(who.book.clips.has("strike") and who.book.clips.has("walk"),"enemy supports the common action set")
		who.kind = (profile.id+1)%Enemies.TYPES.size()
		check(who.skin==who.enemy.texture,"loading a different type restores its art")
		who.place(90,170)
		check(who.skin==profile.texture,"new encounter uses the spawn profile")
	who.configure_enemy(Enemies.WALKER,Enemies.LIMPING.texture)
	who.kind = Enemies.RUNNER.id
	check(who.skin==Enemies.LIMPING.texture,"explicit wardrobe override survives loading")
	who.free()
	check(Sheet.cells.size()==Figure.Tile.size(),"one cell per body or gear socket")

# Render the actual gameplay poses. The neutral background is only used here.
func add_pose(stage: Node2D,row: int,col: int) -> void:
	var a := Figure.new()
	stage.add_child(a)
	if row:
		a.configure_enemy(Enemies.TYPES[row-1])
	else:
		a.skin = Book.HERO
		a.backpack = true
	a.place(32+64*col-(9 if col==5 else 0),52+54*row)
	a.ground_shadow = false
	a.face = 1
	a.forward = 1
	a.clock = 2.3+(row*COLS+col)*0.03
	a.weight = 1 if col in [1,2,3] else 0
	a.phase = PHASES[col]
	a.armed = row==0 and col==4
	if row:
		a.windup = [-1,-1,-1,-1,0.28,0.5][col]
	else:
		a.run = 1 if col==3 else 0
		a.low = 1 if col==2 else 0
	a.animate(0,a.position+Vector2(110,-37),-1,-1,0.164 if not row and col==5 else -1)
	check(a.material==null and not a.book.clips.is_empty(),"whole frames, no rotating parts shader")
	check(a.pose.head.is_finite() and a.pose.hip.is_finite(),"valid pose")
	for i in 2:
		var arm: Array = a.pose.arms[i]
		check(arm[0].distance_to(arm[2])<17,"wrist stays in reach")

func check_render(stage: Node2D) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var pic := root.get_texture().get_image()
	var bg := pic.get_pixel(0,0)
	for i in stage.get_child_count():
		var actor = stage.get_child(i)
		var skull: Vector2 = actor.point(actor.pose.head)
		var chest: Vector2 = actor.point(actor.pose.chest)
		for pos: Vector2 in [skull,chest]:
			var pixel := Vector2i(pos*PIXELS)
			check(pic.get_pixelv(pixel)!=bg,"face or coat missing in pose %d"%i)
	if OS.get_cmdline_user_args().has("--capture-actors") and failures==0:
		check(pic.save_png("res://side/source/road-cast.png")==OK,"write pose sheet")

func review() -> void:
	check_outfits()
	check_clips()
	RenderingServer.set_default_clear_color(Color("#818f96"))
	var stage := Node2D.new()
	root.add_child(stage)
	stage.scale = Vector2.ONE*PIXELS
	for row in 4:
		for col in COLS:
			add_pose(stage,row,col)
	if DisplayServer.get_name()!="headless":
		await check_render(stage)
	stage.free()
	print("Actors: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
