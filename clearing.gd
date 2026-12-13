extends Node2D

const Combat := preload("res://combat.gd")
var combat := Combat.new()
const CAPACITY := Combat.CLIP
const HERO_SPEED := 130.0
const ROLL_DURATION := 0.25
const ROLL_DISTANCE := 55.0
const CONTACT_RADIUS := 27.0
const Enemy := preload("res://enemy.gd")
var enemies: Array[Enemy] = []
var solo := false
var encounter := preload("res://encounter.gd").new()
@export var procedural := true
const Generator := preload("res://rooms/generator.gd")
var generator := Generator.new()
var route_number := 0
var pace := RandomNumberGenerator.new()
const TEMPLATES := [preload("res://rooms/moss.tres"),preload("res://rooms/hollow.tres"),preload("res://rooms/dusk.tres")]
var route := TEMPLATES.duplicate()
const Terrain := preload("res://rooms/terrain.gd")
var terrain := Terrain.new()
const Passage := preload("res://rooms/passage.gd")
var stage := 0
var passage := Passage.new()
var finished := false
const STEP_LENGTH := 19.0
const PILOT_SHEET := preload("res://art/PC _ Computer - Enter the Gungeon - Playable Characters - The Pilot.png")
var pilot_hand: Texture2D
const RANGER := preload("res://art/ranger.png")
var hand_side := 1.0
const PILOT_COLORS := preload("res://pilot_colors.gd")
var use_reskin := true
var use_ranger := false
var alt_costume := false
var original_frames := {}
var survivor_frames := {}
var preview_index := -1
var preview_row := 0
var preview_time := 0.0
const PISTOL := preload("res://art/sidearm.png")
var dark_pistol: Texture2D
const RECOIL_TIME := 0.17
const FLASH_TIME := 0.065
const HELD_SCALE := 0.72
const BARREL := Vector2(21,-8)
# Pixel offsets of the sleeve from the contact pose in each row of Walking with weapon.
const STEP_LIFT := [[0,3,2,0,3,2], [0,4,2,0,4,2], [0,3,2,0,3,2], [0,2,4,0,2,3]]
var shot_direction := Vector2.RIGHT
const Slash := preload("res://slash.gd")
var slash := Slash.new()
const Zombie := preload("res://zombie.gd")
var zombie: Zombie
var blood := preload("res://blood.gd").new()
const SWING_DURATION := Slash.DURATION
var swing := 0.0
var swing_dir := Vector2.RIGHT
var hit_pause := 0.0
var recoil := 0.0
var hero := Vector2(194,184)
var aim := Vector2.RIGHT
var heading := Vector2.LEFT
var roll_dir := Vector2.ZERO
var roll := 0.0
var cooldown := 0.0
var ammo := CAPACITY
var reload_time := 0.0
var bullets: Array[Dictionary] = []
var hurt := 0.0
var time := 0.0
var moving := false
const FLOOR := preload("res://art/clearing.png")
var effects := {}
var voices: Array[AudioStreamPlayer] = []
var next_voice := 0
var step_index := 0
var shot_index := 0
var muzzle := 0.0
var motes: Array[Dictionary] = []
var walk_cycle := 0.0

func _ready() -> void:
	load_pilot_sheet()
	zombie = Zombie.new(original_frames)
	zombie.head_landed.connect(blood.landing)
	var initial_code := 0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--route="):
			initial_code=arg.trim_prefix("--route=").to_int()
	reset_room(false,initial_code)
	dark_pistol = PILOT_COLORS.dark_sidearm(PISTOL)
	for key in ["shot","shot2","click","loaded","roll","step","step2","step3","hit","grunt","strike","fall","swish","cut"]:
		effects[key] = load("res://art/%s.wav" % key)
	for i in 8:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	var forest := AudioStreamPlayer.new()
	add_child(forest)
	forest.stream = preload("res://art/forest.wav")
	forest.finished.connect(forest.play)
	forest.play()

func sound(key: String) -> void:
	var voice := voices[next_voice]
	next_voice = (next_voice + 1) % voices.size()
	var sample_key := key
	if key == "step":
		sample_key = ["step","step2","step3"][step_index]
		step_index = (step_index + 1) % 3
	elif key == "shot":
		sample_key = ["shot","shot2"][shot_index]
		shot_index = (shot_index + 1) % 2
	voice.stream = effects[sample_key]
	voice.pitch_scale = randf_range(0.94,1.06)
	voice.play()

func scatter(pos: Vector2, direction: Vector2, count: int, tint: Color) -> void:
	for i in count:
		var velocity := direction.rotated(randf_range(-0.85,0.85))*randf_range(18,60)
		motes.append({"p":pos, "v":velocity, "life":randf_range(0.12,0.28), "tint":tint})

func reload_gun() -> void:
	if ammo < CAPACITY and reload_time <= 0 and combat.reserve>0 and combat.hp>0 and swing<=0:
		reload_time = Combat.LOAD_TIME

