extends "res://side/hud.gd"
# Shared field notebook and input focus. World rendering stays in the 384x216 viewport.
const ICONS := preload("res://side/field_items.png")
const FACES := preload("res://side/field_faces.png")
const BLACK := Color("#081216")
const MINT := Color("#abdfbc")
const RED := Color("#ff8961")
const DIM := Color("#a6bfb4")
const INK := Color("#101f21")
const EDGE := Color("#48625c")
const ORIGIN := Vector2(206,346)
const CELL := 126
const USE := Rect2(1295,695,398,66)
const DROP := Rect2(1295,773,398,66)
@onready var g = road
var pointer := Vector2(-30,-30)
var chosen := 0
var drag := -1
var rotate_held := false
var grip := Vector2i.ZERO
var epoch := -1
var feedback := ""
var feedback_left := 0.0

func panel(r: Rect2,tone := DARK) -> void:
	draw_rect(r,tone)

func box(r: Rect2,tone := INK,edge := EDGE) -> void:
	panel(r,edge)
	panel(r.grow(-2),tone)

func writing(text: String,x: float,y: float,size := 29,ink := LIGHT) -> void:
	caption(Vector2(x,y),text,size,ink,false)

func wide(text: String,size: int) -> float:
	return ceilf(ThemeDB.fallback_font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)

func lines(text: String,width: float,size: int) -> PackedStringArray:
	var result := PackedStringArray()
	var row := ""
	for word in text.split(" ",false):
		if row!="" and wide(row+" "+word,size)>width:
			result.append(row)
			row = ""
		row += (" " if row else "")+word
	result.append(row)
	return result

func paragraph(text: String,x: float,y: float,width: float,size := 29,color := LIGHT) -> void:
	for row in lines(text,width,size):
		writing(row,x,y,size,color)
		y += size+9

func keycap(label: String,x: float,y: float,w: float,lit := false) -> void:
	var r := Rect2(x,y,w,53)
	panel(r.grow(3),BLACK)
	panel(r,Color("#987044") if lit else Color("#667c72"))
	panel(Rect2(x,y,w,46),WARM if lit else Color("#dae5d1"))
	panel(Rect2(x+3,y+2,w-6,3),Color("#fff6cf"))
	var font := ThemeDB.fallback_font
	draw_string(font,Vector2(x+roundf((w-wide(label,26))/2),y+33),label,HORIZONTAL_ALIGNMENT_LEFT,-1,26,BLACK)

func portrait(x: float,y: float,side: int,w: float) -> void:
	box(Rect2(x-3,y-3,w+6,w+6),INK,EDGE)
	draw_texture_rect_region(FACES,Rect2(x,y,w,w),Rect2(side*40,0,40,40))

func icon(id: String,center: Vector2,scale_px: float,rot := false) -> void:
	var col: int = g.Pack.GOODS.keys().find(id)
	if col<0:return
	draw_set_transform(center.round(),PI/2 if rot else 0,Vector2.ONE*scale_px)
	draw_texture_rect_region(ICONS,Rect2(-16,-12,32,24),Rect2(col*32,0,32,24))
	draw_set_transform(Vector2.ZERO)

func button(r: Rect2,label: String,enabled := true,tone := MINT) -> void:
	var hot := enabled and r.has_point(pointer)
	box(r,Color("#2b4641") if hot else Color("#192e2d"),tone if hot else EDGE)
	caption(r.get_center()+Vector2(0,10),label,28,tone if enabled else Color("#84948f"))

func report(message: String) -> void:
	feedback = message
	feedback_left = 2.3

func sync_page() -> void:
	if epoch==g.page_epoch:return
	epoch = g.page_epoch
	drag = -1
	feedback_left = 0
	chosen = 0
	pointer = get_local_mouse_position()

func close_book() -> void:
	drag = -1
	g.close_page()

func cell(p: Vector2) -> Vector2i:
	return Vector2i(((p-ORIGIN)/CELL).floor())

