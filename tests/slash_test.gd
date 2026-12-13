extends SceneTree

const DT := 1.0/60
var s

func _initialize():
	run.call_deferred()

func advance(ticks: int) -> void:
	for i in ticks:
		s._physics_process(DT)

func reset_enemy(ray: Vector2, distance: float) -> void:
	s.enemies[0].pos=s.hero+ray*distance
	s.enemies[0].phase="prepare"
	s.enemies[0].timer=0.46
	s.enemies[0].target_dir=-ray
	s.hit_pause=0
	s.swing=0
	s.hurt=0
	s.enemies[0].health=100
	s.enemies[0].flash=0

func run() -> void:
	s=load("res://Clearing.tscn").instantiate()
	root.add_child(s)
	s.set_physics_process(false)
	s.reset_room(true)
	s.hero=Vector2(300,170)
	var home: Vector2=s.hero
	# Verify collision, center-to-center reach and both edges of the arc.
	for i in 64:
		var ray := Vector2.from_angle(i*TAU/64.0)
		reset_enemy(ray,40)
		s.move_hero(ray*100,false)
		assert(abs(s.hero.distance_to(s.enemies[0].pos)-27.0)<0.001)
		assert((s.hero-s.enemies[0].pos).dot(ray)<0)
		s.hero=home
		assert(s.slash.connects(ray*36.0,ray))
		assert(not s.slash.connects(ray*36.1,ray))
		for side in [-1,1]:
			assert(s.slash.connects(ray.rotated(1.25*side)*32,ray))
			assert(not s.slash.connects(ray.rotated(1.27*side)*32,ray))
		assert(not s.slash.connects(-ray*25,ray))
	print("PASS 64 directions, contact and cone boundaries")
	for i in 8:
		var ray := Vector2.from_angle(TAU*i/8)
		reset_enemy(ray,36)
		s.start_slash(s.enemies[0].pos)
		var initial: Vector2=s.enemies[0].pos
		advance(7)
		assert(s.enemies[0].health==100)
		s.start_slash(home-ray*80)
		assert(s.swing_dir.dot(ray)>0.999)
		advance(1)
		assert(s.enemies[0].phase=="pushed" and s.enemies[0].health==70 and s.hit_pause>0)
		assert(s.enemies[0].push_from.distance_to(initial)<0.001)
		assert(s.enemies[0].push_to.distance_to(initial+ray*19)<0.001)
		advance(16)
		assert(s.enemies[0].pos.distance_to(initial+ray*19)<0.01)
		advance(12)
		assert(s.swing==0 and s.enemies[0].health==70 and s.hurt<=0)
	print("PASS 8 hit directions, contact tick, interrupted windup, single damage, push")
	reset_enemy(Vector2.RIGHT,36.1)
	s.start_slash(s.enemies[0].pos)
	advance(23)
	assert(s.enemies[0].health==100 and s.hit_pause==0)
	reset_enemy(Vector2.LEFT,28)
	s.start_slash(home+Vector2.RIGHT*60)
	advance(23)
	assert(s.enemies[0].health==100)
	s.roll=s.ROLL_DURATION
	s.start_slash(s.enemies[0].pos)
	assert(s.swing==0)
	s.roll=0
	reset_enemy(Vector2.RIGHT,28)
	s.start_slash(s.enemies[0].pos)
	advance(4)
	var key := InputEventKey.new()
	key.physical_keycode=KEY_SPACE
	key.pressed=true
	s._unhandled_input(key)
	assert(s.swing==0 and s.roll>0)
	advance(20)
	assert(s.enemies[0].health==100)
	s.hero=home
	s.cooldown=0
	print("PASS miss, rear target, roll lock and cancellation")
	reset_enemy(Vector2.RIGHT,28)
	s.enemies[0].health=1
	s.start_slash(s.enemies[0].pos)
	advance(8)
	assert(s.enemies[0].phase=="dead" and s.zombie.corpses.size()==1)
	var c: Dictionary=s.zombie.corpses[0]
	assert(c.has("head") and c.has("body") and c.head_end.x>c.end.x+30)
	assert(c.pixels.size()>100)
	advance(42)
	assert(s.enemies[0].phase=="dead" and not s.blood.stains.is_empty())
	advance(31)
	assert(s.enemies[0].phase=="approach" and s.enemies[0].health==100 and s.zombie.corpses.size()==1)
	s.zombie.tick(4.4)
	assert(s.zombie.corpses.is_empty())
	for corner in [Vector2(22,52),Vector2(618,52),Vector2(22,301),Vector2(618,301)]:
		var ray := home.direction_to(corner)
		s.hero=corner-ray*28
		reset_enemy(ray,28)
		s.damage_beast(s.enemies[0],ray,true)
		s.update_beast(s.enemies[0],0.25)
		assert(s.enemies[0].pos.is_equal_approx(corner))
		s.zombie.finish(corner,ray)
		var piece: Dictionary=s.zombie.corpses.back()
		assert(piece.head_end.distance_to(piece.end)>24)
		assert(Rect2(0,0,640,325).has_point(piece.head_end))
	s.zombie.tick(5)
	s.zombie.kill(home,Vector2.LEFT)
	assert(not s.zombie.corpses.back().has("head"))
	print("PASS knife finisher, respawn, ash cleanup, wall limits and normal death")
	s.queue_free()
	await create_timer(0.4).timeout
	quit()
