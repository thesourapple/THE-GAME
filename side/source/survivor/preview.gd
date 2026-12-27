extends "res://tests/workshop_preview.gd"

# A non-destructive, fixed-camera character test. This is only a --script entry point.
# Do not attach it to the player's scene. The production highway and saves stay untouched.
const Breath := preload("res://side/source/survivor/breath.gd")
var breathing: Breath
var rest_time := 0.0
const Gear := preload("res://side/source/survivor/loadout.gd")
const Grid := preload("res://side/source/survivor/pixel_grid.gd")
var dense := true
var atlases := {}
var layouts := {}
var corners: ShaderMaterial
var previous_materials := {}
const BASE := "res://side/source/survivor/"
const TITLES := ["Обочина", "Шаг у заправки", "Лестница", "Мастерская"]
const GOLD := Color("#ffcb7a")
const PAPER := Color("#f2efe0")
# Keep damage feedback on the body. The regular overhead meter sits right on the arc.
class ReviewTarget extends "res://side/figure.gd":
	func draw_marker() -> void:
		pass

class ReviewInput extends Node:
	var route: Callable

	func _input(event: InputEvent) -> void:
		route.call(event)

var level
var g
var gear: Gear
var texture: ImageTexture
var meta: Dictionary
var body: Sprite2D
var pack_item: Sprite2D
var bar_item: Sprite2D
var overlay: Control
var scene := 0
var ready_to_play := false
var hint := ""
var hint_left := 0.0
var last_frame := ""
var failed := false

func start() -> void:
	for mode in [true,false]:
		var path := BASE+("Survivor-112" if mode else "Survivor-64")
		var raw := Image.load_from_file(ProjectSettings.globalize_path(path+".png"))
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path+".json"))
		if not raw or raw.get_size() != Vector2i(data.cell[0]*data.columns,data.cell[1]*2):
			push_error(path+" missing or wrong size")
			quit(1)
			return
		if mode: breathing = Breath.new(raw,data.frames,int(data.columns))
		atlases[mode] = ImageTexture.create_from_image(raw)
		layouts[mode] = data
	level = Highway.instantiate()
	root.add_child(level)
	current_scene = level
	g = level.get_node("Frame/Pixels/Road")
	g.set_physics_process(false)
	g.clerk.hide()
	g.clerk = ReviewTarget.new()
	g.clerk.configure_enemy(g.Enemies.WALKER)
	g.add_child(g.clerk)
	var hud = level.get_node("HUD")
	hud.hide()
	hud.process_mode = Node.PROCESS_MODE_DISABLED
	if g.forest: g.forest.stop()
	if g.motor: g.motor.stop()
	body = new_sprite()
	body.z_index = 1
	pack_item = new_sprite()
	bar_item = new_sprite()
	bar_item.self_modulate = Color(1.7,1.55,1.35)
	pack_item.self_modulate = Color(1.65,1.58,1.4)
	overlay = Control.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	level.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.draw.connect(paint_ui)
	root.title = "Обочина   /   Проба персонажа"
	corners = Grid.legacy_material()
	for node in [g.landscape,g.effects,g.clerk]:
		previous_materials[node] = node.material
	set_density(true)
	enter(0)
	var args := OS.get_cmdline_user_args()
	if args.has("--film"):
		await film()
		await finish_review(level,g)
		return
	if args.has("--capture"):
		await capture_study()
		await finish_review(level,g)
		return
	var driver := ReviewInput.new()
	driver.route = controls
	level.add_child(driver)
	ready_to_play = true
	if args.has("--test"):
		check_study()
		ready_to_play = false
		level.free()
		quit(1 if failed else 0)

func new_sprite() -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = false
	sprite.region_enabled = true
	g.add_child(sprite)
	g.move_child(sprite,g.effects.get_index())
	return sprite

func cell(label: String) -> Rect2:
	var n: int = meta.frames.find(label)
	assert(n >= 0)
	var side := int(meta.cell[0])
	var cols := int(meta.columns)
	return Rect2(n % cols * side, floori(float(n)/cols) * side, side, side)

