extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var s=load("res://Clearing.tscn").instantiate()
	s.procedural=false # Reference layout for reproducible mechanics checks.
	root.add_child(s)
	current_scene=s
	s.set_physics_process(false)
	var dt=1.0/60
	s.reset_room(false)
	assert(s.hero.x<0)
	for i in 140:s._physics_process(dt)
	assert(s.hero==s.route[0].start and not s.encounter.active and not s.passage.busy())
	var first=s.route[0]
	var second=s.route[1]
	var old_exit=first.exit
	var old_start=second.start
	var mid=Vector2(320,170)
	for d in [Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN,Vector2.UP]:
		first.exit=mid+d*(288 if d.x!=0 else 115)
		second.start=mid-d*(252 if d.x!=0 else 85)
		s.reset_room(false)
		s.passage=s.Passage.new()
		s.enemies.clear()
		s.encounter.active=true
		s.encounter.wave=2
		s.encounter.clear_time=1
		s.hero=first.exit
		s._physics_process(dt)
		assert(s.passage.direction==d and s.passage.busy())
		var crossed=false
		var entered=false
		var paused=0
		for i in 240:
			if not s.passage.busy():break
			var old=s.hero
			var n=s.stage
			s._physics_process(dt)
			if s.stage==n:assert((s.hero-old).dot(d)>=0)
			if s.stage==0 and (s.hero-mid).dot(d)>(320 if d.x!=0 else 190):crossed=true
			if s.stage==1:
				assert(not s.encounter.active)
				if (s.hero-mid).dot(d)<(-320 if d.x!=0 else -190):entered=true
				if s.hero==second.start:paused+=1
		assert(crossed and entered and paused>=22 and not s.passage.busy())
	first.exit=old_exit
	second.start=old_start
	print("PASS opening, four gate directions, border crossing, safe arrival and pause")
	s.queue_free()
	await create_timer(.35).timeout
	quit()
