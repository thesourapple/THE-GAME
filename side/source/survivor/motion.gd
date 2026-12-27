extends "res://side/source/survivor/preview.gd"

const Sheet := preload("res://side/source/survivor/exposure.gd")
const A := Sheet.Action
const Trajectory := preload("res://side/source/survivor/trajectory.gd")
var path_curve: Trajectory
var body_anchor := Vector2.ZERO
const Roadside := preload("res://side/roadside.gd")
const STEP := Grid.Metrics.UNIT
var art: ImageTexture
var cells: Dictionary
var road: Sprite2D
var details: Node2D
var mark: Vector2
var beat := 0
var tick := 0
var fraction := 0.0
var action := 0
var stopped := false
var repeat := false
var clip: Array
var length_ticks := 0
var medicine := false
var grip := Vector2.ZERO
var quiet := false

func start() -> void:
	var raw := Image.load_from_file(ProjectSettings.globalize_path(BASE+"Motion.png"))
	cells = JSON.parse_string(FileAccess.get_file_as_string(BASE+"Motion.json"))
	if raw == null or raw.get_size() != Vector2i(896,560):
		push_error("Check Motion.png and Motion.json")
		quit(1)
		return
	art = ImageTexture.create_from_image(raw)
	await super.start()
	if not ready_to_play: return
	root.title = "Обочина   /   Движения"
	if OS.get_cmdline_user_args().has("--locations"):
		ready_to_play = false
		quiet = true
		await location_review()
		await finish_review(level,g)
	elif OS.get_cmdline_user_args().has("--inspect"):
		stopped = true
		await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		image.resize(960,540,Image.INTERPOLATE_NEAREST)
		image.save_png("res://.godot/motion-ui.png")
		press(KEY_SPACE)
		# Exercise live scene changes and cues as well as frame-by-frame seeking.
		for i in Sheet.CLIPS.size():
			var count := length_ticks
			for n in count:
				advance(1.0/60.0)
			verify(action==(i+1)%Sheet.CLIPS.size(),"live transition")
		ready_to_play = false
		print("Playback ", "FAIL" if failed else "PASS")
		await finish_review(level,g)
	elif OS.get_cmdline_user_args().has("--reel"):
		ready_to_play = false
		quiet = true
		await export_reel()
		await finish_review(level,g)

func motion_cell(label: String) -> Rect2:
	var n: int = cells.frames.find(label)
	assert(n>=0,label)
	return Rect2(n%8*112, floori(n/8.0)*112,112,112)

func enter(number: int) -> void:
	action = posmod(number,Sheet.CLIPS.size())
	clip = Sheet.CLIPS[action]
	length_ticks = Sheet.length(clip)
	path_curve = Trajectory.new(clip,action==A.LADDER)
	super.enter([0,1,1,2,2,1,2,3,1][action])
	if not road:
		road = new_sprite()
		road.texture = art
		road.region_rect = motion_cell("road0")
		road.scale = Vector2.ONE*STEP
		details = Node2D.new()
		g.add_child(details)
		details.z_index = 1
		g.move_child(details,g.effects.get_index())
		details.draw.connect(props)
	pack_item.hide()
	bar_item.hide()
	road.visible = action == A.PRY
	g.climbing = action == A.LADDER
	gear.has_pack = true
	g.hero.backpack = true
	mark = Vector2(1410,g.FLOOR_Y)
	var pan := 27.0
	match action:
		A.IDLE:
			mark.x = 1432
			pan = 0
		A.PRY:
			mark.x = Roadside.OUTSIDE.knife.x - 7
			road.position = mark + Vector2(7,2) - Vector2(56,104)*STEP
			pan = -3
		A.DOOR:
			mark.x = g.GATES.stock
			g.station.reset()
			g.station.visit(mark.x-18)
			pan = -51
		A.PICK:
			mark.x = (g.GATES.stock+g.GATES.bay)*0.5
			pan = 4
		A.TRAVEL:
			mark.x = 1201
			pan = clip[-1][2]*0.5
		A.LADDER:
			mark.x = g.LADDER
			pan = 0
		A.STRIKE:
			mark = g.hero.position
			pan = 14
	g.camera = roundf(mark.x+pan-192)
	details.position = mark
	beat = -1
	fraction = 0.0
	medicine = false
	seek(0,false)

