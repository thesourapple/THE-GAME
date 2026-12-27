extends "res://tests/workshop_preview.gd"

# Same highway, enemies and controls. Only the review slot is in memory.
func start() -> void:
	var level := Highway.instantiate()
	root.add_child(level)
	current_scene = level
	var g = level.get_node("Frame/Pixels/Road")
	configure_traffic(g)
	auto_accept_quit = false
	root.close_requested.connect(finish_review.bind(level,g),CONNECT_ONE_SHOT)

static func configure_traffic(g) -> void:
	# Reproducible for comparing both routes. Normal games keep random spawns.
	seed(20)
	g.restart(true)
	g.checkpoints.path = ""
	g.hero.position.x = 2748
	g.inspected = true
	g.pack.add("tools")
	g.route.items.erase("tools")
	g.camera = g.camera_goal()
	g.hero.animate(0,g.target())
	g.note_left = 0
	g.save_point("traffic")
	g.checkpoints.toast = 0
	g.redraw_stage()
