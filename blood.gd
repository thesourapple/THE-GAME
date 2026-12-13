extends RefCounted

var drops: Array[Dictionary] = []
var stains: Array[Dictionary] = []

func landing(point: Vector2) -> void:
	for i in 9:
		var ray := Vector2.from_angle(TAU*i/9.0+randf_range(-0.2,0.2))
		drops.append({"ground":point,"velocity":ray*randf_range(35,88),
			"height":2.0,"rise":randf_range(14,40),"size":randi_range(1,2),
			"color":Color("#c52039")})

func burst(center: Vector2, direction: Vector2, fatal: bool) -> void:
	var count := 31 if fatal else 17
	for i in count:
		var ray := direction if i%4 else -direction
		var velocity := ray.rotated(randf_range(-1.15,1.15))*randf_range(24,108)
		drops.append({"ground":center+Vector2(0,17),"velocity":velocity,
			"height":randf_range(16,28),"rise":randf_range(8,76),
			"size":randi_range(1,3),"color":[Color("#fc4749"),Color("#d41438"),Color("#a71234")][i%3]})

func tick(dt: float) -> void:
	for i in range(stains.size()-1,-1,-1):
		stains[i].age+=dt
		if stains[i].age>=stains[i].life:
			stains.remove_at(i)
	for i in range(drops.size()-1,-1,-1):
		var drop := drops[i]
		drop.ground+=drop.velocity*dt
		drop.rise-=355*dt
		drop.height+=drop.rise*dt
		if drop.height<=0:
			if Rect2(10,35,620,287).has_point(drop.ground):
				stains.append({"pos":drop.ground.round(),"size":drop.size,"age":0.0,
					"life":randf_range(3.2,5.0),"alpha":randf_range(0.37,0.62)})
			drops.remove_at(i)

func draw_stains(canvas: Node2D) -> void:
	for stain in stains:
		var dye := Color("#77142a")
		dye.a=stain.alpha*(1.0-smoothstep(0.05,1.0,stain.age/stain.life))
		var size: int=stain.size
		canvas.draw_rect(Rect2(stain.pos,Vector2(size*2,size)),dye)
		if size==3:
			canvas.draw_rect(Rect2(stain.pos+Vector2(1,-1),Vector2(3,1)),dye)

func draw_drops(canvas: Node2D) -> void:
	for drop in drops:
		var point: Vector2 = drop.ground-Vector2.DOWN*drop.height
		var tail: Vector2 = (drop.velocity-Vector2.DOWN*drop.rise)*0.028
		canvas.draw_rect(Rect2((point-tail).round(),Vector2.ONE*drop.size),Color("#a30d30c0"))
		canvas.draw_rect(Rect2(point.round(),Vector2.ONE*drop.size),drop.color)

