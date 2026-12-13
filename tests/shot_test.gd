extends SceneTree
func _initialize():
	var s=load("res://Clearing.tscn").instantiate()
	root.add_child(s)
	call_deferred("run",s)
func run(s):
	s.set_physics_process(false)
	s.reset_room(true)
	var tex = s.PISTOL.get_image()
	var toned = s.dark_pistol.get_image()
	for y in tex.get_height():
		for x in tex.get_width():
			assert(tex.get_pixel(x,y).a==toned.get_pixel(x,y).a)
	for i in 72:
		s.ammo=6
		s.aim=Vector2.from_angle(i*TAU/72)
		s.walk_cycle=float(i%6)/3.0
		s.moving=i%2==0
		s.update_hand()
		var point=s.hero+s.aim*90
		var pose=s.weapon_pose(s.aim,0,0)
		s.fire_at(point)
		assert(s.ammo==5 and s.bullets.size()==1)
		var b=s.bullets.pop_back()
		assert(b.p.distance_to(pose.tip)<0.001)
		assert(abs((point-b.p).cross(b.v.normalized()))<0.001)
		assert(is_equal_approx(b.v.length(),530.0))
	s.moving=false
	s.ammo=1
	s.enemies[0].pos=s.hero+Vector2.RIGHT*24
	s.fire_at(s.enemies[0].pos)
	assert(s.reload_time>0 and s.ammo==0)
	s._physics_process(1.0/60)
	assert(s.enemies[0].health==60 and s.bullets.size()==0)
	s.roll_dir=Vector2.RIGHT
	s.roll=s.ROLL_DURATION
	var click=InputEventMouseButton.new()
	click.pressed=true
	click.button_index=MOUSE_BUTTON_LEFT
	s.ammo=2
	s.reload_time=0
	s._unhandled_input(click)
	assert(s.ammo==2 and s.bullets.is_empty())
	s.reload_gun()
	for i in 56:s._physics_process(1.0/60)
	assert(s.ammo==6 and s.roll==0)
	print("PASS gun alpha, 72 rays, muzzle, close contact, roll lock, reload")
	for voice in s.voices:voice.stop()
	s.queue_free()
	await create_timer(.35).timeout
	quit()