func set_density(value: bool) -> void:
	dense = value
	Grid.apply(level.get_node("Frame"),dense)
	for node in previous_materials:
		if previous_materials[node] == null:
			node.material = corners if dense else null
	texture = atlases[dense]
	meta = layouts[dense]
	for s in [body,pack_item,bar_item]:
		s.texture = texture
		s.scale = Vector2.ONE * Grid.texel(dense)
	if not dense: bar_item.scale.y = 2
	last_frame = ""
	if gear:
		if scene == 0: place_items()
		sync()
		g.redraw_stage()

func place_items() -> void:
	loot(pack_item,"pack",Vector2(409,g.FLOOR_Y - 12))
	loot(bar_item,"rebar",Vector2(420,g.FLOOR_Y - 1))

func loot(sprite: Sprite2D, id: String, at: Vector2) -> void:
	var crop: Array = meta.items[id]
	var region := Rect2(crop[0],crop[1],crop[2],crop[3])
	region.position += cell("items").position
	sprite.region_rect = region
	sprite.position = at

func enter(number: int) -> void:
	scene = posmod(number,TITLES.size())
	gear = Gear.new()
	gear.contact.connect(strike)
	hint_left = 0
	g.restart(scene != 0)
	g.checkpoints.path = ""
	g.pack = g.Pack.new()
	g.route.items.clear()
	g.crowd.clear()
	g.inside = scene >= 2
	g.hero.has_knife = false
	g.hero.armed = false
	g.hero.self_modulate = Color.TRANSPARENT
	g.hero.visible = true
	if scene > 0:
		gear.take("pack")
		gear.take("rebar")
	if g.inside:
		g.door_open.bay = true
		g.hinges.bay = 1.0
		g.passed.bay = true
	g.select_actors()
	for actor in [g.feeder,g.victim,g.street,g.scavenger,g.lookout,g.clerk]:
		actor.hide()
	g.foes.clear()
	match scene:
		0:
			g.hero.position.x = 395
			place_items()
		1:
			g.hero.position.x = 1445
		2:
			g.climbing = true
			g.hero.position = Vector2(g.LADDER,140)
		3:
			gear.take("gun")
			g.hero.position.x = g.LADDER + 102
			g.clerk.place(g.hero.position.x + 33, g.FLOOR_Y)
			g.clerk.show()
			g.clerk.animate(0.0)
			g.foes.append(g.clerk)
	g.camera = roundf(g.camera_goal())
	g.note_left = 0
	g.hero.animate(0)
	g.redraw_stage()
	last_frame = ""
	sync()

func sync() -> void:
	var pose := gear.frame()
	if scene == 1: pose = "stride"
	if scene == 2: pose = "ladder"
	if pose != last_frame:
		rest_time = 0.0
		body.texture = texture
		body.region_rect = cell(pose)
		body.position = g.hero.position - Vector2(meta.anchor[0],meta.anchor[1])*body.scale
		pack_item.visible = scene == 0 and not gear.has_pack
		bar_item.visible = scene == 0 and not gear.rebar
		g.hero.backpack = gear.has_pack
		last_frame = pose
		overlay.queue_redraw()
	if dense and pose in Breath.POSES:
		breathing.show_pose(body,pose,breathing.stage_at(floori(rest_time*60.0)))

func tell(line: String) -> void:
	hint = line
	hint_left = 1.5
	overlay.queue_redraw()

func controls(event: InputEvent) -> void:
	if not ready_to_play: return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		command(KEY_SPACE)
	elif event is InputEventKey and event.pressed and not event.echo:
		command(event.physical_keycode if event.physical_keycode else event.keycode)

