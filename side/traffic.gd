extends RefCounted

# Body origins, hinges and usable points share the sprite's local coordinates.
const BOX_POS := Vector2(2882,109)
const VAN_POS := Vector2(3027,92)
const BOX_PIN := BOX_POS + Vector2(34,13)
const VAN_PIN := VAN_POS + Vector2(35,29)

# Same first three columns as District.ROAD, followed by the hand target.
# An open panel and a claimed part are distinct: a full bag must not eat loot.
const STOPS := {
	"wreck":[2812,"Проверить бардачок",26,Vector2(2802,135)],
	"terminal":[2854,"Снять клемму",15,Vector2(2854,132)],
	"bed_box":[2902,"Открыть ящик в кузове",20,BOX_POS+Vector2(20,16)],
	"donor":[3070,"Проверить двигатель",30,VAN_POS+Vector2(29,32)]
}
const OPEN := {"wreck":"sedan_open","terminal":"bonnet_open","bed_box":"box_open","donor":"van_open"}
var angle := {"wreck":0.0,"terminal":0.0,"bed_box":0.0,"donor":0.0}

static func handle(key: String) -> Vector2:
	return STOPS[key][3]

static func uses_wrench(g) -> bool:
	var flags: Dictionary = g.district.flags
	return ((g.holding=="terminal" and armed(flags)) or (g.holding=="donor" and not flags.has("plugs"))) and g.pack.has("tools")

static func grip(g) -> Vector2:
	var point := handle(g.holding)
	if uses_wrench(g):
		# Sweep the handle around the same bolt the artist paints.
		var phase := smoothstep(0.25,0.95,g.hold_sec/g.hold_time())
		var twist: float = g.last_dir*(0.12+0.58*sin(TAU*phase))
		point += Vector2.UP.rotated(twist)*5.0
	return point

static func armed(flags: Dictionary) -> bool:
	return not flags.has("disconnected") and not flags.has("alarm") and not flags.has("brake")

static func opened(key: String,flags: Dictionary) -> bool:
	if flags.has(OPEN[key]):
		return true
	# Earlier checkpoints only recorded taken parts and a triggered alarm.
	return (key=="wreck" and (flags.has("brake") or flags.has("alarm"))) or (key=="donor" and flags.has("plugs"))

func restore(flags: Dictionary) -> void:
	for key in STOPS:
		angle[key] = 1.0 if opened(key,flags) else 0.0

func advance(g,dt: float) -> void:
	var x: float = g.hero.position.x
	if x<2430 or x>3490:
		return
	var flags: Dictionary = g.district.flags
	if absf(x-2812)<82 and armed(flags) and g.note_left<=0 and g.holding=="":
		g.once("sedan_led","Мигает лампочка. Сигналка ещё жива.")
	for key in STOPS:
		var goal := 1.0 if opened(key,flags) else 0.0
		if key==g.holding and goal==0.0:
			goal = smoothstep(0.12,0.88,g.hold_sec/g.hold_time())
		angle[key] = move_toward(angle[key],goal,dt*5.0)

static func label(key: String,g) -> String:
	var flags: Dictionary = g.district.flags
	match key:
		"terminal":
			if not armed(flags):
				return "Осмотреть аккумулятор"
			if not g.pack.has("tools"):
				return "Снять клемму  ·  Нужны ключи"
		"wreck":
			if flags.has("brake"):
				return "Осмотреть салон"
			if flags.has("sedan_open"):
				return "Забрать тормозной трос"
			if armed(flags):
				return "Открыть дверь  ·  Сигнализация"
		"bed_box":
			if flags.has("box_open"):
				return "Осмотреть кузов"
		"donor":
			if not flags.has("plugs"):
				return "Снять свечи" if g.pack.has("tools") else "Снять свечи  ·  Нужны ключи"
	return STOPS[key][1]

static func search(key: String,g) -> void:
	var flags: Dictionary = g.district.flags
	flags[OPEN[key]] = true
	match key:
		"terminal":
			if flags.has("disconnected"):
				g.say("Клемму я уже снял.")
			elif not armed(flags):
				g.say("Поздно. Сигналка уже сработала.")
			elif not g.pack.has("tools"):
				g.say("Гайка прикипела. Нужен ключ.")
			else:
				flags.disconnected = true
				g.say("Готово. Теперь можно открыть дверь.")
		"bed_box":
			g.say("Одни промасленные тряпки. Даже колесо сняли.")
		"wreck":
			if armed(flags):
				flags.alarm = true
				g.crowd.noise(g,true)
			if flags.has("brake"):
				g.say("Проводку выдрали. Эта уже не поедет.")
			elif g.pack.add("brake"):
				flags.brake = true
				g.say("В бардачке новый трос для мотоцикла.")
			else:
				g.say("Трос оставлю в бардачке. Рюкзак забит.")
		"donor":
			if flags.has("plugs"):
				g.say("Блок треснул. Больше тут брать нечего.")
			elif not g.pack.has("tools"):
				g.say("Свечи целы. Нужны ключи из мастерской.")
			elif g.pack.add("plugs"):
				flags.plugs = true
				g.say("Двигателю конец. А свечи ещё послужат.")
			else:
				g.say("Для свечей нужно место в рюкзаке.")