func _unhandled_input(event: InputEvent) -> void:
	if passage.busy():return
	if procedural and not solo and preview_index<0 and event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode in [KEY_F6,KEY_F7]:
			reset_room(false,route_number if event.physical_keycode==KEY_F6 else 0)
			queue_redraw()
			return
	if finished or combat.hp<=0:
		var key: bool = event is InputEventKey and event.pressed and not event.echo and (event.keycode in [KEY_ENTER,KEY_KP_ENTER] or event.physical_keycode in [KEY_ENTER,KEY_KP_ENTER])
		var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and Combat.RESTART.has_point(get_local_mouse_position())
		if key or clicked:
			reset_room(solo)
			queue_redraw()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_F2:
		reset_room(not solo)
		return
	if event is InputEventKey and event.pressed and not event.echo and not original_frames.is_empty():
		if event.physical_keycode == KEY_F4 and original_frames.has("alt_roll"):
			if use_reskin:
				use_reskin = false
			elif use_ranger:
				use_ranger = false
				alt_costume = false
				use_reskin = true
			elif not alt_costume:
				alt_costume = true
			else:
				use_ranger = true
			return
		if event.physical_keycode == KEY_F3:
			preview_index = (original_frames.keys().find("survivor_idle") if use_reskin else 0) if preview_index < 0 else -1
			preview_row = 0
			preview_time = 0
			return
		if preview_index >= 0:
			var rows: Array = original_frames.values()[preview_index]
			match event.physical_keycode:
				KEY_LEFT, KEY_RIGHT:
					var delta_index := 1 if event.physical_keycode == KEY_RIGHT else -1
					preview_index = posmod(preview_index+delta_index,original_frames.size())
					preview_row = 0
				KEY_UP, KEY_DOWN:
					var delta_row := 1 if event.physical_keycode == KEY_DOWN else -1
					preview_row = posmod(preview_row+delta_row,rows.size())
			preview_time = 0
	if preview_index >= 0:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_R:
			reload_gun()
		if event.physical_keycode == KEY_SPACE and cooldown <= 0:
			var input_dir := movement()
			roll_dir = heading if input_dir == Vector2.ZERO else input_dir
			sound("roll")
			scatter(hero+Vector2.DOWN*8,-roll_dir,6,Color("#9e9270"))
			swing = 0.0
			muzzle = 0.0
			recoil = 0.0
			roll = ROLL_DURATION
			cooldown = 0.65
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		start_slash(get_local_mouse_position())
	if event is InputEventMouseButton and swing <= 0 and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and roll <= 0:
		if ammo == 0:
			sound("click")
			reload_gun()
		elif reload_time <= 0:
			fire_at(get_local_mouse_position())

func start_slash(target: Vector2) -> void:
	if combat.hp<=0 or roll>0 or swing>0:
		return
	swing_dir=hero.direction_to(target)
	if swing_dir.is_zero_approx():
		swing_dir=aim if not aim.is_zero_approx() else Vector2.RIGHT*hand_side
	aim=swing_dir
	update_hand()
	swing=SWING_DURATION
	reload_time=0.0
	muzzle=0.0
	recoil=0.0
	sound("swish")

func fire_at(target: Vector2) -> void:
	if combat.hp<=0 or ammo<=0 or reload_time>0 or swing>0 or roll>0:
		return
	aim = hero.direction_to(target)
	if aim.is_zero_approx():
		aim = heading
	update_hand()
	shot_direction = aim
	var tip: Vector2 = weapon_pose(aim,0.0,0.0).tip
	var path := aim
	if (target-tip).dot(aim)>12.0:
		path = tip.direction_to(target)
	# Render at the muzzle immediately, but sweep the short gap for contact hits.
	bullets.append({"p":tip, "v":path*530, "origin":hero, "start":tip})
	ammo -= 1
	recoil = RECOIL_TIME
	muzzle = FLASH_TIME
	sound("shot")
	if ammo == 0:
		reload_gun()

func movement() -> Vector2:
	return Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)), int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))).normalized()

