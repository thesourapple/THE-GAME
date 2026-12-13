extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var s=load("res://Clearing.tscn").instantiate()
	s.procedural=false # Reference layout for reproducible mechanics checks.
	root.add_child(s)
	s.set_physics_process(false)
	var dt=1.0/60
	var a=s.enemies[0]
	var b=s.enemies[1]
	var c=s.enemies[2]
	for i in 120:s._physics_process(dt)
	assert(not s.encounter.active and s.enemies.size()==3)
	a.pos=s.hero+Vector2(80,0)
	b.pos=s.hero+Vector2(40,0)
	assert(s.first_contact(s.hero,s.hero+Vector2(100,0),12)==b)
	s.fire_at(a.pos)
	for i in 3:s._physics_process(dt)
	assert(b.health==60 and a.health==100)
	a.pos=s.hero+Vector2(26,15)
	b.pos=s.hero+Vector2(26,-15)
	s.start_slash(s.hero+Vector2.RIGHT*60)
	for i in 8:s._physics_process(dt)
	assert(a.health==70 and b.health==10 and c.health==100)
	assert(a.phase=="pushed" and b.phase=="pushed")
	for i in 240:
		s.hurt=1.0 # Isolate crowd movement from player death.
		s._physics_process(dt)
	assert(s.encounter.marks.size()==2)
	var edge=s.encounter.marks[0]
	s.hero=edge
	for i in 66:s._physics_process(dt)
	assert(s.enemies.size()==4)
	s.hero=Vector2(315,160)
	for i in 10:s._physics_process(dt)
	assert(s.enemies.size()==5)
	for i in 180:
		s.hurt=1.0
		s._physics_process(dt)
	for e in s.enemies:
		assert(s.hero.distance_to(e.pos)>26.8)
		for other in s.enemies:
			if e!=other:assert(e.pos.distance_to(other.pos)>26.7)
	for e in s.enemies:
		while e.health>0:s.damage_beast(e,Vector2.RIGHT)
	for i in 68:s._physics_process(dt)
	assert(s.enemies.size()==8 and s.encounter.wave==2)
	for e in s.enemies:
		while e.health>0:s.damage_beast(e,Vector2.RIGHT)
	for i in 160:s._physics_process(dt)
	assert(s.encounter.clear_time>2.5 and s.stage==0)
	s.reset_room(false)
	s.encounter.active=true
	s.enemies[0].pos=s.hero+Vector2(28,0)
	s.enemies[1].pos=s.hero+Vector2(55,0)
	var follower=s.enemies[1]
	for i in 7:s._physics_process(dt)
	assert(s.enemies[0].phase=="prepare")
	assert(abs(follower.pos.y-s.hero.y)>8)
	for i in 23:s._physics_process(dt)
	assert(follower.phase!="approach")
	print("PASS group: idle, first hit, multi-slash, delayed reinforcement, blocked spawn, spacing, reset, flank")
	s.queue_free()
	await create_timer(.35).timeout
	quit()
