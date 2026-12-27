extends RefCounted

# Gear remains on the road until taken. A carried part is fitted only at
# the end of its hold, so cancelling an action never costs a resource.
const PARTS := ["fuel","filter","battery"]
const FIT := {"pour":"fuel","fit_filter":"filter","fit_battery":"battery"}
const LABELS := {
	"pour":"Залить бензин в бак", "fit_filter":"Поставить топливный фильтр",
	"fit_battery":"Подключить аккумулятор", "release":"Спустить подъёмник вручную",
	"chain":"Поднять ворота за цепь", "depart":"Завести пикап и уехать"
}
const SECONDS := {"pour":1.25,"fit_filter":0.78,"fit_battery":1.0,"release":0.64,"chain":1.28,"depart":0.83}
const LIFT_TIME := 1.85
const LEAVE_TIME := 6.4
const SWITCH_VIEW := 1.74
const GARAGE_CAM := 1544.0

var targets := {}
var fitted := {}
var lowering := false
var level := 0.0
var open := false
var shutter := 0.0
var leaving := false
var time := 0.0

func _init(anchors: Dictionary) -> void:
	for action_id in LABELS:
		targets[action_id] = anchors[action_id]

func collected(key: String, g) -> bool:
	return fitted.has(key) or g.pack.has(key)

func complete() -> bool:
	return fitted.size()==PARTS.size()

func engine_done() -> bool:
	return fitted.has("filter") and fitted.has("battery")

func action(g) -> String:
	if not g.inside or not g.inspected or g.climbing or leaving or lowering:
		return ""
	var x: float = g.hero.position.x
	if g.on_lift:
		for key in FIT:
			var part: String = FIT[key]
			if not collected(part,g) or fitted.has(part) or (part!="fuel" and not g.pack.has("tools")):
				continue
			if (key=="pour" and absf(x-targets.pour.x)<=20) or (key!="pour" and x>=g.HOOD-9):
				return key
	elif complete():
		if level==0 and absf(x-targets.release.x)<=19:
			return "release"
		if level==1 and not open and absf(x-targets.chain.x)<=18:
			return "chain"
		if open and absf(x-targets.depart.x)<=21:
			return "depart"
	return ""

func objective(g) -> String:
	if complete():
		if g.on_lift or g.climbing:
			return "Пикап готов   ·   Спуститься по лестнице"
		if not g.inside:
			return "Вернуться в мастерскую"
		if level==0:
			return "Опустить пикап с подъёмника"
		if lowering:
			return "Подъёмник опускается"
		if not open:
			return "Поднять ворота вручную"
		return "Сесть за руль и уехать"
	var need := PackedStringArray()
	for key in PARTS:
		if not collected(key,g):
			need.append({"fuel":"бензин","filter":"фильтр","battery":"аккумулятор"}[key])
	if not engine_done() and not g.pack.has("tools"):
		need.append("ключи")
	if need.size()>0:
		return "Найти   ·   "+", ".join(need)
	if not g.inside:
		return "Всё собрано   ·   Вернуться в мастерскую"
	if engine_done():
		return "Заправить пикап"
	if not fitted.has("fuel"):
		return "Заправить и починить пикап"
	if fitted.has("filter"):
		return LABELS.fit_battery
	if fitted.has("battery"):
		return LABELS.fit_filter
	return "Установить фильтр и аккумулятор"