func _physics_process(dt: float) -> void:
	if passage.busy():
		time+=dt
		passage.tick(self,dt)
		queue_redraw()
		return
	if finished or combat.hp<=0:
		return
	if preview_index >= 0:
		preview_time += dt
		queue_redraw()
		return
	if hit_pause>0:
		var frozen := minf(hit_pause,dt)
		hit_pause-=frozen
		dt-=frozen
		if dt<=0:
			return
	time += dt
	slash.spark_life=maxf(0,slash.spark_life-dt)
	blood.tick(dt)
	zombie.tick(dt)
	for i in range(motes.size()-1,-1,-1):
		var mote := motes[i]
		mote.life -= dt
		if mote.life <= 0:
			motes.remove_at(i)
		else:
			mote.p += mote.v*dt
			mote.v += Vector2.DOWN*85*dt
	recoil -= dt
	var previous_swing := swing
	swing = maxf(0,swing-dt)
	muzzle -= dt
	aim = shot_direction if muzzle>0 else hero.direction_to(get_local_mouse_position())
	if aim.is_zero_approx():
		aim = Vector2.RIGHT*hand_side
	var direction := movement()
	moving = false
	if roll > 0:
		var start := 1.0-roll/ROLL_DURATION
		roll = maxf(0.0,roll-dt)
		var finish := 1.0-roll/ROLL_DURATION
		move_hero(roll_dir*ROLL_DISTANCE*(roll_position(finish)-roll_position(start)), false)
		if start<0.8 and finish>=0.8:
			scatter(hero+Vector2.DOWN*16,-roll_dir,4,Color("#988269"))
	elif direction != Vector2.ZERO:
		heading = direction
		var before := hero
		move_hero(direction*HERO_SPEED*dt,true)
		var travelled := hero.distance_to(before)
		moving = travelled>0.001
		var next := walk_cycle+travelled/STEP_LENGTH
		if floori(next)!=floori(walk_cycle):
			sound("step")
		walk_cycle = fposmod(next,2.0)
	update_hand()
	cooldown -= dt
	combat.tick(dt,hero)
	if ammo==0 and combat.reserve>0 and reload_time<=0:
		reload_gun()
	if reload_time > 0:
		reload_time -= dt
		if reload_time <= 0:
			var amount := mini(CAPACITY-ammo,combat.reserve)
			ammo+=amount
			combat.reserve-=amount
			reload_time=0
			sound("loaded")
	hurt -= dt
	var slash_time := SWING_DURATION-Slash.CONTACT+0.000001
	var cutting := previous_swing>slash_time and swing<=slash_time
	if not solo:
		encounter.tick(self,dt)
	for enemy in enemies:
		enemy.flash-=dt
		if enemy.phase=="dead":
			if solo:
				update_beast(enemy,dt)
			continue
		if cutting and slash.connects(enemy.pos-hero,swing_dir) and terrain.clear(hero,enemy.pos):
			damage_beast(enemy,hero.direction_to(enemy.pos),true)
		elif solo or encounter.active:
			update_beast(enemy,dt)
			if combat.hp<=0:
				queue_redraw()
				return
	resolve_spacing()
	for i in range(bullets.size()-1,-1,-1):
		var p: Vector2 = bullets[i].p
		var next: Vector2 = p + bullets[i].v * dt
		var victim: Enemy
		var blocked := false
		var origin: Vector2=bullets[i].get("origin",p)
		bullets[i].erase("origin")
		for end in [p,next]:
			if origin==end:continue
			var hit := terrain.hit(origin,end)
			var contact := origin.move_toward(end,hit.x)
			victim=first_contact(origin,contact,12)
			if victim!=null:break
			if hit.y>=0:
				scatter(contact,-bullets[i].v.normalized(),4,Color("#cbad74"))
				blocked=true
				break
			origin=end
		if blocked:
			bullets.remove_at(i)
			continue
		if victim!=null:
			damage_beast(victim,bullets[i].v.normalized())
			bullets.remove_at(i)
		elif Rect2(0,0,640,360).has_point(next):
			bullets[i].p = next
		else:
			bullets.remove_at(i)
	queue_redraw()

func spawn_enemy(point: Vector2) -> void:
	var enemy := Enemy.new(point,1.0 if enemies.size()%2==0 else -1.0)
	enemy.terrain=terrain
	if route_number>0:enemy.speed=pace.randf_range(Enemy.MIN_SPEED,Enemy.MAX_SPEED)
	enemy.cue.connect(sound)
	enemy.struck.connect(on_struck)
	enemies.append(enemy)

func on_struck(direction: Vector2) -> void:
	if hurt>0 or combat.hp<=0:
		return
	hurt=0.70
	combat.hp=maxi(0,combat.hp-Combat.HIT)
	sound("fall" if combat.hp==0 else "hit")
	blood.burst(hero,direction,false)

func reset_room(single: bool,code:=0) -> void:
	if procedural and not single:
		if code<100000 or code>999999:
			code=randi_range(100000,999999)
			if code==route_number:code=100000+(code-99999)%900000
		route_number=code
		route=generator.generate(TEMPLATES,route_number)
	else:
		route=TEMPLATES.duplicate()
		generator.maps.clear()
		route_number=0
	stage=0
	finished=false
	passage=Passage.new()
	solo=single
	combat=Combat.new()
	ammo=CAPACITY
	reload_time=0
	enter_glade()
	if not single and get_tree().current_scene==self:
		passage.arrive(self,Vector2.RIGHT)

func leave_glade() -> void:
	roll=0
	swing=0
	recoil=0
	muzzle=0
	bullets.clear()
	passage.depart(self)

