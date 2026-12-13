extends SceneTree

class Runner extends "res://clearing.gd":
	var input_dir := Vector2.ZERO
	func movement() -> Vector2:
		return input_dir

func _initialize():
	run.call_deferred()

func run():
	seed(123)
	var room=Runner.new()
	room.procedural=false # Reference layout for reproducible mechanics checks.
	root.add_child(room)
	room.set_physics_process(false)
	var speeds={}
	for i in 32:
		room.reset_room(true)
		var speed=room.enemies[0].speed
		assert(speed>=135 and speed<=145)
		speeds[speed]=true
	assert(speeds.size()>1)
	for speed in [135.0,140.0,145.0]:
		for stop in [0,10]:
			room.reset_room(true)
			var z=room.enemies[0]
			z.speed=speed
			z.pos=room.hero-Vector2(34,0)
			room.input_dir=Vector2.RIGHT
			for i in 120:
				var x=room.hero.x
				if i%15==0:room.fire_at(room.hero+Vector2(0,-100))
				room._physics_process(1.0/60)
				assert(abs(room.hero.x-x-130.0/60)<0.001)
				if z.phase=="prepare":break
			assert(z.phase=="prepare" and z.speed==speed)
			var at=z.pos
			for tick in 15:
				room.input_dir=Vector2.ZERO if tick<stop else Vector2.RIGHT
				room._physics_process(1.0/60)
				assert(z.pos==at)
				if tick<14:assert(room.combat.hp==100)
			assert(room.combat.hp==(100 if stop==0 else 75))
	print("PASS speed variation, full movement when firing, chase, 15th tick contact, running dodge and hesitation")
	for interval in [30]:
		seed(123)
		room.reset_room(false)
		var waypoints=[Vector2(100,80),Vector2(540,80),Vector2(540,276),Vector2(100,276)]
		var point=0
		for i in 1500:
			if room.hero.distance_to(waypoints[point])<4:point=(point+1)%4
			room.input_dir=room.hero.direction_to(waypoints[point])
			if i%interval==0:
				var closest=null
				for e in room.enemies:
					if e.health>0 and (closest==null or room.hero.distance_to(e.pos)<room.hero.distance_to(closest.pos)):
						closest=e
				if closest:room.fire_at(closest.pos)
			room._physics_process(1.0/60)
			if room.combat.hp==0 or room.encounter.clear_time>0:
				print("Moving: ",(i+1)/60.0," seconds, hp ",room.combat.hp," ammo ",room.ammo+room.combat.reserve)
				break
		assert(room.encounter.clear_time>0)
	room.queue_free()
	await create_timer(.4).timeout
	quit()
