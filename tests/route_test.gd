extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var s=load("res://Clearing.tscn").instantiate()
	root.add_child(s)
	s.set_physics_process(false)
	var dt=1.0/60
	s.combat.hp=50
	s.combat.reserve=7
	s.ammo=3
	for n in 3:
		var layout=s.encounter.layout
		assert(s.stage==n and not s.finished and s.hero==layout.start)
		assert(s.enemies.size()==layout.initial.size() and not s.encounter.active)
		for enemy in s.enemies:assert(enemy.pos.distance_to(s.hero)>100)
		s.hero=layout.exit
		s.encounter.active=true
		s._physics_process(dt)
		assert(not s.passage.busy())
		s.hero=layout.start
		for wave in layout.waves.size()+1:
			for e in s.enemies:
				while e.health>0:s.damage_beast(e,Vector2.RIGHT)
			for i in 70:s._physics_process(dt)
			if wave<layout.waves.size():
				assert(s.encounter.wave==wave+1)
				assert(s.enemies.filter(func(e):return e.health>0).size()==layout.waves[wave])
		for i in 180:s._physics_process(dt)
		assert(s.encounter.clear_time>2.5 and not s.passage.busy() and s.stage==n)
		s.hero=layout.exit
		s._physics_process(dt)
		assert(s.passage.busy())
		for i in 210:
			if not s.passage.busy():break
			s._physics_process(dt)
			if s.stage>n:assert(not s.encounter.active)
		assert(not s.passage.busy())
		assert(s.combat.hp==50 and s.ammo==3 and s.combat.reserve==7)
	assert(s.finished)
	var key=InputEventKey.new()
	key.keycode=KEY_ENTER
	key.pressed=true
	s._unhandled_input(key)
	assert(s.stage==0 and not s.finished and s.combat.hp==100 and s.combat.reserve==24 and s.ammo==6)
	print("PASS three glades, waves, gated exit, inventory, ending and restart")
	s.queue_free()
	await create_timer(.35).timeout
	quit()
