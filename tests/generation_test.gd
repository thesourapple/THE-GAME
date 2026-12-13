extends SceneTree

const Clearing := preload("res://clearing.gd")
const Generator := preload("res://rooms/generator.gd")
func _initialize():
	run.call_deferred()

func run():
	var room=load("res://Clearing.tscn").instantiate()
	root.add_child(room)
	room.set_physics_process(false)
	room.reset_room(false,334455)
	var shapes=signature(room)
	var key=InputEventKey.new()
	key.physical_keycode=KEY_F6
	key.pressed=true
	room.combat.hp=0
	room._unhandled_input(key)
	assert(room.combat.hp==100 and shapes==signature(room))
	key.physical_keycode=KEY_F7
	room._unhandled_input(key)
	assert(room.route_number!=334455 and shapes!=signature(room))
	key.physical_keycode=KEY_F2
	room._unhandled_input(key)
	assert(room.solo and room.terrain.centers.is_empty() and room.enemies.size()==1)
	room._unhandled_input(key)
	assert(not room.solo and room.generator.maps.size()==3)
	room.enemies.clear()
	var gen=Generator.new()
	var started=Time.get_ticks_msec()
	var directions={}
	var used={}
	var count=100
	for n in count:
		var code=100000+n*5381
		var route=gen.generate(Clearing.TEMPLATES,code)
		if gen.maps.size()!=3:print("Fallback route ",code)
		assert(gen.maps.size()==3)
		var travel=Vector2.RIGHT
		for i in 3:
			var g=route[i]
			var t=gen.maps[i]
			var side=g.outward()
			assert(side!=-travel and t.inside(g.start) and t.inside(g.exit))
			assert(t.inside(g.start+travel*8))
			assert(t.waypoint(g.start,g.exit)!=g.start)
			assert(t.clear(t.trail,g.start,26))
			assert(t.clear(g.exit,gen.passage.outside(g.exit,side,g),26))
			for p in g.initial:
				assert(t.inside(p) and t.safe(p,[]))
			for p in g.edges:
				assert(t.inside(p) and t.clear(p,p,14) and t.waypoint(p,g.start)!=p)
			for id in t.graph.get_point_ids():
				assert(t.inside(t.graph.get_point_position(id)))
			# Walk the computed path using the same collision code as WASD.
			room.terrain=t
			room.hero=g.start
			for step in 420:
				if room.hero.distance_to(g.exit)<12:break
				var target=t.waypoint(room.hero,g.exit)
				room.move_hero(room.hero.move_toward(target,room.HERO_SPEED/60.0)-room.hero,true)
				assert(t.inside(room.hero) and t.clear(room.hero,room.hero,t.BODY))
			if room.hero.distance_to(g.exit)>=12:print("Blocked ",code," ",i," ",room.hero," to ",g.exit)
			assert(room.hero.distance_to(g.exit)<12)
			directions[side]=true
			used[str(g.start,g.exit,g.initial,g.cuts)]=true
			travel=side

	print("PASS ",used.size()," glades in ",Time.get_ticks_msec()-started," ms ",directions)
	assert(used.size()==3*count and directions.size()==4)
	room.queue_free()
	await create_timer(.4).timeout
	quit()

func signature(room):
	var result=[]
	for g in room.route:
		result.append([g.left,g.right,g.cuts,g.start,g.exit,g.initial,g.edges,g.rocks,g.pines,g.stumps])
	for e in room.enemies:result.append(e.speed)
	return result