func enter_glade() -> void:
	combat.drops.clear()
	combat.collected=0
	combat.notice=0
	heading=Vector2.LEFT
	moving=false
	walk_cycle=0
	hero=route[stage].start
	enemies.clear()
	bullets.clear()
	zombie.corpses.clear()
	blood.stains.clear()
	blood.drops.clear()
	motes.clear()
	swing=0
	roll=0
	hit_pause=0
	hurt=0
	cooldown=0
	slash.spark_life=0
	muzzle=0
	recoil=0
	preview_index=-1
	terrain=Terrain.new()
	if solo:
		spawn_enemy(Vector2(453,170))
	else:
		var travel: Vector2=route[stage-1].outward() if stage>0 else Vector2.RIGHT
		var layout=route[stage]
		if generator.maps.is_empty():
			terrain.setup(layout,passage.outside(hero,-travel),passage.outside(layout.exit,layout.outward()))
		else:
			terrain=generator.maps[stage]
		pace.seed=route_number*10+stage
		encounter.begin(self)

# Exact first intersection, independent of spawn or draw order.
func entry(start: Vector2, ray: Vector2, point: Vector2, radius: float) -> float:
	var delta := point-start
	var along := delta.dot(ray)
	var disc := radius*radius-delta.length_squared()+along*along
	if delta.length_squared()<radius*radius-0.001:
		return 0.0
	if along<=0 or disc<=0:
		return INF
	return maxf(0,along-sqrt(disc))

func first_contact(start: Vector2, end: Vector2, radius: float) -> Enemy:
	var best := start.distance_to(end)+0.00001
	var ray := start.direction_to(end)
	var found: Enemy
	for enemy in enemies:
		if enemy.phase=="dead":
			continue
		var dist := entry(start,ray,enemy.pos,radius)
		if dist<best:
			best=dist
			found=enemy
	return found

func move_hero(delta_position: Vector2, slide: bool) -> void:
	var destination := terrain.constrain(hero+delta_position)
	for attempt in 2:
		var ray := hero.direction_to(destination)
		var hit := terrain.hit(hero,destination,Terrain.BODY)
		var travel := hit.x
		var prop_index := int(hit.y)
		var center := Vector2.INF
		for enemy in enemies:
			if enemy.phase=="dead" or (enemy.pos-hero).dot(ray)<=0.0001:
				continue
			var d := entry(hero,ray,enemy.pos,CONTACT_RADIUS)
			if d<travel:
				travel=d
				center=enemy.pos
				prop_index=-1
		if prop_index<0 and not center.is_finite():
			hero=destination
			return
		hero+=ray*travel
		if not slide:
			return
		var normal := terrain.normal_at(prop_index,hero) if prop_index>=0 else center.direction_to(hero)
		destination=terrain.constrain(hero+(destination-hero).slide(normal))

func resolve_spacing() -> void:
	for iteration in 4:
		for i in enemies.size():
			var a := enemies[i]
			if a.phase=="dead":
				continue
			for j in range(i):
				var b := enemies[j]
				if b.phase=="dead":
					continue
				var gap := a.pos.distance_to(b.pos)
				if gap<Enemy.SPACING:
					var normal := b.pos.direction_to(a.pos) if gap>0 else Vector2.RIGHT
					var shift := normal*(Enemy.SPACING-gap)*0.5
					a.pos+=shift
					b.pos-=shift
		for enemy in enemies:
			if enemy.phase!="dead":
				if enemy.pos.distance_to(hero)<CONTACT_RADIUS:
					enemy.pos=hero+hero.direction_to(enemy.pos)*CONTACT_RADIUS
				enemy.pos=terrain.outside(terrain.constrain(enemy.pos))

func update_beast(enemy: Enemy, dt: float) -> void:
	if enemy.phase=="dead":
		enemy.timer-=dt
		if solo and enemy.timer<=0:
			enemy.pos=Vector2(465,170) if hero.x<320 else Vector2(130,175)
			enemy.health=Combat.HP
			enemy.speed=randf_range(Enemy.MIN_SPEED,Enemy.MAX_SPEED)
			enemy.flank_hold=0
			enemy.phase="approach"
			enemy.step=0
		return
	enemy.advance(dt,hero,enemies)

func damage_beast(enemy: Enemy, direction: Vector2, melee := false) -> void:
	if enemy.health<=0:
		return
	var amount := Combat.blade_damage(enemy.health) if melee else Combat.SHOT
	enemy.health=maxi(0,enemy.health-amount)
	enemy.impact_dir = direction
	blood.burst(enemy.pos,direction,enemy.health==0)
	enemy.flash = 0.1
	if melee:
		slash.impact(enemy.pos-direction*6,direction,enemy.health==0)
		hit_pause=maxf(hit_pause,0.067 if enemy.health==0 else 0.042)
		sound("cut")
		if enemy.health>0:
			enemy.push_from=enemy.pos
			var end := terrain.constrain(enemy.pos+direction*Slash.PUSH_LENGTH)
			enemy.push_to=enemy.pos.move_toward(end,terrain.hit(enemy.pos,end,Terrain.BODY).x)
			enemy.target_dir=-direction
			enemy.phase="pushed"
			enemy.timer=Slash.PUSH_TIME
	if not melee or enemy.health==0:
		sound("fall" if enemy.health == 0 else "hit")
	if enemy.health <= 0:
		if melee:
			combat.drop(enemy.pos)
			zombie.finish(enemy.pos,direction)
		else:
			zombie.kill(enemy.pos,direction)
		enemy.phase = "dead"
		enemy.timer = 1.1

