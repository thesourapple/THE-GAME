extends RefCounted

const Traffic := preload("res://side/traffic.gd")
const NPC := preload("res://side/actors/npc.gd")
const RadioOperator := preload("res://side/actors/radio_operator.gd")

# Position, prompt, optional radius. Rooms use their own horizontal coordinates.
const ROAD := {
	"wreck":Traffic.STOPS.wreck, "terminal":Traffic.STOPS.terminal,
	"bed_box":Traffic.STOPS.bed_box, "donor":Traffic.STOPS.donor,
	"garage":[3330,"Войти в соседский гараж",22], "home":[3660,"Постучать в дверь",21],
	"van":[3830,"Осмотреть бронефургон",42], "wagon":[4080,"Осмотреть универсал",44],
	"market":[4300,"Войти в гипермаркет",24], "dock":[4630,"Открыть разгрузочный вход",21],
	"plant":[5030,"Войти на подстанцию",22]
}
const ROOMS := {
	"garage":{"out":[55,"На улицу",20],"bike":[411,"Осмотреть мотоцикл",42]},
	"home":{"out":[55,"На улицу",20],"host":RadioOperator.SPOT},
	"market":{"out":[55,"На парковку",22],"back":[710,"Отпереть служебный выход",23]},
	"plant":{"out":[55,"На улицу",20],"log":[554,"Послушать последнюю запись",25]}
}
const WIDTHS := {"garage":602,"home":537,"market":772,"plant":701}
const NAMES := {"prologue":"Лесополоса","store":"Магазин АЗС","road":"Заправка","traffic":"Пробка","garage":"Частный гараж","home":"Дом радиста","market":"Гипермаркет","plant":"Подстанция"}
const CARS := {"bike":"Мотоцикл","wagon":"Универсал","van":"Бронефургон","pickup":"Пикап"}
const NEED := {"bike":["tube","brake","fuel"],"wagon":["battery","plugs","fuel"],"van":["fuel"]}
const DIST := {"bike":3330,"wagon":4080,"van":3830}
const WHERE := {
	"tools":"у ворот мастерской","fuel":"у колонки или в гараже","battery":"у генератора или в магазине",
	"filter":"у фургона техпомощи","brake":"в бардачке седана","plugs":"в фургоне в пробке",
	"tube":"в гипермаркете","jack":"в частном гараже"
}
var room := ""
var flags := {}
var traffic := Traffic.new()
var fitted := {"bike":{},"wagon":{},"van":{}}
var target := "pickup"
var ending := ""
var radio := RadioOperator.new()
var speaker: NPC = radio

func spots() -> Dictionary:
	return ROAD if room=="" else ROOMS[room]

func near(x: float) -> String:
	var map := spots()
	for key in map:
		if absf(x-map[key][0])<=map[key][2]:
			return key
	return ""

func label(key: String,g) -> String:
	if key in NEED and flags.has(key):
		var part := next_part(key,g)
		if ready(key):
			return "Уехать" if key!="van" else "Забрать радиста и уехать"
		if part!="":
			return "Залить бензин" if part=="fuel" else "Установить  ·  "+g.Pack.GOODS[part][0]
		return "Проверить список деталей"
	match key:
		"home":
			if flags.has("inside"):
				return "Войти в дом радиста"
		"dock":
			if flags.has("dock"):
				return "Войти со склада"
		"back":
			if flags.has("dock"):
				return "Выйти через склад"
		"log":
			if flags.has("record"):
				return "Прослушать запись ещё раз"
	if key in Traffic.STOPS:
		return Traffic.label(key,g)
	return spots()[key][1]

func ready(car: String) -> bool:
	return fitted[car].size()==NEED[car].size()

func next_part(car: String,g) -> String:
	for part in NEED[car]:
		if fitted[car].has(part) or not g.pack.has(part):
			continue
		if part=="fuel" or (g.pack.has("tools") and (part!="tube" or g.pack.has("jack"))):
			return part
	return ""

func tracking(g) -> bool:
	return room!="" or target!="pickup" or (not g.inside and g.hero.position.x>2690)