func directions(g) -> String:
	var x: float = g.hero.position.x
	for id in PARTS+["tools"]:
		if g.pack.has(id) or fitted.has(id) or (id=="tools" and engine_done()):
			continue
		var car: String = g.stored_at(id)
		if car!="":
			return "Заглянуть в багажник   ·   "+g.district.CARS[car]
	if not g.inside:
		if complete() or (PARTS.all(func(k): return collected(k,g)) and (engine_done() or g.pack.has("tools"))):
			return "Служебный вход   →" if x<g.SERVICE else "←   Служебный вход"
		var best := INF
		var label := ""
		for key in PARTS:
			if collected(key,g):
				continue
			var dx := INF
			var on_ground := false
			for row in g.route.items.values():
				if row[3]=="road" and row[4]==key and absf(row[0].x-x)<absf(dx):
					dx = row[0].x-x
					on_ground = row[1].begins_with("Взять  ·")
			if absf(dx)<best:
				best = absf(dx)
				var where: String = {"fuel":"Канистра у колонок","filter":"Фильтр у фургона","battery":"Аккумулятор у генератора"}[key]
				if on_ground:where = g.Pack.GOODS[key][0]+" на дороге"
				label = "←   "+where if dx<0 else where+"   →"
		return label if label!="" else "К мастерской   ·   Проверьте журнал"
	if not engine_done() and not g.pack.has("tools") and not g.on_lift:
		return "←   Набор ключей у ворот" if x>g.station.anchors.tools.x else "Набор ключей у ворот   →"
	if g.on_lift:
		if not engine_done() and not g.pack.has("tools"):
			return "Спуститься за ключами   ·   К лестнице"
		if not engine_done() and ((collected("filter",g) and not fitted.has("filter")) or (collected("battery",g) and not fitted.has("battery"))):
			return "К капоту   →"
		if not fitted.has("fuel") and collected("fuel",g):
			return "К лючку бака   →" if x<targets.pour.x else "←   К лючку бака"
		return "Пробел и S    Спуститься" if absf(x-g.LADDER)<22 else "←   К лестнице"
	if complete():
		var key := "release" if level==0 else ("depart" if open else "chain")
		var label: String = {"release":"Рычаг на стойке","chain":"Цепь у ворот","depart":"Дверь водителя"}[key]
		return "←   "+label if x>targets[key].x else label+"   →"
	if PARTS.any(func(k): return collected(k,g) and not fitted.has(k)):
		if absf(x-g.LADDER)<22:
			return "Пробел и W    Подняться к пикапу"
		return "←   К лестнице" if x>g.LADDER else "К лестнице   →"
	return "К служебному выходу   →" if x<g.station.anchors.bay_exit.x else "←   К служебному выходу"

func activate(key: String,g) -> void:
	if key!=action(g):
		return
	g.sound("loaded",-7)
	if FIT.has(key):
		if not g.pack.spend(FIT[key]):
			return
		fitted[FIT[key]] = true
		if complete():
			g.say("Готово. Теперь бы опустить его.",2.4)
		else:
			g.say({"pour":"Бензин залит.","fit_filter":"Фильтр на месте.","fit_battery":"Клеммы закреплены."}[key],1.6)
	elif key=="release":
		g.gunfire.clear()
		lowering = true
		g.sound("roll",-9)
	elif key=="chain":
		open = true
		shutter = 1.0
	elif key=="depart":
		g.district.ending = "pickup"
		depart(g)

func depart(g) -> void:
	leaving = true
	g.hero.visible = false
	g.look.cancel()
	g.bullets.clear()
	g.sparks.clear()
	g.gunfire.clear()
	g.note_left = 0
	g.focus = false
	g.aiming = false
	g.speed = 0
	g.sound("strike",-9)
	if g.motor:
		g.motor.volume_db = -17
		g.motor.pitch_scale = 0.62
		g.motor.play()

func update(g,dt: float) -> void:
	if lowering:
		level = move_toward(level,1,dt/LIFT_TIME)
		if level==1:
			lowering = false
			g.sound("strike",-9)
	var progress: float = g.hold_sec/SECONDS.chain if g.holding=="chain" else 0.0
	var last := floori(shutter*5)
	shutter = move_toward(shutter,1.0 if open else progress,dt*1.7)
	if last!=floori(shutter*5):
		g.sound("click",-15)

func ride(g,dt: float) -> void:
	var before := time
	time = minf(time+dt,LEAVE_TIME)
	if before<0.5 and time>=0.5:
		g.sound("loaded",-9)
	g.fade = smoothstep(1.26,SWITCH_VIEW,time)*(1-smoothstep(SWITCH_VIEW,2.27,time))
	if before<SWITCH_VIEW and time>=SWITCH_VIEW:
		g.inside = false
		g.district.room = ""
		g.camera = origin_x(g)-110
		for actor in g.foes:
			actor.visible = false
		g.foes.clear()
	if time>=SWITCH_VIEW:
		g.camera = origin_x(g)-110+maxf(0,road_x(g)-origin_x(g)-76)*0.64
	if g.motor:
		g.motor.pitch_scale = 0.71+0.18*sin(time*29)*maxf(0,1-time*1.8)+0.65*smoothstep(2.45,4.8,time)
		g.motor.volume_db = -15+8*smoothstep(0.1,1,time)-40*smoothstep(5.25,6.4,time)
	if g.forest:
		g.forest.volume_db = lerpf(-19,-9,smoothstep(1.6,2.65,time))
	if time>=LEAVE_TIME:
		g.finished = true
		if g.motor:
			g.motor.stop()
	g.redraw_stage()

func origin_x(g) -> float:
	return g.district.DIST.get(g.district.ending,GARAGE_CAM+110)

func road_x(g) -> float:
	var t := maxf(0.0,time-2.55)
	return origin_x(g)+51.0*t*t