func label(pos: Vector2, value: String, size_px: int, tint := Color("#e4e2c7")) -> void:
	draw_string(ThemeDB.fallback_font,pos,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,tint)

func _draw() -> void:
	if preview_index >= 0:
		preview_pilot()
		return
	draw_texture(FLOOR,Vector2.ZERO,route[stage].tint)
	terrain.draw_border(self)
	for i in 22:
		var p := Vector2(18+fmod(i*79.0,600)+sin(time+i)*3,61+fmod(i*43.0,234)+cos(time+i)*2)
		draw_circle(p,3,Color(0.88,0.86,0.45,0.08))
		draw_rect(Rect2(p,Vector2.ONE),Color(0.94,0.94,0.62,0.6+0.35*sin(time*1.7+i)))
	blood.draw_stains(self)
	zombie.draw_dead(self)
	terrain.draw_shadows(self)
	draw_set_transform(hero+Terrain.FEET,0,Vector2(1,0.30))
	draw_circle(Vector2.ZERO,16-5*sin(PI*roll/ROLL_DURATION),Color("#263939"))
	draw_set_transform(Vector2.ZERO)
	var visible_enemies := enemies.filter(func(e): return e.phase!="dead")
	visible_enemies.sort_custom(func(a,b): return a.pos.y<b.pos.y)
	var next_prop := 0
	var hero_drawn := false
	for enemy in visible_enemies:
		if not hero_drawn and enemy.pos.y>hero.y:
			next_prop=terrain.draw_until(self,next_prop,hero.y+Terrain.FEET.y)
			draw_traveler()
			hero_drawn=true
		next_prop=terrain.draw_until(self,next_prop,enemy.pos.y+Terrain.FEET.y)
		draw_enemy(enemy)
	if not hero_drawn:
		next_prop=terrain.draw_until(self,next_prop,hero.y+Terrain.FEET.y)
		draw_traveler()
	terrain.draw_until(self,next_prop,INF)
	if swing>0:
		# The enemy can stand in front of the player's body, but the hand
		# crossing its silhouette during a downward slash must stay visible.
		var cut := slash.pose(hero,swing_dir,hand_side,swing)
		if not cut.behind:
			slash.draw_arm(self,cut,pilot_hand)
		slash.draw_wave(self,hero,swing_dir,hand_side,swing)
	blood.draw_drops(self)
	slash.draw_impact(self)
	for mote in motes:
		var tint: Color = mote.tint
		tint.a = clampf(mote.life/0.12,0,1)
		draw_rect(Rect2(Vector2(mote.p).round(),Vector2(2,1)),tint)
	for enemy in visible_enemies:
		if enemy.health<Combat.HP:
			for i in ceili(float(enemy.health)/Combat.SHOT):
				draw_rect(Rect2(enemy.pos.round()+Vector2(i*5-4,-32),Vector2(4,2)),Color("#df997d"))
	if not solo:
		encounter.draw(self)
	for shot in bullets:
		var point: Vector2 = shot.p
		var tail := point.move_toward(shot.start,shot.v.length()*0.026)
		if point!=tail:
			draw_line(tail,point,Color("#ff932f49"),6)
			draw_line(tail,point,Color("#ffc65f"),2)
		draw_circle(point,8,Color("#ffa12f20"))
		draw_circle(point,5,Color("#ffb23250"))
		draw_circle(point,3,Color("#ffcd54"))
		draw_circle(point,2,Color("#fffde0"))
	combat.draw_loot(self)
	passage.draw_trees(self)
	combat.draw_hud(self)
	if finished:
		draw_rect(Rect2(0,0,640,360),Color("#07141be0"))
		label(Vector2(218,151),"Лес пройден",25,Color("#fff1bf"))
		label(Vector2(210,176),"Здоровье  %d / 100     Патроны  %d"%[combat.hp,ammo+combat.reserve],12)
		draw_rect(Combat.RESTART,Color("#ffd688"))
		label(Vector2(257,212),"Ещё раз    [Enter]",14,Color("#162626"))
	passage.draw_cover(self)