func change_orientation() -> void:
	if drag>=0:
		rotate_held = not rotate_held
		grip = Vector2i.ZERO
	elif chosen>=0 and chosen<g.pack.items.size():
		var it: Dictionary = g.pack.items[chosen]
		if not g.pack.move(chosen,it.at,not it.rot):
			report("Мало места для поворота")

func consume() -> void:
	if g.heal(chosen):
		chosen = maxi(0,mini(chosen,g.pack.items.size()-1))
		report(g.note)
	else:
		report("Здоровье уже полное" if g.hero.hp==100 else "Этот предмет используется на месте")

func discard() -> void:
	if chosen<0 or chosen>=g.pack.items.size():return
	if not g.route.discard(chosen,g):
		report("Здесь нельзя выложить предмет")
	else:
		chosen = maxi(0,chosen-1)
		report("На земле рядом с героем")

func choice_rect(i: int) -> Rect2:
	return Rect2(419,546+83*i,1082,71)

func click_book(event: InputEventMouseButton) -> void:
	var down := event.pressed
	if event.button_index==MOUSE_BUTTON_RIGHT and down and g.page=="bag":
		var ix: int = g.pack.at(cell(pointer))
		if ix>=0 and drag<0:chosen = ix
		change_orientation()
		return
	if event.button_index!=MOUSE_BUTTON_LEFT:return
	if not down:
		if drag>=0 and g.page=="bag" and not g.pack.move(drag,cell(pointer)-grip,rotate_held):
			report("Клетки заняты или за краем сетки")
		drag = -1
		return
	if g.page=="resume":
		if choice_rect(0).has_point(pointer):g.checkpoints.restore(g)
		elif choice_rect(1).has_point(pointer):g.restart(false,true)
		return
	if g.page=="talk":
		var list: Array = g.district.choices()
		for i in list.size():
			if choice_rect(i).has_point(pointer):
				g.district.reply(list[i][0],g)
				return
		return
	if Rect2(1640,126,118,84).has_point(pointer):
		close_book()
		return
	if g.boot()!="" and Rect2(835,202,377,79).has_point(pointer):
		g.open_page("storage")
		return
	if Rect2(200,202,310,79).has_point(pointer):g.open_page("bag")
	elif Rect2(515,202,320,79).has_point(pointer):g.open_page("tasks")
	elif g.page=="bag":
		var i: int = g.pack.at(cell(pointer))
		if i>=0:
			chosen = i
			drag = i
			grip = cell(pointer)-g.pack.items[i].at
			rotate_held = g.pack.items[i].rot
			var it: Dictionary = g.pack.items[i]
			if event.double_click and it.id in g.Pack.HEAL:
				drag = -1
				consume()
		elif USE.has_point(pointer):
			if chosen<g.pack.items.size() and g.pack.items[chosen].id in g.Pack.HEAL:consume()
		elif DROP.has_point(pointer):discard()
		elif Rect2(898,278,332,60).has_point(pointer):organize()
	elif g.page=="storage":
		for side in 2:
			var bag = g.pack if side==0 else g.lockers[g.boot()]
			var i: int = bag.at(Vector2i(((pointer-storage_origin(side))/89.0).floor()))
			if i<0:continue
			if bag.items[i].id in ["knife","gun"]:
				report("Оружие остаётся с героем")
			elif not g.transfer(side==0,i):
				report("Недостаточно места или идёт перезарядка")
			else:
				report("В багажнике" if side==0 else "В рюкзаке")
			return
	elif g.page=="tasks":
		var cars := known_cars()
		for i in cars.size():
			if vehicle_rect(i).has_point(pointer):
				g.district.target = cars[i]

func organize() -> void:
	drag = -1
	chosen = 0
	report("Рюкзак собран" if g.pack.sort_pack() else "Попробуйте переставить вручную")