func objective(g) -> String:
	if room=="plant" and not flags.has("record"):
		return "Проверить, что стало с лагерем"
	if room=="home" and not flags.has("van"):
		return "Поговорить с радистом"
	if flags.has("record") and not flags.has("inside"):
		return "Рассказать радисту о лагере"
	if flags.has("inside") and not flags.has("van"):
		return "Зайти в дом радиста"
	if flags.has("asked") and not flags.has("record"):
		return "Проверить подстанцию"
	if target!="pickup":
		if ready(target):
			return "Транспорт готов   ·   "+CARS[target]
		return "Подготовить к поездке   ·   "+CARS[target]
	if g.inspected:
		return g.repair.objective(g)
	return "Найти транспорт"

func guide(g) -> String:
	var x: float = g.hero.position.x
	match room:
		"home": return "К рации   →" if x<323 else "←   Выход"
		"market": return "←   Парковка     ·     Склад   →"
		"plant": return "←   Выход" if flags.has("record") else ("К пульту   →" if x<554 else "←   К пульту")
		"garage": return "К мотоциклу   →" if x<411 else "←   Выход"
	if x<3220:return ""
	if x<3930:return "←   Пробка     ·     Гипермаркет   →"
	if x<4760:return "←   Жилые дома     ·     Подстанция   →"
	return "←   Магазин     ·     Подстанция   →" if x<5030 else "←   К подстанции"

func enter(key: String,g) -> void:
	var dest := key
	var x := 55.0
	if key=="back" or key=="out":
		if key=="back":
			flags.dock = true
		x = ROAD["dock" if key=="back" else room][0]
		dest = ""
	elif key=="dock":
		dest = "market"
		x = 710
	g.crowd.suspend(g)
	room = dest
	g.select_actors()
	g.clear_doorway(x)
	g.hero.position = Vector2(x,g.FLOOR_Y)
	g.last_dir = -1 if key in ["out","dock"] else 1
	g.hero.face = g.last_dir
	g.hero.yaw = g.last_dir
	g.look.reset(g.last_dir)
	g.hero.reaching = 0
	g.hero.pickup_time = -1
	g.hero.animate(0,g.target())
	g.bullets.clear()
	g.gunfire.clear()
	g.sparks.clear()
	g.note_left = 0
	g.camera = g.camera_goal()
	g.protection = 1.2
	if room!="":
		g.save_point(room)

func activate(key: String,g) -> void:
	if key in NEED:
		service(key,g)
		return
	if key in Traffic.STOPS:
		Traffic.search(key,g)
		return
	match key:
		"home","host":
			if key=="host" or not flags.has("inside"):
				talk_to(radio,g)
			else:
				transition(key,g)
		"log":
			flags.record = true
			g.say("«Их слишком много… Ворота не удержим». Никто не выжил.",5)
			g.sound("click")
		"dock":
			if flags.has("dock"):
				transition(key,g)
			else:
				g.say("Засов изнутри. Обойду через магазин.")
		_:
			transition(key,g)

func transition(key: String,g) -> void:
	g.transit = key
	g.crossing = g.CROSS_TIME
	g.look.cancel()
	g.aiming = false
	g.speed = 0
	g.hero.weight = 0
	g.sound("roll",-11)

func service(car: String,g) -> void:
	if car=="van" and not flags.has("van"):
		g.say("Бронированный. На двери позывной радиста. Заперто.")
		return
	target = car
	if not flags.has(car):
		flags[car] = true
		g.say("Колесо спустило, трос порван. Нужен домкрат." if car=="bike" else "Свечи сгорели, аккумулятора нет. Бак пустой.",3.8)
		return
	if ready(car):
		ending = car
		g.repair.depart(g)
		return
	var part := next_part(car,g)
	if part=="":
		g.open_page("tasks")
	elif g.pack.spend(part):
		fitted[car][part] = true
		g.sound("loaded")
		g.say("Можно ехать." if ready(car) else ("Бак заправлен." if part=="fuel" else "Готово. Проверю, что ещё нужно."))

func talk_to(person: NPC,g) -> void:
	speaker = person
	speaker.begin(g)

func line() -> String:
	return speaker.line(self)

func choices() -> Array:
	return speaker.choices(self)

func reply(id: String,g) -> void:
	speaker.reply(id,g,self)