func seek(value: int, audible: bool) -> void:
	tick = clampi(value,0,length_ticks-1)
	var n := Sheet.locate(clip,tick)
	var changed := n!=beat
	beat = n
	var pose: Array = clip[n]
	var name_key: String = pose[0]
	var delta_pos := path_curve.sample(n,tick)
	if changed:
		var standard: bool = name_key in meta.frames
		body.texture = texture if standard else art
		body.region_rect = cell(name_key) if standard else motion_cell(name_key)
		if action==A.IDLE: breathing.show_pose(body,name_key,pose[4])
		body_anchor = Vector2(42 if standard else 56,104)*STEP
		body.flip_h = name_key=="roll3"
		last_frame = name_key
		if audible and not quiet: cue()
	g.hero.position = mark+delta_pos
	body.position = g.hero.position-body_anchor
	gear.rebar = (action==A.PRY and beat>=6) or action==A.STRIKE
	if action==A.PICK and (beat>=5)!=medicine:
		medicine = beat>=5
		g.pack = g.Pack.new()
		if medicine: g.pack.add("kit")
	if action==A.DOOR:
		var hinge_age := tick-Sheet.start(clip,3)
		g.door_open.stock = hinge_age>=0
		g.hinges.stock = clampf(hinge_age/20.0,0,1)
		g.passed.stock = delta_pos.x>10
		if delta_pos.x<=0: g.station.explored.erase("stock")
	if action==A.STRIKE:
		g.clerk.self_modulate = Color(1.9,0.65,0.45) if beat==4 else Color.WHITE
		var impact := tick-Sheet.start(clip,4)
		g.clerk.position.x = mark.x+33+6.6*smoothstep(1,8,impact)-1.6*smoothstep(9,21,impact)
	g.age = tick/60.0
	g.redraw_stage()
	details.queue_redraw()
	overlay.queue_redraw()

func cue() -> void:
	if action==A.PRY:
		if beat in [2,4]: g.sound("click",-8)
		if beat==6: g.sound("strike",-6)
		if beat==9: g.sound("loaded",-9)
	if action==A.ROLL and beat==2: g.sound("roll")
	if action==A.PICK and beat==5: g.sound("loaded",-9)
	if action==A.DOOR and beat==3: g.sound("click")
	if last_frame in ["walk0","walk2","run1","run3","rung2","rung0","crawl0","crawl2"]:
		g.sound("step2" if last_frame.ends_with("0") else "step",-13)
	if action==A.STRIKE and beat==4: g.sound("swish")

func bar(start_pos: Vector2, end_pos: Vector2, hand: Vector2, held: bool) -> void:
	var axis := (end_pos-start_pos).normalized()
	var normal := Vector2(axis.y,-axis.x)
	var span := start_pos.distance_to(end_pos)
	var pocket := (hand-start_pos).dot(axis)
	# Short stepped highlights let the ridges read as steel. Leave the knuckles visible.
	for layer in 3:
		for i in ceili(span/STEP):
			var at := i*STEP
			if held and absf(at-pocket)<2.1: continue
			var p := (start_pos+axis*at).snapped(Vector2.ONE*STEP)
			var tape := at>span-5
			if layer==0:
				details.draw_rect(Rect2(p-Vector2(1.2,1.2),Vector2(2.4,2.4)),Color("#211d25"))
			elif layer==1:
				var color := Color("#bb683c") if i%4 else Color("#824432")
				if tape: color = Color("#413e49")
				details.draw_rect(Rect2(p-Vector2(0.6,0.6),Vector2(1.2,1.2)),color)
			else:
				var light := Color("#f4ba7a") if i%4 else Color("#b5744c")
				details.draw_rect(Rect2(p+normal*0.54-Vector2(0.3,0.3),Vector2(0.6,0.6)),Color("#908e89") if tape else light)

