extends RefCounted

# Shared pixel anchors for the sprites, proximity checks and pickup prompts.
const Pack := preload("res://side/pack.gd")
const OUTSIDE := {
	"fuel": Vector2(1423,157), "filter": Vector2(2254,132),
	"battery": Vector2(2607,143), "knife": Vector2(302,165)
}
const STOCK := {
	"tools": ["Забрать набор ключей",17.0],
	"fuel": ["Взять канистру бензина",19.0],
	"filter": ["Забрать топливный фильтр",18.0],
	"battery": ["Забрать аккумулятор",19.0],
	"knife": ["Подобрать нож",18.0],
	"can": ["Консервы   +15 здоровья",18.0],
	"gun": ["Взять пистолет из кейса",18.0],
	"ammo": ["Патроны   ×6",18.0],
	"water": ["Вода   +10 здоровья",18.0],
	"cache": ["Запас патронов   ×8",18.0],
	"kit": ["Аптечка   +40 здоровья",18.0]
}
const HEAL := Pack.HEAL
var items := {}
var serial := 0

func add_site(id: String, kind: String, at: Vector2, room: String, n := 1) -> void:
	var label: String = Pack.GOODS[kind][0]
	items[id] = [at,"Взять  ·  "+label+(" ×%d"%n if n>1 else ""),16.0,room,kind,n]

func reset(checkpoint: bool, anchors: Dictionary) -> void:
	serial = 0
	items.clear()
	for id in STOCK:
		if checkpoint and id=="knife":
			continue
		var place := "prologue" if id=="knife" else ("road" if id in ["fuel","filter","battery"] else "store")
		var kind = "ammo" if id=="cache" else id
		var n := 6 if id=="ammo" else (8 if id=="cache" else 1)
		var pos: Vector2 = anchors[id] if place=="store" else OUTSIDE[id]
		items[id] = [pos]+STOCK[id]+[place,kind,n]
	# Keep only story objects and the first instructional supplies guaranteed.
	for id in ["water","kit","cache"]:
		var where: Vector2 = anchors[id]
		var kind: String = (["water","ammo","can"] if id!="kit" else ["water","can","kit","can"]).pick_random()
		add_site(id,kind,where,"store",randi_range(3,8) if kind=="ammo" else 1)
	add_site("loft_can","can",anchors.loft_can,"store")
	for pair in [["road",1970],["road",2960],["garage",176],["market",142],["market",280],["market",390],["plant",190],["plant",345]]:
		var kind: String = ["can","water","ammo","can","ammo","kit"].pick_random()
		add_site("loot_"+str(pair[1]),kind,Vector2(pair[1],159),pair[0],randi_range(3,7) if kind=="ammo" else 1)
	for row in [["jack",240,"garage"],["tube",488,"market"],["fuel",531,"garage"],["fuel",572,"market"],["battery",630,"market"],["fuel",124,"plant"]]:
		add_site("supply_"+str(row[1]),row[0],Vector2(row[1],157),row[2])

func discard(i: int,g) -> bool:
	var it: Dictionary = g.pack.items[i]
	if it.id in ["gun","knife"] or not g.on_highway or g.on_platform or g.climbing or g.reload_time>0:
		return false
	var at: Vector2 = Vector2(roundf(g.hero.position.x),159)
	serial += 1
	add_site("drop_%d"%serial,it.id,at,g.area(),it.n)
	g.pack.items.remove_at(i)
	g.combat.reserve = g.pack.amount("ammo")
	g.redraw_stage()
	return true

# Both random stockroom slots share a worktop. Anchor each sprite by
# its bottom edge, including supplies rolled in an earlier save.
func pickup_anchor(id: String) -> Vector2:
	var row: Array = items[id]
	var at: Vector2 = row[0]
	if id=="water" or id=="cache":
		match row[4]:
			"ammo": at.y = 130-5
			"can": at.y = 130-6
			"water": at.y = 130-7
	return at

func nearby(g) -> String:
	var x: float = g.hero.position.x
	if g.climbing:
		return ""
	var task: String = g.repair.action(g)
	if task!="":
		return task
	if g.on_lift:
		return "truck" if x>=g.HOOD-9 and not g.inspected else ""
	var nearest := ""
	var best := INF
	for id in items:
		var row: Array = items[id]
		if row[3]!=g.area() or (id=="loft_can")!=g.on_loft:
			continue
		var d := absf(row[0].x-x)
		if d<=row[2] and d<best:
			best = d
			nearest = id
	if nearest!="" or g.on_loft:
		return nearest
	if not g.on_highway:
		return ""
	if not g.inside:
		if g.district.room!="" or x>2690:
			return g.district.near(x)
		if absf(x-g.ENTRY)<26:
			return "shop"
		if absf(x-1734)<52 and not g.repair.open:
			return "shutter"
		if absf(x-g.SERVICE)<26:
			return "service"
		return ""
	if absf(x-g.station.anchors.shop_exit.x)<24:
		return "shop"
	for key in g.GATES:
		if absf(x-g.GATES[key])<25:
			# The opposite action becomes available once the swing has finished.
			var target := 1.0 if g.door_open[key] else 0.0
			return key if is_equal_approx(g.hinges[key],target) else ""
	if absf(x-g.station.anchors.bay_exit.x)<24:
		return "service"
	return ""

