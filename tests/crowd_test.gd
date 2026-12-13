extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var room=load("res://Clearing.tscn").instantiate()
	root.add_child(room)
	room.set_physics_process(false)
	var dt=1.0/60
	room.reset_room(true) # Isolate crowd steering on an empty field.
	room.hero=Vector2(320,174)
	for speed in [135,145]:
		room.enemies.clear()
		room.spawn_enemy(room.hero+Vector2(220,0))
		var runner=room.enemies[0]
		runner.speed=speed
		for i in 60:room.update_beast(runner,dt)
		assert(abs(runner.pos.x-(540-speed))<0.01)
		assert(abs(runner.step-3.0)<0.01)
	var failed=0
	for n in 40:
		seed(710+n)
		room.enemies.clear()
		var ray=Vector2.from_angle(n*TAU/40)
		for i in 5:
			room.spawn_enemy(room.hero+ray*(28+i*27))
		var reached={}
		for tick in 150:
			for z in room.enemies:
				room.update_beast(z,dt)
				if z.phase=="prepare":reached[z]=true
			room.resolve_spacing()
			if tick==8:
				assert(room.enemies[0].phase=="prepare")
				assert(abs((room.enemies[1].pos-room.hero).cross(ray))>9)
			if reached.size()==5:break
		if reached.size()<5:failed+=1
	print("Crowd line failures ",failed," / 40")
	assert(failed==0)
	print("PASS crowd, independent cadence, immediate sidestep and five attackers")
	room.queue_free()
	await create_timer(0.4).timeout
	quit()