func book_input(event: InputEvent) -> void:
	sync_page()
	if event is InputEventMouse:
		pointer = event.position
		if event is InputEventMouseButton:click_book(event)
		return
	if not event is InputEventKey or not event.pressed or event.echo:return
	var key: int = event.physical_keycode if event.physical_keycode else event.keycode
	if g.page=="resume":
		if key in [KEY_ENTER,KEY_KP_ENTER,KEY_1]:g.checkpoints.restore(g)
		elif key in [KEY_N,KEY_2]:g.restart(false,true)
		return
	if key==KEY_ESCAPE:
		if drag>=0:drag = -1
		else:close_book()
		return
	if g.page=="talk":
		var list: Array = g.district.choices()
		if key>=KEY_1 and key<KEY_1+list.size():
			g.district.reply(list[key-KEY_1][0],g)
		return
	if key==KEY_B and g.boot()!="":
		if g.page=="storage":close_book()
		else:g.open_page("storage")
	elif key==KEY_I or key==KEY_J:
		var to := "bag" if key==KEY_I else "tasks"
		if to==g.page:close_book()
		else:g.open_page(to)
	elif g.page=="bag":
		if key==KEY_R:change_orientation()
		elif key==KEY_Q:organize()
		elif drag<0 and key in [KEY_ENTER,KEY_E]:consume()
		elif drag<0 and key==KEY_DELETE:discard()

func item_block(it: Dictionary,at: Vector2i,rot: bool,selected: bool,ghost := false) -> void:
	var d: Vector2i = g.Pack.dimensions(it.id,rot)
	var bounds := Rect2(ORIGIN+Vector2(at)*CELL,Vector2(d)*CELL).grow(-5)
	var color := Color("#26433f")
	var edge := Color("#527168")
	if selected or ghost:
		color = Color("#3a4938")
		edge = WARM
	if ghost and not g.pack.fits(at,d,drag):
		edge = RED
		color = Color("#562b27cc")
	box(bounds,color,edge)
	panel(Rect2(bounds.position,Vector2(6,25)),edge)
	var ratio := minf(bounds.size.x/(24 if rot else 32),bounds.size.y/(32 if rot else 24))
	icon(it.id,bounds.get_center(),minf(8.0,floorf(ratio)),rot)
	if it.n>1 or it.id=="gun":
		var val: String = str(g.ammo)+"/6" if it.id=="gun" else "×"+str(it.n)
		var p := bounds.end-Vector2(wide(val,22)+13,9)
		panel(Rect2(p.x-5,p.y-22,wide(val,22)+12,29),BLACK)
		writing(val,p.x,p.y,22,WARM)
	if it.id in ["knife","gun"]:
		panel(Rect2(bounds.position+Vector2(9,9),Vector2(11,11)),MINT)

func draw_bag() -> void:
	writing("МЕСТО     %02d / 32"%g.pack.used(),206,321,25,MINT)
	writing("ЗДОРОВЬЕ     "+str(g.hero.hp),530,321,25,DIM)
	button(Rect2(898,278,316,56),"Q    Упорядочить")
	for y in 4:
		for x in 8:
			var p := ORIGIN+Vector2(x,y)*CELL
			box(Rect2(p,Vector2.ONE*CELL).grow(-3),Color("#112123"),Color("#2f4544"))
			panel(Rect2(p+Vector2(61,61),Vector2(4,4)),EDGE)
	for i in g.pack.items.size():
		var it: Dictionary = g.pack.items[i]
		if i!=drag:item_block(it,it.at,it.rot,i==chosen)
	panel(Rect2(1254,292,2,558),EDGE)
	if chosen>=0 and chosen<g.pack.items.size():
		var it: Dictionary = g.pack.items[chosen]
		var d: Vector2i = g.Pack.dims(it)
		var info: Array = g.Pack.GOODS[it.id]
		icon(it.id,Vector2(1496,388),7)
		writing(info[0],1295,516,33,WARM)
		var equipped: bool = it.id in ["gun","knife"]
		writing("%d × %d   /   "%[d.x,d.y]+("В РУКАХ" if equipped else "В РЮКЗАКЕ"),1295,556,22,DIM)
		paragraph(info[3],1295,602,409,25)
		var aid: bool = it.id in g.Pack.HEAL
		button(USE,"E    Использовать" if aid else ("Экипировано" if equipped else "По месту применения"),aid)
		button(DROP,"Del    Выложить",not equipped and g.on_highway and not g.on_platform,RED)
	else:
		writing("Рюкзак пуст",1312,525,31,DIM)
	writing(feedback if feedback_left>0 else "ЛКМ    Перетащить       R / ПКМ    Повернуть       Двойной щелчок    Использовать",208,917,26,WARM if feedback_left>0 else DIM)
	if drag>=0:
		var at := cell(pointer)-grip
		if Rect2(ORIGIN,CELL*Vector2(8,4)).has_point(pointer):
			item_block(g.pack.items[drag],at,rotate_held,true,true)
		else:icon(g.pack.items[drag].id,pointer,4,rotate_held)

