extends "res://tests/workshop_preview.gd"

# Rehearsal in real locations. Input, encounters and saves are isolated.
const SAMPLE := [24,87,145,212,261,319,381,401,426,460,535,583,661,706,754,798,846,883,914,963]

func start() -> void:
	seed(8)
	var level := Highway.instantiate()
	root.add_child(level)
	current_scene = level
	var g = level.get_node("Frame/Pixels/Road")
	g.set_physics_process(false)
	level.get_node("HUD").hide()
	level.get_node("HUD").set_process_input(false)
	if g.forest:
		g.forest.stop()
		g.voices.clear()
	var sample := OS.get_cmdline_user_args().has("--samples")
	var snapshots := []
	var capture := OS.get_cmdline_user_args().has("--capture-scenes")
	var cuts := {24:Vector2i(570,485),447:Vector2i(690,384),836:Vector2i(734,485)}
	var scenes := Image.new()
	if capture:
		scenes = Image.create_empty(1632,440,false,Image.FORMAT_RGBA8)
		scenes.fill(Color("#121922"))
	for i in 990:
		if i==0:
			g.restart(true)
			g.checkpoints.path = ""
			g.crowd.clear()
			g.select_actors()
			g.hero.position.x = 1395
			g.street.place(1660,g.FLOOR_Y)
			g.scavenger.place(1705,g.FLOOR_Y)
			g.using_mouse = false
			g.camera = g.camera_goal()
		if i==288:
			configure(g)
			g.crowd.clear()
			g.select_actors()
			g.hero.position.x = g.LADDER+54
			g.using_mouse = false
			g.camera = g.camera_goal()
		if i==741:
			configure(g)
			g.crowd.clear()
			g.select_actors()
			g.hero.position.x = g.LADDER+36
			g.hero.armed = true
			g.hero.ready_weight = 0.58
			g.ammo = 7
			g.clerk.configure_enemy(g.Enemies.RUNNER)
			g.clerk.place(g.hero.position.x+183,g.FLOOR_Y)
			g.clerk.animate(0)
			g.clerk.awake = true
			g.camera = g.camera_goal()
			g.using_mouse = true
		var axis := 0
		if i<288:
			if i>=45 and i<228:
				axis = 1
			g.crouch = i>=108 and i<154
			g.sprint = i>=174 and i<228
		elif i<741:
			if i>=309 and i<385:
				axis = -1
			if i in [388,571]:
				g.traverse()
			g.climb_axis = 1 if i<571 else -1
			if i>=456 and i<473:
				g.climb_axis = 0
		else:
			if i<786:
				axis = 1
			g.aiming = i>=801 and i<853
			var goal: Vector2 = g.clerk.point(g.clerk.pose.head)
			g.cursor = goal-Vector2(g.camera,0)
			if i==840:
				g.fire(goal)
		g.tick(1.0/60.0,axis)
		if (not sample and not capture) or (sample and i in SAMPLE) or (capture and i in cuts):
			await process_frame
			await RenderingServer.frame_post_draw
			if capture and i in cuts:
				var screen := root.get_texture().get_image()
				screen.convert(scenes.get_format())
				scenes.blit_rect(screen,Rect2i(cuts[i],Vector2i(540,440)),Vector2i(cuts.keys().find(i)*546,0))
			if sample and i in SAMPLE:
				var img := root.get_texture().get_image()
				img.resize(576,324,Image.INTERPOLATE_NEAREST)
				img.save_png("res://.godot/roadshot_%d.png"%i)
				snapshots.append("%d %s %d %d"%[i,g.hero.book.selected,g.hero.book.index,g.clerk.hp])
	if sample:
		print(snapshots)
	var status := OK
	if capture:
		status = scenes.save_png("res://side/source/road-preview.png")
	level.free()
	quit(status)
