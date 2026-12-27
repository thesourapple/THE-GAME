extends "res://side/actors/npc.gd"

const SPOT := [323,"Поговорить с радистом",32]
const ART := preload("res://side/radio_host.png")
const CELL := Vector2(40,44)
const SEAT := Vector2(SPOT[0]-19,122)

func paint(canvas: Node2D, time: float, listening: bool) -> void:
	var pose := 2 if fposmod(time,4.25)<0.13 else 1
	var shoulder := Vector2(-1,0) if listening else Vector2(0,roundf(-0.65*sin(time*2.0)))
	for layer in [0,pose,3]:
		var origin := SEAT+shoulder if layer==pose else SEAT
		canvas.draw_texture_rect_region(ART,Rect2(origin,CELL),Rect2(Vector2(layer*CELL.x,0),CELL))

func _init() -> void:
	super("Радист",1,"РАДИСТ     /     КАНАЛ 08")

func line(district) -> String:
	if response!="":return response
	if district.room=="home":
		if district.flags.has("van"):return "Спасибо, что согласился. На восьмом канале меня услышат. Предупрежу посёлок."
		return "Без подстанции рация протянет дня два. Я четыре года собирал фургон. Довези меня до посёлка, и он твой."
	if district.flags.has("record"):
		return "У тебя с собой их журнал? Скажи прямо. Кто-нибудь выжил?"
	return "Руки держи на виду. Детали есть, поменяю на еду. Ребята с подстанции уже третий день молчат. Не знаешь, что там?"

func choices(district) -> Array:
	var options := []
	if district.room=="home":
		if not district.flags.has("van"):
			options.append(["ride","Договорились. Довезу тебя."])
		else:
			options.append(["radio","Как нам держать связь?"])
	elif district.flags.has("record"):
		options.append(["report","Лагерь захвачен. Я нашёл последнюю запись."])
	elif not district.flags.has("asked"):
		options.append(["ask","Проверю подстанцию. Как туда попасть?"])
	for part in ["filter","battery"]:
		if not district.flags.has("trade_"+part):
			options.append([part,"Отдать консервы за "+("фильтр" if part=="filter" else "аккумулятор")])
	options.append_array(super.choices(district))
	return options

func reply(id: String,g,district) -> void:
	match id:
		"exit": super.reply(id,g,district)
		"ask":
			district.flags.asked = true
			response = "За гипермаркетом увидишь мачты. У пульта есть регистратор. Если там пусто, послушай последнюю запись."
		"report":
			district.flags.inside = true
			district.flags.asked = true
			g.close_page()
			g.say("Радист. Я до последнего ждал их в эфире… Заходи. Открываю.",4)
			g.sound("loaded")
		"ride":
			district.flags.van = true
			district.flags.radio = true
			district.target = "van"
			response = "Ключ в замке. Бак пустой. У ворот есть пандус, я справлюсь. Встретимся у машины."
		"radio": response = "Канал восемь. Кнопка T. Услышишь два щелчка — это я."
		"filter","battery":
			var before: Array = g.pack.items.duplicate(true)
			if not g.pack.spend("can"):
				response = "У тебя нет консервов. Загляни в магазин."
			elif not g.pack.add(id):
				g.pack.items = before
				response = "Сначала освободи место. Консервы пока у тебя."
			else:
				district.flags["trade_"+id] = true
				response = "Держи. Если соберёшься ещё что-то менять, постучи."
				g.sound("loaded")