func props() -> void:
	var offset: Vector2 = g.hero.position-mark
	if action==A.PRY:
		var root_pos := Vector2(7,-1)
		var age := tick-Sheet.start(clip,6)
		if beat<=5:
			grip = Vector2(6,-20)
			if beat>=2:
				grip = offset+(Vector2(2.4,-13.2) if beat in [2,4] else Vector2(6,-19.8))
			var tip := root_pos+root_pos.direction_to(grip)*(25 if beat in [3,5] else 23)
			bar(root_pos,tip,grip,beat>=2)
		elif beat<9:
			grip = offset+[Vector2(4,-36.5),Vector2(10.2,-27),Vector2(-4.6,-44)][beat-6]
			# The loose end lags behind the hands, swings past rest, then settles.
			var angle := 1.26-0.73*smoothstep(0,7,age)+0.33*smoothstep(7,17,age)
			angle += 1.04*smoothstep(-4,5,tick-Sheet.start(clip,8))
			var d := Vector2.from_angle(angle)
			bar(grip+d*19,grip-d*5,grip,true)
		if age>=0 and age<24:
			var f := (age+2)/26.0
			for i in 10:
				var v := Vector2((i-4.5)*4*f,-(17+i%3*13)*f+42*f*f)
				if v.y>1: continue
				var size := 0.6*(1+i%3)
				details.draw_rect(Rect2(root_pos+v.snapped(Vector2.ONE*STEP),Vector2(size,size)),Color("#bca98b") if i%2 else Color("#617177"))
	elif action==A.ROLL:
		# Shoe scuffs: short ballistic paths, ending after the weight has shifted.
		for contact in [3,8]:
			var age := tick-Sheet.start(clip,contact)
			if age<0 or age>14: continue
			var foot: float = 7 if contact==3 else 49
			for i in 5:
				var t := float(age-i%3)/(9+i)
				if t<0 or t>=1: continue
				var pos := Vector2(foot+i-(6+i*1.6)*t, -4*t*(1-t)*(1.2+i%3))
				var tint := Color("#b59772") if i%2 else Color("#797569")
				details.draw_rect(Rect2(pos.snapped(Vector2.ONE*STEP),Vector2.ONE*STEP*(1+i%2)),tint)
	elif action==A.PICK:
		if beat<7:
			var p := Vector2(12,-4.2)
			if beat==5: p = offset+Vector2(5.4,-15.6)
			if beat==6: p = offset+Vector2(11.4,-27.0)
			p = p.snapped(Vector2.ONE*STEP)
			details.draw_rect(Rect2(p,Vector2(8.4,4.2)),Color("#522d2c"))
			details.draw_rect(Rect2(p,Vector2(8.4,3.6)),Color("#bf5940"))
			details.draw_rect(Rect2(p+Vector2(3.6,0),Vector2(1.2,3.6)),PAPER)
			details.draw_rect(Rect2(p+Vector2(2.4,1.2),Vector2(3.6,1.2)),PAPER)


func command(key: int) -> void:
	match key:
		KEY_ESCAPE: quit()
		KEY_RIGHT,KEY_TAB: enter(action+1)
		KEY_LEFT: enter(action-1)
		KEY_H: overlay.visible = not overlay.visible
		KEY_SPACE: stopped = not stopped
		KEY_L: repeat = not repeat
		KEY_F,KEY_R:
			stopped = false
			enter(action)
			seek(maxi(0,clip[0][1]-4),true)
		KEY_COMMA,KEY_PERIOD:
			stopped = true
			seek(Sheet.start(clip,posmod(beat+(1 if key==KEY_PERIOD else -1),clip.size())),false)
		KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9:
			enter(key-KEY_1)
	overlay.queue_redraw()