func command(key: int) -> void:
	match key:
		KEY_ESCAPE:
			ready_to_play = false
			quit()
			return
		KEY_TAB, KEY_RIGHT: enter(scene + 1)
		KEY_LEFT: enter(scene - 1)
		KEY_R: enter(scene)
		KEY_V: set_density(not dense)
		KEY_H: overlay.visible = not overlay.visible
		KEY_F:
			if scene != 0 or gear.rebar: return
			gear.take("rebar" if gear.has_pack else "pack")
			g.sound("loaded",-9.0)
		KEY_1, KEY_2, KEY_SPACE:
			if scene in [1,2]:
				tell("Проверить оружие можно в мастерской")
				return
			if gear.busy(): return
			if key == KEY_SPACE:
				if not gear.primary():
					tell("Пусто.  R  ·  Повторить" if gear.equipped == Gear.Slot.SIDEARM else "Сначала выбери оружие")
			elif key == KEY_1:
				if not gear.select(Gear.Slot.MELEE): tell("Арматура лежит на обочине")
			elif not gear.select(Gear.Slot.SIDEARM):
				tell("Пистолет доступен в мастерской")
		_: return
	sync()
	overlay.queue_redraw()

func strike(slot: int) -> void:
	if slot == Gear.Slot.MELEE:
		g.sound("swish")
		for foe in g.foes:
			var distance: float = foe.position.x - g.hero.position.x
			if foe.hp > 0 and distance > 0 and distance <= Gear.REACH and g.same_section(foe):
				g.damage(foe,Gear.DAMAGE,true)
				break
	else:
		# The gun muzzle in 'aim' is registered to this single horizontal direction.
		var muzzle: Vector2 = g.hero.position + Vector2(18,-41)
		g.gunfire.shoot(muzzle,Vector2.RIGHT,1)
		g.bullets.append({"pos":muzzle,"start":muzzle,"v":Vector2.RIGHT*g.gunfire.SPEED})
		g.sound("pistol_room0")
	overlay.queue_redraw()

func advance(dt: float) -> void:
	rest_time += dt
	gear.tick(dt)
	g.age += dt
	g.gunfire.advance(dt,g)
	g.projectiles(dt)
	if scene == 3: g.clerk.animate(dt)
	if hint_left > 0:
		hint_left -= dt
		if hint_left <= 0: overlay.queue_redraw()
	sync()
	g.redraw_stage()

func _physics_process(dt: float) -> bool:
	if ready_to_play:
		advance(dt * (0.22 if Input.is_key_pressed(KEY_SHIFT) else 1.0))
	return false

