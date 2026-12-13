extends SceneTree
var s
func _initialize():
	run.call_deferred()
func step(count):
	for i in count:s._physics_process(1.0/60)
func run():
	s=load("res://Clearing.tscn").instantiate()
	s.procedural=false # Reference layout for reproducible mechanics checks.
	root.add_child(s)
	s.set_physics_process(false)
	s.ammo=4
	s.reload_gun()
	step(41)
	assert(s.ammo==6 and s.combat.reserve==22)
	s.ammo=0
	s.combat.reserve=1
	step(42)
	assert(s.ammo==1 and s.combat.reserve==0)
	s.fire_at(Vector2(20,180))
	s.fire_at(Vector2(20,180))
	assert(s.ammo==0 and s.bullets.size()==1 and s.reload_time==0)
	s.reset_room(true)
	s.combat.reserve=0
	s.ammo=0
	var e=s.enemies[0]
	e.pos=s.hero+Vector2(30,0)
	for expected in [70,25,0]:
		s.start_slash(e.pos)
		step(8)
		assert(e.health==expected)
		if expected>0:step(26)
	assert(s.combat.drops.size()==1 and s.ammo==0)
	step(78)
	assert(s.combat.drops.is_empty() and s.ammo==2 and s.combat.reserve==0)
	s.reset_room(false)
	s.enemies[0].pos=s.hero+Vector2(25,15)
	s.enemies[1].pos=s.hero+Vector2(25,-15)
	for target in [s.enemies[0],s.enemies[1]]:
		s.damage_beast(target,Vector2.RIGHT)
		s.damage_beast(target,Vector2.RIGHT)
	s.start_slash(s.hero+Vector2(36,0))
	step(8)
	assert(s.combat.drops.size()==2)
	step(35)
	assert(s.combat.reserve==28)
	s.reset_room(false)
	s.on_struck(Vector2.RIGHT)
	s.on_struck(Vector2.RIGHT)
	assert(s.combat.hp==75)
	for i in 3:
		step(43)
		s.on_struck(Vector2.RIGHT)
	assert(s.combat.hp==0)
	var t=s.time
	s.fire_at(Vector2.ZERO)
	s.start_slash(Vector2.ZERO)
	step(10)
	assert(s.time==t and s.ammo==6 and s.swing==0)
	var enter=InputEventKey.new()
	enter.pressed=true
	enter.keycode=KEY_ENTER
	s._unhandled_input(enter)
	assert(s.combat.hp==100 and s.combat.reserve==24 and not s.encounter.active)
	print("PASS partial reload, empty magazine, blade-only comeback, double loot, protection, death, restart")
	for interval in [18,30,36]:
		seed(123)
		s.reset_room(false)
		for i in 1500:
			if i%interval==0:
				var nearest=null
				for enemy in s.enemies:
					if enemy.health>0 and (nearest==null or enemy.pos.distance_to(s.hero)<nearest.pos.distance_to(s.hero)):
						nearest=enemy
				if nearest:s.fire_at(nearest.pos)
			step(1)
			if s.combat.hp==0 or s.encounter.clear_time>0:
				print("Interval ",interval," ticks; duration ",(i+1)/60.0," hp ",s.combat.hp," rounds left ",s.ammo+s.combat.reserve)
				break
		if interval==30:assert(s.combat.hp==0)
	s.queue_free()
	await create_timer(.35).timeout
	quit()