func advance(dt: float) -> void:
	if stopped: return
	fraction += dt*60
	var frames := floori(fraction)
	if frames == 0: return
	fraction -= frames
	for n in frames:
		if tick+1>=length_ticks:
			enter(action if repeat else action+1)
		else:
			seek(tick+1,true)

func paint_ui() -> void:
	var ink := Color("#0b151bf2")
	overlay.draw_rect(Rect2(0,0,1920,84),ink)
	caption("%02d   /   %02d" % [action+1,Sheet.CLIPS.size()],Vector2(42,54),GOLD,27)
	caption(Sheet.LABELS[action],Vector2(214,55),PAPER,32)
	caption("1 – 9    Сцена        ←  →    Листать        H    Интерфейс        Esc    Выход",Vector2(1020,52),PAPER,24)
	overlay.draw_rect(Rect2(0,980,1920,100),ink)
	var count := clip.size()
	for i in count:
		var x := 42+1836.0*Sheet.start(clip,i)/length_ticks
		var w: float = 1836.0*clip[i][1]/length_ticks
		overlay.draw_rect(Rect2(x,995,w-3,5),GOLD if i==beat else Color("#6a8b81") if i<beat else Color("#35464b"))
	caption("Пробел    "+("Пуск" if stopped else "Пауза")+"       Shift    Замедлить       ,  .    По кадрам       F    Сначала",Vector2(42,1050),PAPER,26)
	caption("L    "+("Повтор сцены" if repeat else "Все сцены"),Vector2(1320,1050),GOLD if repeat else PAPER,25)
	caption("%02d   /   %02d" % [beat+1,count],Vector2(1740,1050),GOLD,26)

func check_study() -> void:
	quiet = true
	var poses := 0
	var ticks := 0
	for i in Sheet.CLIPS.size():
		press(KEY_1+i)
		verify(action==i and not g.pack.has("knife") and not g.hero.has_knife and g.checkpoints.path=="","start %d"%i)
		if i==A.IDLE:
			verify(length_ticks==breathing.period,"idle period")
		else:
			poses += clip.size()
			ticks += length_ticks
		var previous: Vector2 = g.hero.position
		var max_step := 0.0
		var facing := 0
		for t in length_ticks:
			seek(t,false)
			var movement: Vector2 = g.hero.position-previous
			max_step = maxf(max_step,movement.length())
			verify(g.hero.position.y<=mark.y,"floor")
			verify(body.position.is_equal_approx(g.hero.position-body_anchor),"registration")
			if i==A.IDLE:
				verify(body.texture==breathing.sheet and movement==Vector2.ZERO,"idle feet")
				verify(body.region_rect.position.x==breathing.stage_at(t)*Breath.SIDE,"idle timing")
			if i==A.TRAVEL:
				verify(movement.x>=0,"stride direction")
				if beat>0 and beat<clip.size()-1: verify(movement.x>0,"stride stall")
			if i==A.DOOR and g.hero.position.x>mark.x: verify(g.hinges.stock>=0.88,"clear threshold")
			if i==A.LADDER:
				verify(movement.y<=0,"climb direction")
				if last_frame in ["rung0","rung2"]: verify(g.hero.position.y-53.0>=80.0,"hand above ladder")
			if body.flip_h: facing+=1
			previous = g.hero.position
		verify(facing==(clip[5][1] if i==A.ROLL else 0),"roll orientation")
		verify(max_step<3.2,"motion spike")
		verify(previous.is_equal_approx(mark+path_curve.points[-1]),"landing")
		print("scene ",i," poses ",clip.size()," max step ",snappedf(max_step,0.01))
		for j in clip.size():
			seek(Sheet.start(clip,j),false)
			verify(beat==j and last_frame==clip[j][0] and body.region_rect.size.x==112,"pose %d"%j)
			if i==A.PRY: verify(gear.rebar==(j>=6),"release")
			if i==A.PICK: verify(g.pack.has("kit")==(j>=5),"item contact")
		press(KEY_COMMA)
		verify(stopped and beat==clip.size()-2,"backwards")
		press(KEY_PERIOD)
		verify(beat==clip.size()-1,"forwards")
		press(KEY_F)
		verify(not stopped and beat==0 and tick==clip[0][1]-4 and not g.pack.has("kit"),"repeat")
		seek(length_ticks-1,false)
		advance(1.0/60)
		verify(action==(i+1)%Sheet.CLIPS.size(),"playlist")
	verify(poses==96 and ticks==931,"reel drawing and duration budget")
	press(KEY_L)
	advance(2.5)
	verify(action==A.PRY,"loop")
	print("MOTION ","FAIL" if failed else "PASS")