func storage_origin(side: int) -> Vector2:
	return Vector2(198+side*799,435)

func draw_storage() -> void:
	var site: String = g.boot()
	if site=="":return
	var hint := "Щёлкните по предмету, чтобы переложить его"
	for side in 2:
		var origin := storage_origin(side)
		var bag = g.pack if side==0 else g.lockers[site]
		var label: String = "Рюкзак" if side==0 else g.district.CARS[site]
		writing(label,origin.x,375,36,MINT if side==0 else WARM)
		writing("%02d / %02d"%[bag.used(),bag.capacity.x*bag.capacity.y],origin.x+534,376,28,DIM)
		for y in bag.capacity.y:
			for x in bag.capacity.x:
				box(Rect2(origin+Vector2(x,y)*89,Vector2(89,89)).grow(-3),INK,EDGE)
		for it in bag.items:
			var r := Rect2(origin+Vector2(it.at)*89,Vector2(g.Pack.dims(it))*89).grow(-4)
			var hot := r.has_point(pointer)
			box(r,Color("#28433e"),WARM if hot else EDGE)
			icon(it.id,r.get_center(),minf(5,floorf(minf(r.size.x,r.size.y)/32)),it.rot)
			if it.n>1:writing("×"+str(it.n),r.end.x-43,r.end.y-5,20,WARM)
			if hot:hint = g.Pack.GOODS[it.id][0]+"     /     "+("В багажник" if side==0 else "В рюкзак")
	writing(feedback if feedback_left>0 else hint,208,901,28,WARM if feedback_left>0 else DIM)

func known_cars() -> Array:
	var list := []
	if g.inspected:list.append("pickup")
	for id in g.district.NEED:
		if g.district.flags.has(id):list.append(id)
	return list

func vehicle_rect(i: int) -> Rect2:
	return Rect2(211,402+i*84,513,69)

