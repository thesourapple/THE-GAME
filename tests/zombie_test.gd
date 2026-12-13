extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var scene = load("res://Clearing.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.reset_room(true)
	var frames = 0
	var eyes = 0
	for action in scene.zombie.poses:
		var rows = scene.zombie.poses[action]
		for r in rows.size():
			var base = scene.original_frames[action][r]
			assert(rows[r].size()==base.size())
			for i in rows[r].size():
				var src = base[i].get_image()
				var dst = rows[r][i].get_image()
				assert(src.get_size()==dst.get_size())
				var whites = 0
				for y in src.get_height():
					for x in src.get_width():
						assert(src.get_pixel(x,y).a==dst.get_pixel(x,y).a)
						if dst.get_pixel(x,y)==Color.WHITE:
							assert(src.get_pixel(x,y)==Color("#4e0400"))
							whites+=1
				var expected = 2 if r<2 and action!="death" else 0
				assert(whites==expected, "%s row %d frame %d white count %d" % [action,r,i,whites])
				eyes+=whites
				frames+=1
	print("Zombie silhouettes: ",frames,", white eye pixels: ",eyes)
	var dt = 1.0/60
	scene.hero=Vector2(250,170)
	for angle in 96:
		scene.enemies[0].pos=scene.hero+Vector2.RIGHT.rotated(TAU*angle/96.0)*90.0
		scene.enemies[0].phase="approach"
		for i in 120:
			scene.update_beast(scene.enemies[0],dt)
			if scene.enemies[0].phase!="approach":
				break
		assert(scene.enemies[0].phase=="prepare", "Stuck on approach from angle %d" % angle)
		assert(abs(scene.hero.distance_to(scene.enemies[0].pos)-28.0)<0.01)
	scene.enemies[0].phase="approach"
	scene.enemies[0].pos=Vector2(278,170)
	scene.update_beast(scene.enemies[0],dt)
	assert(scene.enemies[0].phase=="prepare")
	for i in 14:
		scene.update_beast(scene.enemies[0],dt)
	assert(scene.enemies[0].phase=="strike" and scene.hurt==0)
	for i in 10:
		scene.update_beast(scene.enemies[0],dt)
	assert(scene.hurt>0 and scene.blood.drops.size()==17)
	scene.enemies[0].phase="approach"
	scene.hurt=0
	scene.update_beast(scene.enemies[0],dt)
	scene.hero+=Vector2.DOWN*55
	for i in 42:
		scene.update_beast(scene.enemies[0],dt)
	assert(scene.hurt==0 and scene.blood.drops.size()==17)
	# Retreat straight back after the windup. The head reaches 42 units.
	for gap in [41.0,43.0]:
		scene.hero=scene.enemies[0].pos+Vector2.LEFT*28
		scene.enemies[0].phase="approach"
		scene.hurt=0
		scene.update_beast(scene.enemies[0],dt)
		scene.hero=scene.enemies[0].pos+Vector2.LEFT*gap
		for i in 42:
			scene.update_beast(scene.enemies[0],dt)
		assert((scene.hurt>0)==(gap<42.0))
	for i in 3:
		scene.damage_beast(scene.enemies[0],Vector2.RIGHT)
	assert(scene.enemies[0].phase=="dead" and scene.zombie.corpses.size()==1)
	var body = scene.zombie.corpses.front()
	assert(body.end.x>body.start.x and not body.pixels.is_empty())
	for i in 60:
		scene.zombie.tick(dt)
		scene.blood.tick(dt)
	assert(scene.blood.drops.is_empty() and not scene.blood.stains.is_empty())
	assert(scene.zombie.corpses.size()==1)
	for i in 300:
		scene.zombie.tick(dt)
		scene.blood.tick(dt)
	assert(scene.blood.stains.is_empty() and scene.zombie.corpses.is_empty())
	print("Headbutt contact, sidestep, death, blood and ash cleanup passed")
	scene.queue_free()
	await create_timer(0.4).timeout
	quit()
