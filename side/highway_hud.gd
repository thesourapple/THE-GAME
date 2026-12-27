extends "res://side/field_ui.gd"

func _notification(what: int) -> void:
	if what==NOTIFICATION_WM_WINDOW_FOCUS_OUT and is_node_ready():
		g.end_use()
		g.aiming = false
		drag = -1
		if g.hero.hp>0 and not g.finished and g.page=="":
			g.pause = true

func _input(event: InputEvent) -> void:
	if g.page!="":
		book_input(event)
		return
	if (g.finished or g.pause or g.repair.leaving) and event is InputEventMouse:
		return
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		g.cursor = event.position/5.0
		g.using_mouse = true
		cursor_visible = true
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_RIGHT:
			g.aiming = event.pressed and not g.pause
		if event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
			g.fire(g.target())
	if not event is InputEventKey or event.echo:
		return
	var key: int = event.physical_keycode if event.physical_keycode else event.keycode
	if key==KEY_F and not event.pressed:
		g.end_use()
	if not event.pressed:
		return
	if key==KEY_ESCAPE and g.hero.hp>0 and not g.finished:
		g.pause = not g.pause
		g.end_use()
		g.aiming = false
		return
	if g.pause:
		return
	if not g.hero.hp:
		if key==KEY_ENTER or key==KEY_KP_ENTER:
			g.checkpoints.restore(g)
		return
	if g.finished:
		if key==KEY_ENTER or key==KEY_KP_ENTER:
			g.restart(false,true)
		return
	if g.repair.leaving:
		return
	if g.ride<g.DRIVE:
		if key==KEY_ENTER or key==KEY_SPACE:
			g.end_drive()
		return
	if key==KEY_B and g.boot()!="" and g.crossing<=0:
		g.open_page("storage")
		return
	if key in [KEY_I,KEY_J] and g.crossing<=0:
		g.open_page("bag" if key==KEY_I else "tasks")
		return
	match key:
		KEY_T:
			if g.district.flags.has("radio"):
				g.sound("click")
				g.say("Канал 08. "+("Слышу их у выхода. Будь осторожен." if g.crowd.waves.has(g.area()) else "Слышу тебя. Жду у фургона, бак за кабиной."),4)
		KEY_F: g.begin_use()
		KEY_SPACE: g.traverse()
		KEY_ALT:
			var right := Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
			var left := Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
			g.dodge(int(right)-int(left))
		KEY_E: g.slash(g.target())
		KEY_R: g.load_clip()
		KEY_F3: g.toggle_survivor()

func _process(dt: float) -> void:
	feedback_left = maxf(0,feedback_left-dt)
	queue_redraw()

func status() -> void:
	var has_gear: bool = g.inspected or g.first_pick
	panel(Rect2(49,43,273,83 if has_gear else 68),Color("#071314ec"))
	panel(Rect2(49,43,5,83 if has_gear else 68),MINT)
	panel(Rect2(79,61,9,27),RED)
	panel(Rect2(70,70,27,9),RED)
	for i in 4:
		var r := Rect2(114+i*46,66,42,17)
		panel(r,EDGE)
		r.size.x *= clampf((g.hero.hp-25*i)/25.0,0,1)
		panel(r,MINT if g.hero.hp>25 else RED)
	if has_gear:
		writing("[ I ]   Рюкзак     %02d / 32"%g.pack.used(),69,114,21,DIM)
	if g.hero.armed or g.hero.has_knife:
		panel(Rect2(1643,44,227,69),BLACK)
		icon("gun" if g.hero.armed else "knife",Vector2(1700,78),3)
		writing("%02d / %02d"%[g.ammo,g.combat.reserve] if g.hero.armed else "E",1758,88,26,WARM)
		if g.reload_time>0:
			panel(Rect2(1643,109,227*(1.0-g.reload_time/Combat.LOAD_TIME),5),WARM)
	var text: String = g.route.objective(g)
	var w := wide(text,27)+120
	panel(Rect2(960-w/2,45,w,66),Color("#081716ee"))
	panel(Rect2(960-w/2,45,6,66),WARM)
	writing("[ J ]",985-w/2,87,25,WARM)
	writing(text,1048-w/2,87,27,LIGHT)
	if g.checkpoints.toast!=0:
		writing("◆   Сохранено" if g.checkpoints.toast>0 else "Точка сохранена только до выхода",55,162,23,MINT if g.checkpoints.toast>0 else RED)
	elif g.boot()!="":
		panel(Rect2(49,131,273,45),BLACK)
		writing("[ B ]   Багажник",70,162,23,WARM)
	if g.crowd.waves.has(g.area()):
		var wave: Dictionary = g.crowd.waves[g.area()]
		var edge := clampf((wave.at-g.camera)*5,250,1670)
		var left: bool = wave.at<g.hero.position.x
		var label := "◀    Шум слева" if left else "Шум справа    ▶"
		if wave.at-g.camera>0 and wave.at-g.camera<384:label = "!    Заражённые"
		panel(Rect2(edge-147,182,294,61),BLACK)
		panel(Rect2(edge-147,182,294,5),RED if sin(g.age*10)>0 else WARM)
		caption(Vector2(edge,223),label,27,RED)
	if g.hero.hurt>0:
		panel(Rect2(0,0,1920,1080),Color(0.68,0.08,0.03,g.hero.hurt*0.65))