func caption(line: String, pos: Vector2, color: Color, size := 28) -> void:
	overlay.draw_string(ThemeDB.fallback_font,pos,line,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func paint_ui() -> void:
	var base := Color("#09151aeb")
	overlay.draw_rect(Rect2(0,0,1920,80),base)
	caption("0%d  /  04" % (scene + 1),Vector2(44,51),GOLD,26)
	caption(TITLES[scene],Vector2(211,52),PAPER,31)
	caption("V    Герой  ·  %d px" % (83 if dense else 50),Vector2(730,50),GOLD,25)
	caption("←   →    Сцена        H    Интерфейс        Esc    Выход",Vector2(1194,50),PAPER,25)
	var line := ""
	match scene:
		0:
			if not gear.has_pack: line = "F    Взять рюкзак"
			elif not gear.rebar: line = "F    Подобрать арматуру"
			else: line = "1    Арматура        ЛКМ    Удар        Shift    Замедлить        R    Сначала"
		1: line = "Шаг  ·  Арматура закреплена на рюкзаке"
		2: line = "Подъём  ·  Обе руки свободны"
		3: line = "1    Арматура        2    Пистолет  ·  %d        ЛКМ    Атака        Shift    Замедлить        R    Повторить" % gear.rounds
	if hint_left > 0: line = hint
	overlay.draw_rect(Rect2(0,993,1920,87),base)
	caption(line,Vector2(44,1048),GOLD if hint_left>0 else PAPER,27)
	caption("Tab    Дальше",Vector2(1660,1048),GOLD,27)

func verify(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error(message)

func press(key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	root.push_input(event, true)

func check_study() -> void:
	var view: SubViewport = level.get_node("Frame/Pixels")
	verify(view.size == Grid.DENSE and g.landscape.bay.size == view.size,"shared grid")
	verify(body.region_rect.size == Vector2(112,112) and is_equal_approx(body.scale.x,0.6),"atlas scale")
	press(KEY_V)
	verify(body.region_rect.size == Vector2(64,64) and body.scale==Vector2.ONE,"original")
	press(KEY_V)
	verify(view.size == Grid.DENSE and body.region_rect.size == Vector2(112,112),"restore HD")
	verify(g.checkpoints.path.is_empty() and not g.pack.has("knife") and last_frame=="arrival","initial state")
	press(KEY_1)
	verify(not gear.busy() and not gear.primary(),"empty hands")
	var feet := body.position
	advance(1.4)
	verify(body.texture==breathing.sheet and body.region_rect.position.x==448 and body.position==feet,"inhalation")
	advance(breathing.period/60.0-1.4)
	verify(body.region_rect.position.x==0 and body.position==feet,"exhalation")
	press(KEY_F)
	verify(last_frame=="pack" and not pack_item.visible and bar_item.visible,"pack")
	press(KEY_F)
	verify(last_frame=="carry" and not bar_item.visible and not gear.primary(),"holstered")
	press(KEY_1)
	verify(body.texture==texture and last_frame=="draw" and not gear.primary(),"reaching")
	advance(0.15)
	verify(last_frame=="iron" and not gear.select(Gear.Slot.SIDEARM),"no gun in prologue")
	press(KEY_1)
	advance(0.15)
	verify(last_frame=="carry","put away")
	press(KEY_TAB)
	verify(last_frame=="stride","step")
	press(KEY_TAB)
	verify(last_frame=="ladder" and not gear.primary(),"ladder")
	press(KEY_TAB)
	press(KEY_1)
	advance(0.15)
	var hp: int = g.clerk.hp
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click,true)
	advance(0.14)
	verify(last_frame=="windup" and g.clerk.hp==hp and not gear.select(Gear.Slot.SIDEARM),"windup")
	advance(0.05)
	verify(last_frame=="smear" and g.clerk.hp==hp-Gear.DAMAGE,"melee damage")
	advance(0.12)
	verify(last_frame=="strike" and g.clerk.hp==hp-Gear.DAMAGE,"one hit")
	advance(0.2)
	press(KEY_2)
	advance(0.15)
	verify(last_frame=="aim" and gear.equipped==Gear.Slot.SIDEARM,"pistol")
	press(KEY_SPACE)
	for n in 18: advance(1.0/60.0)
	verify(gear.rounds==5 and g.clerk.hp<hp-Gear.DAMAGE,"fire round")
	press(KEY_1)
	advance(0.15)
	verify(last_frame=="iron" and gear.rounds==5,"return to melee")
	press(KEY_R)
	press(KEY_1)
	advance(0.15)
	for i in 3:
		press(KEY_SPACE)
		advance(0.47)
	verify(g.clerk.hp==0,"melee test with skipped frame")
	press(KEY_TAB)
	verify(last_frame=="arrival" and gear.rounds==0 and not gear.has_pack and g.checkpoints.path=="","reset")
	print("SURVIVOR ", "FAIL" if failed else "PASS")

func film() -> void:
	# Record registered stills of the actual preview for an animation exposure sheet.
	overlay.hide()
	var events := {
		0: [0, 0], 32: [-1,KEY_F], 64: [-1,KEY_F],
		100: [1,0], 136: [2,0], 177: [3,0],
		200: [-1,KEY_1], 235: [-1,KEY_SPACE],
		289: [-1,KEY_2], 325: [-1,KEY_SPACE]
	}
	var shots := [0,32,64,100,136,177,200,209,235,246,250,260,264,270,279,289,298,325,327,329,332,335,338,342,346,350,355,360,366,372,379,388,401]
	var origin := ".godot/survivor-takes"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://"+origin))
	for n in 402:
		if n in events:
			if events[n][0]>=0: enter(events[n][0])
			if events[n][1]: command(events[n][1])
		advance(1.0/60)
		if n not in shots: continue
		await process_frame
		await RenderingServer.frame_post_draw
		var screen := root.get_texture().get_image()
		var px := roundi((g.hero.position.x-g.camera)*5)
		var py := roundi(g.hero.position.y*5)
		var region := Rect2i(px-(355 if scene==3 else 425),py-400,900,500)
		var frame := screen.get_region(region)
		frame.resize(720,400,Image.INTERPOLATE_NEAREST)
		frame.save_png("res://%s/%03d.png" % [origin,n])
		print("take %03d  %s  %d" % [n,last_frame,g.clerk.hp])

func draw_board() -> void:
	var ink := Color("#243338")
	var guide := Color("#899693")
	overlay.draw_rect(Rect2(0,0,1440,680),Color("#bac5be"))
	overlay.draw_rect(Rect2(0,0,338,680),Color("#9baaa8"))
	overlay.draw_rect(Rect2(0,598,1440,82),ink)
	var xy := [165,510,882,1251]
	var labels := ["Было  ·  50 px","Стойка  ·  83 px","Шаг","Подъём"]
	for j in 4:
		var x: int = xy[j]
		var mode := j>0
		var k := 6 if mode else 10
		var layout: Dictionary = layouts[mode]
		var width := int(layout.cell[0])
		var src := Rect2(maxi(0,j-1)*width,0,width,width)
		var rect := Rect2(x-layout.anchor[0]*k,561-layout.anchor[1]*k,width*k,width*k)
		if j==3:
			for side in [-1,1]:
				overlay.draw_rect(Rect2(x+side*99-5,20,10,566),guide)
			for i in 9:
				overlay.draw_rect(Rect2(x-96,561-i*64,192,8),guide)
		else:
			overlay.draw_rect(Rect2(x-145,561,290,3),guide)
		overlay.draw_texture_rect_region(atlases[mode],rect,src)
		overlay.draw_string(ThemeDB.fallback_font,Vector2(x-155,648),labels[j],HORIZONTAL_ALIGNMENT_CENTER,310,25,Color("#e0e7e0") if j!=1 else GOLD)

func capture_study() -> void:
	overlay.draw.disconnect(paint_ui)
	overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	overlay.draw.connect(draw_board)
	overlay.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().get_region(Rect2i(0,0,1440,680)).save_png(BASE+"Comparison.png")
	overlay.draw.disconnect(draw_board)
	overlay.draw.connect(paint_ui)
	overlay.hide()
	var shot := Image.create_empty(1632,440,false,Image.FORMAT_RGBA8)
	shot.fill(Color("#101920"))
	for n in 4:
		enter(n)
		if n==0 or n==3:
			overlay.show()
			await process_frame
			await RenderingServer.frame_post_draw
			var test_image := root.get_texture().get_image()
			test_image.resize(960,540,Image.INTERPOLATE_NEAREST)
			test_image.save_png("res://.godot/survivor-ui-%d.png" % n)
			overlay.hide()
		if n==3:
			command(KEY_1)
			advance(0.15)
			command(KEY_SPACE)
			advance(0.18)
		await process_frame
		await RenderingServer.frame_post_draw
		var screen := root.get_texture().get_image()
		screen.convert(shot.get_format())
		var px := roundi((g.hero.position.x-g.camera)*5)
		var py := roundi(g.hero.position.y*5)
		if n<3:
			shot.blit_rect(screen,Rect2i(px-270,py-344,540,440),Vector2i(n*546,0))
		else:
			screen.get_region(Rect2i(px-375,py-364,924,440)).save_png(BASE+"Combat-HD.png")
		print("scene ",n," x=",px," y=",py," pose=",last_frame)
	shot.save_png(BASE+"In-game-HD.png")