func location_review() -> void:
	overlay.hide()
	for shot in [["island",A.IDLE,0,1390],["flank",A.IDLE,0,1310],["facade",A.IDLE,0,1516],["door",A.DOOR,28,0],
			["shop",A.DOOR,0,302],["open",A.DOOR,66,0],["ladder",A.LADDER,21,0],["truck",A.LADDER,65,0],
			["pumps",A.IDLE,0,1330],["stock",A.PICK,0,0],["bay",A.LADDER,0,872],["loft",A.PICK,0,612]]:
		enter(shot[1])
		if shot[0] in ["stock","loft"]:
			g.route.add_site("loft_can","can",g.station.anchors.loft_can,"store")
		if shot[0]=="shop":
			mark.x = 302
		if shot[0]=="loft":
			g.loft_route = true
			mark.y = g.landing_y
			details.hide()
		seek(shot[2],false)
		if shot[3]: g.camera = shot[3]-192
		g.redraw_stage()
		await process_frame
		await RenderingServer.frame_post_draw
		var screen := root.get_texture().get_image()
		var cx := 1185 if action==A.DOOR else 960
		var crop := screen.get_region(Rect2i(cx-615,258,1230,690))
		if shot[0]=="truck": crop = screen.get_region(Rect2i(696,108,1224,840))
		if shot[0] in ["stock","bay","pumps","loft","shop"]: crop = screen.get_region(Rect2i(0,0,1920,960))
		verify(crop.save_png("res://.godot/station-"+shot[0]+".png")==OK,"location review")

func export_reel() -> void:
	var path := "res://.godot/movement/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
	overlay.hide()
	var data := []
	for i in Sheet.CLIPS.size():
		enter(i)
		var previous := Vector2.INF
		for j in clip.size():
			# Capture translation between drawings too. Preserve every change of
			# pose and distribute rounding across the entire exposure.
			var duration: int = clip[j][1]
			var samples := 1 if i==A.IDLE else maxi(1,roundi(duration/3.0))
			for k in samples:
				var at := roundi(float(k)*duration/samples)
				var delay := roundi(float(k+1)*duration/samples)-at
				seek(Sheet.start(clip,j)+at,false)
				var stationary: bool = previous.is_equal_approx(g.hero.position)
				if k>0 and stationary and i in [A.TRAVEL,A.LOW,A.LADDER,A.PICK]:
					data[-1][1] += delay
					continue
				previous = g.hero.position
				await process_frame
				await RenderingServer.frame_post_draw
				var screen := root.get_texture().get_image()
				var cx := 960
				if i==A.DOOR: cx += 225
				if i==A.TRAVEL:
					var dx: float = g.hero.position.x-mark.x-clip[-1][2]*0.5
					cx += roundi(dx*3.1/3.0)*3
				var top := 358 if i==A.LADDER else (368 if i==A.DOOR else 430)
				var view := screen.get_region(Rect2i(cx-450,top,900,510))
				var file := "%02d-%03d.png" % [i,tick]
				view.save_png(path+file)
				data.append([file,delay,clip[j][0]])
		print("scene ",i," poses ",clip.size())
	var f := FileAccess.open(path+"sequence.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
