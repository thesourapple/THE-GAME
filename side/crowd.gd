extends RefCounted

# The same physical entrances are used for the warning and the emergence.
const PORTS := {"road":[1240,1980,2450,3200,3990,4780,5240],"market":[108,652],"plant":[127,625],"garage":[490]}
var groups := {}
var used := {}
var waves := {}
var alarm := 0.0

func add(g,room: String,x: float,kind: int):
	var e = g.new_infected(g.Enemies.by_id(kind))
	e.place(x,g.FLOOR_Y)
	e.visible = room==g.area()
	if not groups.has(room):
		groups[room] = []
	groups[room].append(e)
	e.animate(0)
	return e

func clear() -> void:
	for list in groups.values():
		for actor in list:
			actor.visible = false
			actor.queue_free()
	groups.clear()
	used.clear()
	waves.clear()
	alarm = 0

func reset(g) -> void:
	clear()
	for pair in [["road",2870,3180],["road",3485,3955],["road",4460,4810],["road",4930,5200],["market",220,552],["plant",202,582],["garage",320,463]]:
		var room: String = pair[0]
		var n := randi_range(1,2) if room=="road" else (randi_range(0,1) if room=="garage" else randi_range(2,4))
		for i in n:
			var x := lerpf(pair[1],pair[2],(i+randf_range(0.2,0.8))/n)
			add(g,room,x,g.Enemies.random_id())

func select(g) -> void:
	for key in groups:
		for e in groups[key]:
			e.visible = key==g.area()
			if e.visible:
				g.foes.append(e)

func suspend(g) -> void:
	for e in g.foes:
		if e.collapse and not e.collapse.settled:
			e.animate(1.6)
		if e.hp>0 and e.awake:
			e.awake = false
			e.rising = 0
			e.alert = 0
			e.windup = -1
			e.hurt = 0
			e.impact = null
			e.travel = 0
			e.push = 0
			g.patrol[e] = {"home":e.position.x,"goal":e.position.x+40,"time":2.0}

func noise(g,loud := false) -> void:
	if not g.on_highway:
		return
	var room: String = "road" if g.inside else g.area()
	var x: float = g.ENTRY if g.inside else g.hero.position.x
	if not PORTS.has(room):
		return
	if loud:
		alarm = 3.6
		for e in g.foes:
			if e.hp>0 and absf(x-e.position.x)<410:
				g.wake(e)
	var source: int = PORTS[room][0]
	for port in PORTS[room]:
		if absf(port-x)<absf(source-x):
			source = port
	var id := room+str(source)
	if used.has(id) or waves.has(room):
		if loud and waves.has(room):
			waves[room].left = maxi(waves[room].left,4)
		return
	used[id] = true
	waves[room] = {"at":source,"wait":3.3 if loud else 4.8,"left":4 if loud else randi_range(2,3)}
	if g.inside:
		g.say("Снаружи услышали выстрел. У колонок движение.",3.0)

func tick(g,dt: float) -> void:
	var room: String = g.area()
	if alarm>0 and room=="road":
		var old := int(alarm*4)
		alarm = maxf(0,alarm-dt)
		if int(alarm*4)!=old:
			g.sound("alarm",-9)
	if not waves.has(room):
		return
	var wave: Dictionary = waves[room]
	wave.wait -= dt
	if wave.wait>0:
		return
	# Never materialise on top of an actor. A blocked entrance stays marked.
	var at: float = wave.at
	if absf(at-g.hero.position.x)<87 or g.foes.any(func(e): return e.hp>0 and absf(e.position.x-at)<23):
		wave.wait = 0.25
		return
	var actor = add(g,room,at,g.Enemies.random_id())
	actor.rising = 0.78
	actor.sleeping = false
	g.foes.append(actor)
	g.wake(actor)
	wave.left -= 1
	wave.wait = 1.35
	if wave.left<=0:
		waves.erase(room)

func siren() -> AudioStreamWAV:
	var wave := AudioStreamWAV.new()
	wave.mix_rate = 22050
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	var samples := PackedByteArray()
	samples.resize(8820)
	for i in 4410:
		var t := i/22050.0
		var phase := TAU*(460*t+620*t*t)
		var amp := minf(1,t*60)*minf(1,(0.2-t)*22)
		samples.encode_s16(2*i,int(amp*(sin(phase)*10500+sin(phase*2)*3500)))
	wave.data = samples
	return wave