func draw_enemy(enemy: Enemy) -> void:
	var ray := enemy.pos.direction_to(hero) if enemy.phase=="approach" else enemy.target_dir
	var state := "idle" if not solo and not encounter.active else enemy.phase
	zombie.draw_live(self,enemy.pos,ray,state,enemy.timer,enemy.flash,enemy.impact_dir,enemy.step)

func load_pilot_sheet() -> void:
	var sheet := PILOT_SHEET.get_image()
	original_frames = preload("res://pilot_sheet.gd").read_sheet(sheet)
	for action in ["idle","walk","roll"]:
		var rows := []
		for source_row in original_frames[action]:
			var frames := []
			var source: Array = source_row
			# In the rear diagonal the free hand is baked on the aiming side.
			# Use the corresponding empty-sleeve poses to avoid a second fist.
			if action=="idle" and rows.size()==4:
				source = original_frames.two_hands[3]
			elif action=="walk" and rows.size()==3:
				source = original_frames.two_hands_walk[3]
			for frame in source:
				frames.append(PILOT_COLORS.recolor(frame,action,rows.size()))
			rows.append(frames)
		survivor_frames[action] = rows
		original_frames["survivor_"+action] = rows
	var hand := sheet.get_region(Rect2i(425,37,9,9))
	pilot_hand = ImageTexture.create_from_image(hand.get_region(hand.get_used_rect()))

func preview_pilot() -> void:
	var actions := original_frames.keys()
	var key: String = actions[preview_index]
	var rows: Array = original_frames[key]
	var frames: Array = rows[preview_row % rows.size()]
	var index := int(preview_time*10)%frames.size()
	draw_rect(Rect2(0,0,640,360),Color("#1f3039"))
	label(Vector2(24,32),key+"   %d / %d" % [preview_index+1,actions.size()],16)
	label(Vector2(24,58),"Ракурс %d / %d    Кадр %d / %d" % [preview_row%rows.size()+1,rows.size(),index+1,frames.size()],13)
	var texture: Texture2D = frames[index]
	var size := texture.get_size() * (4 if texture.get_height() == 64 else 6)
	draw_texture_rect(texture,Rect2(Vector2(320,174)-size/2,size),false)
	label(Vector2(24,338),"← → действие     ↑ ↓ ракурс     F3 вернуться в игру",13)

func movement_row(facing: Vector2) -> int:
	if facing.y < -0.2:
		return 2 if facing.y < -0.8 else 3
	return 0 if facing.y>0.8 else 1

func stride_frame(facing: Vector2) -> int:
	# Frame 0 and 3 are the contacts even when walking backwards.
	var frame := floori(walk_cycle*3.0) % 6
	return posmod(-frame,6) if heading.dot(facing)<-0.25 else frame

func shot_kick() -> float:
	var elapsed := RECOIL_TIME-maxf(recoil,0)
	if elapsed<0.04:
		return smoothstep(0,0.04,elapsed)
	return 1.0-smoothstep(0.04,RECOIL_TIME,elapsed)

func draw_traveler() -> void:
	if use_ranger:
		draw_ranger()
		return
	var facing := swing_dir if swing>0 else aim
	if roll>0:
		facing = roll_dir
	var side := hand_side if roll<=0 else (-1.0 if facing.x<0 else 1.0)
	var row := movement_row(facing)
	var progress := 1.0-roll/ROLL_DURATION
	var action := "walk" if moving else "idle"
	var cycle := fposmod(time*0.8,1.0)
	var center := hero.round()
	if roll>0:
		action = "roll"
		cycle = progress
	elif action=="idle":
		if facing.y < -0.2:
			row = 3 if facing.y < -0.8 else 4
		elif absf(facing.y)<=0.2:
			row = 2
	else:
		cycle = (stride_frame(facing)+0.5)/6.0
	if alt_costume and action=="idle":
		row = 0 if facing.y>0.8 else 1
		if facing.y < -0.2:
			row = 2 if facing.y < -0.8 else 3
	if alt_costume and original_frames.has("alt_"+action):
		action = "alt_"+action
	var tint := Color(1.8,1.4,1.2) if hurt>0 and sin(time*60)>0 else Color.WHITE
	var kick := shot_kick()
	var loading := sin(PI*maxf(0,reload_time)/Combat.LOAD_TIME)*smoothstep(0.0,0.09,0.13-recoil)
	var pose := weapon_pose(facing,kick,loading)
	var behind := facing.y < -0.2
	if swing>0:
		behind=pose.behind
		center+=pose.lean
	if behind and roll<=0:
		draw_held_item(pose)
	var body_side := side
	if action == "idle" and row == 1:
		body_side = -side
	draw_set_transform(center,0,Vector2(body_side*2,2))
	var frames: Array = survivor_frames[action][row] if use_reskin else original_frames[action][row]
	var image: Texture2D = frames[mini(int(cycle*frames.size()),frames.size()-1)]
	var anchor := Vector2(-floorf(image.get_width()/2.0),10-image.get_height())
	draw_texture(image,anchor,tint)
	draw_set_transform(Vector2.ZERO)
	if not behind and roll<=0 and swing<=0:
		draw_held_item(pose)