func teach() -> void:
	var near: String = g.near()
	var line: String = g.route.hint(g)
	if line=="":return
	var keys := []
	var hold := false
	if near!="" and not g.climbing:
		hold = not g.route.items.has(near) and not (near=="service" and g.inside and not g.inspected)
		if near=="service" and g.inside and not g.inspected:
			keys = []
		elif g.route.items.has(near):
			line = line.trim_prefix("F    ")
			keys = ["F"]
		else:
			keys = ["F"]
	elif g.climbing:
		keys = ["W","S"]
		line = "Подняться или спуститься"
	elif line.contains("под деревом"):
		keys = ["S","Ctrl","Alt"]
		line = "Пригнуться  /  Перекат"
	elif line.begins_with("S или"):
		keys = ["S","Ctrl"]
		line = "Тихо подкрасться"
	elif line.begins_with("Пробел и"):
		keys = ["Пробел","W" if "W" in line else "S"]
		line = line.get_slice("    ",1)
	elif line.begins_with("ПКМ"):
		keys = ["ПКМ","ЛКМ"]
		line = "Прицелиться  /  Выстрелить"
	elif line.begins_with("E ") and "Alt" in line:
		keys = ["E","Alt"]
		line = "Нож  /  Перекат"
	else:
		for k in ["A / D","D","Shift","E","Пробел","R"]:
			if line.begins_with(k+" "):
				keys = ["A","D"] if k=="A / D" else [k]
				line = line.trim_prefix(k).strip_edges()
				break
	if hold:line = "Удерживать   ·   "+line
	var width := wide(line,32)+62
	for k in keys:width += maxf(58,wide(k,26)+34)+13
	var x := roundf(960-width/2)
	var left := x
	var y := 921.0
	panel(Rect2(x,y+7,width,91),Color("#03090a9d"))
	box(Rect2(x,y,width,92),Color("#0a191df7"),EDGE)
	panel(Rect2(x,y,6,92),WARM if near!="" else MINT)
	x += 24
	for k in keys:
		var kw := maxf(58,wide(k,26)+34)
		keycap(k,x,y+19,kw,near!="" or (k in ["A","D"] and absf(g.speed)>5))
		x += kw+13
	writing(line,x+5,y+57,32,LIGHT)
	if hold:
		panel(Rect2(left+6,y+86,width-7,6),EDGE)
		panel(Rect2(left+6,y+86,(width-7)*clampf(g.hold_sec/g.hold_time(),0,1),6),WARM)

func say_above() -> void:
	var radio: bool = g.note.begins_with("Канал 08") or g.note.begins_with("Радист. ")
	var words := lines(g.note.trim_prefix("Радист. "),604,30)
	var w := 0.0
	for row in words:w = maxf(w,wide(row,30))
	w += 158
	var h := maxf(125,72+39*words.size())
	var head: Vector2 = (g.hero.point(g.hero.pose.head)-Vector2(g.camera,0))*5
	if g.ride<4.6:head = Vector2(571,627)
	var x := clampf(head.x-w/2,45,1875-w)
	var y := clampf(head.y-h-72,139,681)
	if head.y<y+h+35:
		x = clampf(head.x+98 if head.x<960 else head.x-w-98,43,1877-w)
	var bg := Color("#0c191cfb")
	box(Rect2(x,y,w,h),bg,Color("#94ac97"))
	var tip := clampf(head.x,x+35,x+w-35)
	if head.y>y+h:
		draw_colored_polygon(PackedVector2Array([Vector2(tip-16,y+h-2),Vector2(tip,y+h+15),Vector2(tip+16,y+h-2)]),Color("#94ac97"))
	portrait(x+16,roundf(y+h/2-44),g.district.radio.portrait if radio else 0,88)
	writing(g.district.radio.name.to_upper() if radio else "ПУТНИК",x+125,y+37,21,WARM)
	for i in words.size():
		writing(words[i],x+125,y+81+i*39,30,LIGHT)

