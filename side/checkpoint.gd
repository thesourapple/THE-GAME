extends RefCounted

const Pack := preload("res://side/pack.gd")
const FILE := "user://road08-v1.bin"
const VERSION := 1
var visited := {}
var latest := {}
var toast := 0.0
# Automated scripts run in memory unless they explicitly opt into a test slot.
var path := "" if DisplayServer.get_name()=="headless" or OS.get_cmdline_args().has("--script") else FILE

func read_slot() -> bool:
	if path=="":
		return false
	for name in [path,path+".bak"]:
		if not FileAccess.file_exists(name):
			continue
		var handle := FileAccess.open(name,FileAccess.READ)
		if not handle or handle.get_length()<16 or handle.get_length()>1048576:
			continue
		var data = handle.get_var(false)
		if not data is Dictionary or data.get("version")!=VERSION:
			continue
		if not data.has_all(["key","visited","inside","room","pack","items","hp","x","ammo","doors","inspected","repair","flags","cars","target","actors","waves","used","serial","alarm"]):
			continue
		if not data.pack is Array or not data.actors is Array or data.actors.size()<4:
			continue
		var test := Pack.new()
		test.items = data.pack
		if not test.valid():
			continue
		var storage_ok := true
		if not data.get("storage",{}) is Dictionary:continue
		for id in data.get("storage",{}):
			if not data.storage[id] is Array:
				storage_ok = false
				break
			test.items = data.storage[id]
			if not test.valid():
				storage_ok = false
				break
		if not storage_ok:continue
		latest = data
		return true
	return false

func write_slot() -> bool:
	if path=="":
		return true
	var tmp := path+".tmp"
	var f := FileAccess.open(tmp,FileAccess.WRITE)
	if not f:return false
	f.store_var(latest,false)
	f.flush()
	var ok := f.get_error()==OK
	f.close()
	if not ok:return false
	var dir := DirAccess.open("user://")
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path+".bak") and dir.remove(path+".bak")!=OK:
			return false
		if dir.rename(path,path+".bak")!=OK:return false
	return dir.rename(tmp,path)==OK

func capture(g,key: String) -> void:
	if visited.has(key) or g.hero.hp<=0:
		return
	visited[key] = true
	var actors := []
	var storage := {}
	for id in g.lockers:
		storage[id] = g.lockers[id].items
	for e in [g.clerk,g.street,g.scavenger,g.lookout]:
		actors.append(actor_state(g,e,""))
	for room in g.crowd.groups:
		for e in g.crowd.groups[room]:
			actors.append(actor_state(g,e,room))
	latest = {
		"version":VERSION,"visited":visited,"key":key,"inside":g.inside,"room":g.district.room,
		"x":g.hero.position.x,"hp":g.hero.hp,"ammo":g.ammo,"pack":g.pack.items,
		"items":g.route.items,"serial":g.route.serial,"doors":g.door_open,"rooms_seen":g.rooms_seen,"inspected":g.inspected,"storage":storage,
		"repair":[g.repair.fitted,g.repair.level,g.repair.lowering,g.repair.open],
		"cars":g.district.fitted,"flags":g.district.flags,"target":g.district.target,
		"actors":actors,"waves":g.crowd.waves,"used":g.crowd.used,"alarm":g.crowd.alarm
	}.duplicate(true)
	toast = 2.3 if write_slot() else -3.0

func actor_state(g,e,room: String) -> Array:
	return [room,e.position.x,e.kind,e.hp,e.sleeping,e.awake,e.face,g.patrol.get(e,{})]

func restore(g) -> void:
	if latest.is_empty():
		g.restart(g.on_highway)
		return
	var data := latest.duplicate(true)
	g.restart(true,false,true)
	visited = data.visited
	toast = 0
	g.inside = data.inside
	g.district.room = data.room
	g.district.target = data.target
	g.district.flags = data.flags
	g.district.traffic.restore(g.district.flags)
	g.district.fitted = data.cars
	g.pack.items = data.pack
	for car in g.lockers:
		g.lockers[car].items = data.get("storage",{}).get(car,[])
	g.hero.hp = data.hp
	g.hero.has_knife = g.pack.has("knife")
	g.hero.armed = g.pack.has("gun")
	g.first_pick = not g.pack.items.is_empty()
	g.ammo = data.ammo
	g.combat.reserve = g.pack.amount("ammo")
	g.route.items = data.items
	g.route.serial = data.serial
	g.hero.position.x = data.x
	var visited_rooms = data.get("rooms_seen",{})
	g.station.restore(data.doors,visited_rooms if visited_rooms is Dictionary else {},data.x,g.inside)
	g.inspected = data.inspected
	g.repair.fitted = data.repair[0]
	g.repair.level = data.repair[1]
	g.repair.lowering = data.repair[2]
	g.repair.open = data.repair[3]
	g.repair.shutter = 1.0 if g.repair.open else 0.0
	g.hood_angle = 1.0 if g.inspected and not g.repair.engine_done() else 0.0
	g.crowd.clear()
	g.crowd.waves = data.waves
	g.crowd.used = data.used
	g.crowd.alarm = data.alarm
	var base := [g.clerk,g.street,g.scavenger,g.lookout]
	for i in data.actors.size():
		var row: Array = data.actors[i]
		var e = base[i] if i<4 else g.crowd.add(g,row[0],row[1],row[2])
		e.position.x = row[1]
		e.kind = row[2]
		e.hp = row[3]
		e.sleeping = row[4]
		e.awake = row[5]
		e.face = row[6]
		if not row[7].is_empty():
			g.patrol[e] = row[7]
		e.animate(0)
		if not e.hp:
			var hit = g.Impact.new(g.Impact.Zone.TORSO,e.point(e.pose.chest),Vector2.RIGHT)
			e.receive_impact(hit,Vector2(row[1]-49,row[1]+49))
			e.animate(1.6)
	g.select_actors()
	g.clear_doorway(data.x)
	g.protection = 1.25
	g.hero.animate(0,g.target())
	g.camera = g.camera_goal()
	g.note_left = 0
	g.redraw_stage()