func draw_held_item(pose: Dictionary) -> void:
	if swing>0:
		slash.draw_arm(self,pose,pilot_hand)
	else:
		var gun := dark_pistol if use_reskin else PISTOL
		if use_reskin:
			var shoulder: Vector2 = pose.shoulder
			for i in 5:
				var cuff := shoulder.lerp(pose.grip,i/4.0).round()
				draw_rect(Rect2(cuff-Vector2(2,2),Vector2(5,5)),Color("#3d6139"))
				draw_rect(Rect2(cuff-Vector2(2,2),Vector2(5,2)),Color("#8ca64d"))
		draw_set_transform(pose.grip,pose.ray.angle(),Vector2(HELD_SCALE,pose.flip*HELD_SCALE))
		# The hand remains fixed to the grip while the top strip moves independently.
		var shift := roundf(3.0*shot_kick())
		draw_texture_rect_region(gun,Rect2(-7,-6,32,22),Rect2(0,10,32,22))
		draw_texture_rect_region(gun,Rect2(-7-shift,-16,32,10),Rect2(0,0,32,10))
		if muzzle>0:
			var length := 5.0+9.0*muzzle/FLASH_TIME
			draw_circle(BARREL,9,Color("#ffab3544"))
			draw_rect(Rect2(20,-10,length,4),Color("#ff9c38"))
			draw_rect(Rect2(23,-13,3,10),Color("#ffd65e"))
			draw_rect(Rect2(20,-9,length*0.75,2),Color("#fff4b0"))
		# A four-pixel square hand keeps its shape at diagonal angles.
		draw_set_transform(pose.grip)
		draw_texture_rect(pilot_hand,Rect2(-4,-4,8,8),false)
	draw_set_transform(Vector2.ZERO)

func roll_position(progress: float) -> float:
	return progress + 0.65*progress*(1.0-progress)



func update_hand() -> void:
	if swing>0 or roll>0:
		return
	if aim.y>0.8:
		hand_side = 1.0
	elif absf(aim.x)>0.075:
		hand_side = signf(aim.x)

func weapon_pose(direction: Vector2, kick: float, loading: float) -> Dictionary:
	if swing>0:
		return slash.pose(hero,swing_dir,hand_side,swing)
	var angle := direction.angle()+hand_side*(0.86*loading-0.23*kick)
	var reach := (15.0 if use_ranger else 12.0) - 3.0*kick - 5.0*loading
	var ray := Vector2.from_angle(angle)
	var flip := -1.0 if direction.y>0.8 and swing<=0 else hand_side
	var normal := ray.rotated(PI/2)*flip
	var pivot := hero.round()+Vector2.DOWN*3
	if not use_ranger and swing<=0:
		if moving:
			pivot.y -= 2.0*STEP_LIFT[movement_row(direction)][stride_frame(direction)]
		elif direction.y>=-0.2 and absf(direction.y)>0.2 and int(fposmod(time*0.8,1.0)*6) in [2,3]:
			pivot.y += 2.0
	var shoulder := pivot+Vector2(hand_side*9,2)
	if not use_ranger and swing<=0:
		# The up-facing barrel must clear the hair silhouette.
		pivot.y -= 6.0*smoothstep(0.55,1.0,-direction.y)
		pivot.y += 2.0*(1.0-smoothstep(0.0,0.5,absf(direction.y)))
		pivot.x += direction.x*2.0
	var grip := pivot+ray*reach+normal*5.5
	if direction.y>0.8 and swing<=0:
		grip.y -= 4.0
	grip = grip.round()
	return {"flip":flip,"grip":grip, "ray":ray, "shoulder":shoulder, "tip":grip+(ray*BARREL.x+normal*BARREL.y)*HELD_SCALE}

func sleeve(start: Vector2, end: Vector2, free_hand: bool) -> void:
	# Keep the entire sleeve in shoulder-local coordinates, even behind the head.
	draw_set_transform(start)
	var local_end := end-start
	var bend := Vector2.DOWN*2
	if end.y-start.y>7:
		bend = Vector2(2*signf(start.x-hero.x),0)
	var elbow := local_end*0.45+bend
	for layer in [[7,Color("#291d29")],[5,Color("#474628")],[3,Color("#646438")]]:
		draw_circle(Vector2.ZERO,layer[0]*0.5,layer[1])
		draw_line(Vector2.ZERO,elbow,layer[1],layer[0])
		draw_circle(elbow,layer[0]*0.5,layer[1])
		draw_line(elbow,local_end,layer[1],layer[0])
	draw_rect(Rect2(elbow.round()-Vector2(1,1),Vector2(3,2)),Color("#a57350"))
	if free_hand:
		draw_texture_rect_region(RANGER,Rect2(local_end.round()-Vector2(3,2),Vector2(6,6)),Rect2(17,44,6,6))
	draw_set_transform(Vector2.ZERO)