func draw_tasks() -> void:
	writing("ВЫБРАТЬ ТРАНСПОРТ",212,357,24,DIM)
	var list := known_cars()
	var district = g.district
	var target: String = district.target
	for i in list.size():
		var k: String = list[i]
		var r := vehicle_rect(i)
		var mark: bool = target==k
		box(r,Color("#2c453f") if mark else INK,WARM if mark else EDGE)
		writing(district.CARS[k],238,r.position.y+45,30,WARM if mark else LIGHT)
		writing("◆" if mark else "›",670,r.position.y+45,31,WARM)
	if list.is_empty():
		paragraph("Осмотри транспорт на дороге или зайди в мастерскую заправки.",213,429,470)
	panel(Rect2(767,319,2,418),EDGE)
	if target not in list:
		writing("Снова в пути",827,370,43,WARM)
		paragraph("Старый универсал заглох. Дойди до заправки, загляни в магазин и проверь пикап на подъёмнике.",827,453,802,31)
		paragraph("Дальше вдоль шоссе есть жилые дома, гипермаркет и подстанция.",827,606,815,28,DIM)
	else:
		writing(district.CARS[target],822,364,42,WARM)
		var installed: Dictionary = g.repair.fitted if target=="pickup" else district.fitted[target]
		var req: Array = g.Repair.PARTS.duplicate() if target=="pickup" else district.NEED[target].duplicate()
		var complete := installed.size()==req.size()
		if not complete and target!="van":
			if req.any(func(k): return k!="fuel" and not installed.has(k)):req.append("tools")
			if target=="bike" and not installed.has("tube"):req.append("jack")
		var p := 415
		for id in req:
			var have: bool = g.pack.has(id)
			var done := installed.has(id)
			var label: String = "Установлено" if done else ("В рюкзаке" if have else district.WHERE[id])
			if done and id=="fuel":label = "Бак заправлен"
			for row in g.route.items.values():
				if not have and not done and row[4]==id and row[1].begins_with("Взять  ·") and id in ["tools","filter"]:
					label = district.NAMES[row[3]]
			var storage: String = g.stored_at(id)
			if storage!="" and not have and not done:
				label = "Багажник   /   "+district.CARS[storage]
			icon(id,Vector2(853,p),2)
			writing(g.Pack.GOODS[id][0],905,p+9,26,LIGHT)
			writing(label,1235,p+9,25,MINT if have or done else DIM)
			panel(Rect2(826,p+31,866,1),EDGE)
			p += 61
		var dest: String = {"bike":"Гараж в частном секторе","wagon":"Парковка гипермаркета","van":"Дом радиста","pickup":"Мастерская АЗС"}[target]
		writing(dest+"    /    "+("Готово" if complete else "В ремонте"),826,748,26,WARM)
	panel(Rect2(208,783,1494,2),EDGE)
	writing("ДОПОЛНИТЕЛЬНО",211,846,23,MINT)
	writing("Тишина в эфире",211,890,34)
	var text := "К востоку от заправки видна антенна. В доме ещё может кто-то жить."
	if district.flags.has("asked"):text = "Проверь подстанцию за магазином. У пульта в машинном зале осталась запись."
	if district.flags.has("record"):text = "Никто не выжил. Вернись к радисту в частный сектор."
	if district.flags.has("inside"):text = "Он открыл дверь. Зайди в дом и поговори с ним."
	if district.flags.has("van"):text = "Радист ждёт у фургона. Договорились довезти его до посёлка. Канал 08   [ T ]"
	paragraph(text,817,847,865,27)

func draw_book() -> void:
	sync_page()
	panel(Rect2(0,0,1920,1080),Color("#030909bd"))
	if g.page in ["talk","resume"]:
		box(Rect2(350,224,1220,755),Color("#0b191bec"))
		if g.page=="talk":
			var speaker = g.district.speaker
			portrait(421,295,speaker.portrait,170)
			writing(speaker.title,640,320,25,WARM)
			paragraph(g.district.line(),640,378,860,30)
			var list: Array = g.district.choices()
			for i in list.size():
				button(choice_rect(i),str(i+1)+"      "+list[i][1])
			writing("Esc   Закончить разговор",425,935,24,DIM)
		else:
			writing("ШОССЕ    /    08",425,305,26,WARM)
			writing("Продолжить путь?",425,401,50)
			writing("Контрольная точка     ·     "+g.district.NAMES[g.checkpoints.latest.key],425,465,30,DIM)
			button(choice_rect(0),"Enter    Продолжить")
			button(choice_rect(1),"N    Начать с пролога")
			paragraph("Новая попытка заменит сохранение, когда ты доберёшься до заправки.",426,803,982,27,DIM)
		return
	box(Rect2(153,128,1614,843),Color("#0c191bf8"))
	panel(Rect2(155,130,1610,7),MINT)
	writing("ШОССЕ   /   08     +     "+g.district.NAMES[g.area()].to_upper(),206,184,23,DIM)
	writing("Esc    ×",1642,185,25,DIM)
	for i in 2:
		var on: bool = g.page==["bag","tasks"][i]
		var x := 205+i*316
		writing(["I    Рюкзак","J    Задачи"][i],x,253,36,WARM if on else DIM)
		panel(Rect2(x,268,285,4),WARM if on else EDGE)
	if g.boot()!="":
		var selected: bool = g.page=="storage"
		writing("B    Багажник",837,253,36,WARM if selected else DIM)
		panel(Rect2(837,268,300,4),WARM if selected else EDGE)
	match g.page:
		"bag":draw_bag()
		"tasks":draw_tasks()
		"storage":draw_storage()