func reticle() -> void:
	var at: Vector2 = g.cursor*5
	var gap := 7 if g.focus else 15
	for ray in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
		draw_line(at+ray*gap,at+ray*(gap+11),BLACK,6)
		draw_line(at+ray*gap,at+ray*(gap+10),LIGHT,3)
	panel(Rect2(at-Vector2(2,2),Vector2(4,4)),WARM)

func guide() -> void:
	panel(Rect2(0,0,1920,1080),Color("#081216cd"))
	caption(Vector2(960,255),"ПАУЗА" if g.pause else "УПРАВЛЕНИЕ",42,WARM)
	caption(Vector2(960,328),g.route.objective(g),30)
	var keys := ["A / D","Shift","S / Ctrl","Alt","Пробел","W / S","F","Удерживать F","E","ПКМ","ЛКМ","R"]
	var actions := ["Идти","Бежать","Пригнуться","Перекат","Преграда или лестница","Вверх и вниз по лестнице","Взять предмет","Двери, осмотр и ремонт","Ударить ножом","Целиться, смотреть дальше","Выстрелить","Перезарядить"]
	for i in keys.size():
		var x := 345 if i<6 else 1000
		var y := 437+i%6*61
		caption(Vector2(x,y),keys[i],25,MINT,false)
		caption(Vector2(x+201,y),actions[i],25,LIGHT,false)
	caption(Vector2(960,845),"I    Рюкзак           J    Задачи           B    Багажник           T    Рация",25,WARM)
	caption(Vector2(960,901),"Esc    Продолжить" if g.pause else "Отпустите Tab, чтобы закрыть",25)

func _draw() -> void:
	if not is_node_ready():
		return
	if g.page!="":
		draw_book()
		return
	if g.finished:
		panel(Rect2(0,0,1920,1080),Color("#081216a1"))
		caption(Vector2(960,450),"ШОССЕ   08     /     "+g.district.CARS.get(g.district.ending,"Пикап").to_upper(),29,WARM)
		caption(Vector2(960,543),"Снова в пути",58,LIGHT)
		if g.district.ending=="van":
			caption(Vector2(960,598),"Посёлок. Радист вышел на связь. «Слышу тебя, путник».",27,DIM)
		caption(Vector2(960,665),"Конец демо     ·     Enter    Начать заново",27,MINT)
		return
	if g.repair.leaving:
		var bar := 92*smoothstep(0,0.58,g.repair.time)
		panel(Rect2(0,0,1920,bar),BLACK)
		panel(Rect2(0,1080-bar,1920,bar),BLACK)
		if g.repair.time>2.5:
			caption(Vector2(81,61),"ШОССЕ   08      /      20:06",25,WARM,false)
	elif g.ride<g.DRIVE:
		var bar := 93.0*(1-smoothstep(5.5,6.6,g.ride))
		panel(Rect2(0,0,1920,bar),BLACK)
		panel(Rect2(0,1080-bar,1920,bar),BLACK)
		if g.ride<4.4:
			caption(Vector2(81,61),"ШОССЕ   08      /      19:42",25,WARM,false)
			caption(Vector2(1704,1038),"Enter    Пропустить",23)
	elif g.hero.hp>0:
		status()
		if (not g.busy() or g.climbing) and not g.pause:
			teach()
			if cursor_visible and g.hero.armed and not g.climbing and g.roll_time<0:
				reticle()
	if g.note_left>0 and g.hero.hp>0:
		say_above()
	if g.hero.hp<=0:
		panel(Rect2(0,0,1920,1080),Color("#0e1016ac"))
		caption(Vector2(960,497),"ВЫ ПОГИБЛИ",51,RED)
		caption(Vector2(960,590),"Enter    К контрольной точке" if not g.checkpoints.latest.is_empty() else "Enter    Повторить",30)
	if g.fade>0:
		panel(Rect2(0,0,1920,1080),Color(0,0,0,g.fade))
	if g.pause or (Input.is_key_pressed(KEY_TAB) and not g.busy()):
		guide()