func take(key: String,g) -> void:
	var kind: String = items[key][4]
	var count: int = items[key][5]
	if not g.pack.add(kind,count):
		g.say("Нет места. Открою рюкзак и переложу вещи.")
		return
	items.erase(key)
	g.sound("loaded",-8)
	g.combat.reserve = g.pack.amount("ammo")
	match kind:
		"fuel": g.say("Полная канистра. Этого хватит.")
		"filter": g.say("Новый фильтр. Даже упаковка цела.")
		"battery": g.say("Индикатор зелёный. Заряд есть.")
		"knife":
			g.hero.has_knife = true
			g.say("Тише. Пока он занят…")
		"gun":
			g.hero.armed = true
			g.ammo = g.Combat.CLIP
			g.say("Шесть в магазине. Целиться лучше в голову.",3.2)
		"tools": g.say("Набор ключей. Теперь смогу менять детали.")
		"ammo": g.say("Патроны   +%d"%count,1.8)
		_:
			g.say(Pack.GOODS[kind][0]+" в рюкзаке.   [ I ]" if kind in HEAL else "Забрал. Пригодится для ремонта.",2.2)

func objective(g) -> String:
	if not g.on_highway:
		return "Добраться до заправки"
	if g.district.tracking(g):
		return g.district.objective(g)
	if g.inspected:
		return g.repair.objective(g)
	if g.inside:
		return "Осмотреть пикап на подъёмнике" if g.passed.bay else "Найти проход в мастерскую"
	return "Проверить пикап в автосервисе"

func hint(g) -> String:
	var x: float = g.hero.position.x
	var key := nearby(g)
	if items.has(key):
		if g.reload_time>0:
			return "Перезарядка…"
		return "F    "+items[key][1]
	if g.climbing:
		return "W / S    Подняться или спуститься"
	if g.district.spots().has(key):
		return g.district.label(key,g)
	if g.district.room!="" or (not g.inside and x>2690):
		return g.district.guide(g)
	if key in g.repair.LABELS:
		return g.repair.LABELS[key]
	if g.on_loft:
		return "Пробел и S    Спуститься" if absf(x-g.ladder_x)<22 else "К лестнице   →"
	if g.inspected and g.on_lift:
		return g.repair.directions(g)
	if g.on_lift and key=="":
		if absf(x-g.LADDER)<22:
			return "Пробел и S    Спуститься" if g.inspected else "D    Дойти до капота"
		return ""
	if key in g.GATES:
		if g.door_open[key]:
			return "Закрыть дверь" if absf(x-g.GATES[key])>=g.DOOR_GAP else ""
		return g.station.destination(key,x>g.GATES[key]).door_prompt
	if key!="":
		match key:
			"shop": return "Выйти на шоссе" if g.inside else "Войти в магазин"
			"shutter": return "Проверить ворота"
			"service":
				if g.inspected:
					return "Выйти к шоссе" if g.inside else "Вернуться в мастерскую"
				return "Проверить замок" if not g.inside else "Сначала осмотреть пикап"
			"truck": return "Открыть капот и осмотреть двигатель"
	if not g.on_highway:
		if not g.hero.has_knife:
			if x<185:
				return "A / D    Идти по дороге"
			if x>320:
				return "←    Нож лежит рядом с сумкой"
			return "У сумки что-то блестит   →"
		if g.feeder.hp>0:
			if g.feeder.feeding:
				if absf(x-g.feeder.position.x)<=35 and g.hero.low>0.8:
					return "E    Тихо ударить со спины"
				return "S или Ctrl    Подкрасться к заражённому"
			return "E    Ударить ножом"
		if g.revived and g.victim.hp>0 and absf(g.victim.position.x-x)<87 and x<g.TREE_START:
			return "E    Ударить ножом"
		if x<565:
			return "D    Пройти дальше   →"
		if x<g.TREE_END:
			return "S или Ctrl    Пригнуться под деревом      ·      Alt    Перекат"
		if absf(x-g.RAIL)<32:
			return "Пробел    Перелезть"
		if x<840:
			return "Shift    Бежать"
		if x>895:
			return "По доскам на ту сторону   →"
		return ""
	if not g.inside:
		if x<=g.BARRICADE_LIMIT+9:
			return "С этой стороны не забраться. Дальше к заправке   →"
		if g.inspected:
			return g.repair.directions(g)
		if x>1960:
			return "←   Вход в магазин" if x>2450 else "←   Заправка       ·       Обочина   →"
		if g.street.awake and g.street.hp>0:
			return "E    Нож      ·      Alt    Перекат"
		return ""
	if x<g.GATES.stock-13:
		if not g.hero.armed:
			return "Открытый кейс на полу" if absf(x-g.station.anchors.gun.x)<53 else ""
		if g.clerk.hp>0:
			return "ПКМ    Прицелиться      ·      ЛКМ    Выстрел"
		if g.ammo<g.Combat.CLIP and g.combat.reserve>0 and g.reload_time<=0:
			return "R    Перезарядить"
		return ""
	if absf(x-g.station.anchors.loft_right.x)<22:
		return "Пробел и W    На второй ярус"
	if items.has("tools") and x>g.GATES.bay and x<g.DECK_LEFT:
		return "Ящик с инструментами"
	if g.inspected and x>g.GATES.bay:
		return g.repair.directions(g)
	if absf(x-g.LADDER)<22:
		return "Пробел и W    Подняться к пикапу"
	return ""

# A short detuned engine loop. The stage controls pitch and the stalled fade.
func engine_sound() -> AudioStreamWAV:
	var wave := AudioStreamWAV.new()
	var rate := 22050
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = rate
	wave.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wave.loop_end = rate
	var pcm := PackedByteArray()
	pcm.resize(rate*2)
	for i in rate:
		var t := TAU*i/rate
		var rpm := 49*t+0.14*sin(t*3)
		var hum := sin(rpm)+0.6*sin(2*rpm)+0.32*sin(3*rpm+0.7)+0.18*sin(5*rpm)
		pcm.encode_s16(i*2,roundi(6200*(hum+randf_range(-0.13,0.13))))
	wave.data = pcm
	return wave