func ranger_weapon(pose: Dictionary, shoulder: Vector2) -> void:
	if swing>0:
		slash.draw_arm(self,pose,pilot_hand)
		return
	var grip: Vector2 = pose.grip
	var ray: Vector2 = pose.ray
	sleeve(shoulder,grip,false)
	draw_set_transform(grip,ray.angle(),Vector2(0.72,pose.flip*0.72))
	draw_texture(PISTOL,Vector2(-7,-16))
	draw_rect(Rect2(-5,-4,10,9),Color("#331f2a"))
	draw_rect(Rect2(-4,-3,8,6),Color("#d88c5f"))
	draw_rect(Rect2(-3,-3,7,3),Color("#ffca92"))
	draw_rect(Rect2(1,1,4,1),Color("#9f593e"))
	if muzzle>0 and swing<=0:
		draw_circle(Vector2(21,-8),10,Color("#ffad3655"))
		draw_colored_polygon(PackedVector2Array([Vector2(20,-12),Vector2(34,-8),Vector2(20,-4)]),Color("#ffdf8a"))
	draw_set_transform(Vector2.ZERO)

func draw_ranger() -> void:
	var facing := swing_dir if swing>0 else aim
	if roll>0:
		facing = roll_dir
	var side := hand_side if roll<=0 else (-1.0 if roll_dir.x<0 else 1.0)
	var back := facing.y < -0.38
	var view := Vector2(64,64) if back else Vector2.ZERO
	if not back and absf(facing.x)>0.32:
		view = Vector2(0,64) if absf(facing.y)<0.32 else Vector2(64,0)
	var stride := cos(walk_cycle*PI) if moving else 0.0
	var bob := -absf(sin(walk_cycle*PI))*1.2 if moving else sin(time*3)*0.45
	var center := hero+Vector2.DOWN*bob
	var tint := Color(1.7,1.3,1.2) if hurt>0 and sin(time*60)>0 else Color.WHITE
	if roll>0:
		var phase_roll := 1-roll/ROLL_DURATION
		var tuck := sin(PI*phase_roll)
		draw_set_transform(center-Vector2.DOWN*tuck*4,side*TAU*smoothstep(0.02,0.95,phase_roll),Vector2(side*0.72,0.72-0.25*tuck))
		draw_texture_rect_region(RANGER,Rect2(-32,-32,64,64),Rect2(view,Vector2(64,64)),tint)
		draw_set_transform(Vector2.ZERO)
		return
	var loading := sin(PI*maxf(0,reload_time)/Combat.LOAD_TIME)
	var kick: float = pow(clampf(recoil/0.19,0,1),2)
	var pose := weapon_pose(facing,kick,loading)
	if swing>0:
		back=pose.behind
		center+=pose.lean
	var sway := -(heading*1.25+Vector2.DOWN*0.55)*stride*side
	var shoulder := center+Vector2(side*6,1)+sway
	var off_shoulder := center+Vector2(-side*6,1)-sway
	var free := off_shoulder+Vector2(-side*3,9)-sway*1.25
	free = free.lerp(pose.grip+Vector2.DOWN*2,loading)
	if back:
		ranger_weapon(pose,shoulder)
	draw_set_transform(center,0,Vector2(side*0.72,0.72))
	for foot in [-1,1]:
		# Each boot plants for half a cycle while the other one swings forward.
		var phase_foot := fposmod(walk_cycle+(1.0 if foot*side<0 else 0.0),2.0)
		var advance := 0.0
		var lift := 0.0
		if moving:
			if phase_foot<1:
				advance = 1-2*phase_foot
			else:
				advance = -cos((phase_foot-1)*PI)
				lift = sin((phase_foot-1)*PI)*3.8
		var shift := Vector2(heading.x*side*advance*6.5,heading.y*advance*4.5-lift-bob)
		var source := Vector2(21 if foot<0 else 32,47)
		var boot := source-Vector2(32,32)+shift
		draw_line(Vector2(foot*4,12),boot+Vector2(5,6),Color("#353040"),7)
		draw_texture_rect_region(RANGER,Rect2(boot,Vector2(11,15)),Rect2(source,Vector2(11,15)),tint)
	draw_texture_rect_region(RANGER,Rect2(-10,-3,20,18),Rect2(view+Vector2(22,29),Vector2(20,18)),tint)
	draw_texture_rect_region(RANGER,Rect2(-20,-32,40,30),Rect2(view+Vector2(12,0),Vector2(40,30)),tint)
	draw_set_transform(Vector2.ZERO)
	sleeve(off_shoulder,free,true)
	if back:
		var elbow := shoulder+Vector2(side*3,-2)
		sleeve(shoulder,elbow,false)
	elif swing<=0:
		ranger_weapon(pose,shoulder)

