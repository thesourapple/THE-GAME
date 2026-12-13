extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var s=load("res://Clearing.tscn").instantiate()
	s.procedural=false # Reference layout for reproducible mechanics checks.
	root.add_child(s)
	s.set_physics_process(false)
	seed(173)
	var dt=1.0/60
	for n in 3:
		s.stage=n
		s.enter_glade()
		var t=s.terrain
		var layout=s.encounter.layout
		print(layout.title," obstacles ",t.centers," spawns ",s.enemies.map(func(e):return e.pos))
		assert(t.centers.size()==layout.pines.size()+layout.rocks.size()+layout.stumps.size())
		assert(t.clear(t.trail,s.hero,27.5))
		assert(t.clear(layout.exit,s.passage.outside(layout.exit,layout.outward()),27.5))
		assert(t.waypoint(s.hero,layout.exit)!=s.hero)
		assert(s.enemies.size()==layout.initial.size())
		for edge in layout.edges:
			assert(t.clear(edge,edge,14) and t.waypoint(edge,s.hero)!=edge)
		for e in s.enemies:
			assert(t.distance(e.pos,t.trail,s.hero)>=180)
			assert(t.clear(e.pos,e.pos,14))
		for p in [s.hero,t.trail,t.centers[0]]:
			assert(t.safe(t.spawn(p,s.enemies),s.enemies))
		for i in t.centers.size():
			var c=t.ground_center(i)
			var a=c-Vector2(44,0)
			var b=c+Vector2(44,0)
			s.enemies.clear()
			if n==0:
				for side in [Vector2.UP,Vector2.DOWN]:
					for slide in [true,false]:
						s.hero=c+side*35
						s.move_hero(-side*70,slide)
						var feet=s.hero+t.FEET
						var base=t.centers[i]+t.BASE
						assert(abs((feet-base).dot(side)-(t.radius(i)+t.BODY)*0.5)<0.01)
						assert(t.clear(s.hero,s.hero,t.BODY))
						var at=s.hero
						s.move_hero(-side*4,slide)
						assert(at.distance_to(s.hero)<0.001)
						s.move_hero(side*6,slide)
						assert(abs(at.distance_to(s.hero)-6)<0.001)
			s.hero=a
			s.move_hero(Vector2(114,0),false)
			assert(abs(s.hero.distance_to(c)-t.radius(i)-t.BODY)<0.01)
			s.hero=a
			s.spawn_enemy(b)
			var z=s.enemies[0]
			for tick in 110:
				s.update_beast(z,dt)
				assert(t.clear(z.pos,z.pos,t.BODY))
				if z.phase=="prepare":break
			if z.phase!="prepare":print("stuck ",n,i,z.pos)
			assert(z.phase=="prepare")
		s.enter_glade()
		var reached={}
		for tick in 360:
			for z in s.enemies:
				s.update_beast(z,dt)
				if z.phase=="prepare":reached[z]=true
			s.resolve_spacing()
			for z in s.enemies:assert(t.clear(z.pos,z.pos,t.BODY))
			if reached.size()==s.enemies.size():break
		print("Attackers in position ",reached.size())
		assert(reached.size()==s.enemies.size())
	s.reset_room(false)
	s.enemies.clear()
	s.hero=Vector2(250,221)
	s.spawn_enemy(Vector2(374,221))
	s.fire_at(s.enemies[0].pos)
	for i in 9:s._physics_process(dt)
	assert(s.bullets.is_empty() and s.enemies[0].health==100)
	print("PASS safe trail, clear gates, spawns, cover, roll, routes and crowd")
	s.queue_free()
	await create_timer(.4).timeout
	quit()
