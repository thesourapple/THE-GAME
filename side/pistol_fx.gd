extends RefCounted

const ATLAS := preload("res://side/muzzle.png")
const SPEED := 2200.0
var flashes: Array[Dictionary] = []
var cases: Array[Dictionary] = []
var traces: Array[Dictionary] = []
var index := 0

func clear() -> void:
	flashes.clear()
	cases.clear()
	traces.clear()

func shoot(origin: Vector2, dir: Vector2, side: int) -> void:
	flashes.append({"at":origin,"dir":dir,"time":0.0,"row":index%3})
	index += 1
	cases.append({"pos":origin-8*dir,"v":Vector2(-side*randf_range(35,65),randf_range(-93,-65)),
			"spin":randf_range(14,25)*side,"angle":0.0,"bounces":0,"life":3.8})

func streak(a: Vector2, b: Vector2) -> void:
	if a.distance_squared_to(b)>0.5:
		traces.append({"from":a,"to":b,"life":0.033})

func advance(dt: float, stage) -> void:
	for i in range(flashes.size()-1,-1,-1):
		flashes[i].time += dt
		if flashes[i].time>=0.34:
			flashes.remove_at(i)
	for i in range(traces.size()-1,-1,-1):
		traces[i].life -= dt
		if traces[i].life<=0:
			traces.remove_at(i)
	for i in range(cases.size()-1,-1,-1):
		var shell := cases[i]
		shell.life -= dt
		if shell.life<=0:
			cases.remove_at(i)
			continue
		if shell.bounces>=3:
			continue
		var old: Vector2 = shell.pos
		shell.angle += shell.spin*dt
		shell.v.y += dt*482
		shell.pos += shell.v*dt
		if stage.blocks_shot(old,shell.pos):
			shell.v.x *= -0.45
			shell.pos.x = old.x
		var floor_y: float = stage.FLOOR_Y
		if stage.inside and stage.repair.level==0 and not stage.repair.lowering and old.y<=stage.DECK and shell.pos.x>=stage.DECK_LEFT and shell.pos.x<=stage.DECK_RIGHT:
			floor_y = stage.DECK
		if shell.pos.y>=floor_y and shell.v.y>0:
			if shell.bounces==0:
				stage.sound("brass",-18 if stage.inside else -23)
			shell.pos.y = floor_y-0.5
			shell.v *= Vector2(0.62,-0.37)
			shell.spin *= -0.7
			shell.bounces += 1
			if shell.bounces==3:
				shell.angle = 0.0

func paint(c: Node2D) -> void:
	for ray in traces:
		var a: Vector2 = ray.from
		var b: Vector2 = ray.to
		var alpha: float = clampf(ray.life/0.033,0,1)
		var middle := a.lerp(b,0.6)
		c.draw_line(a,middle,Color(1,0.69,0.34,0.27*alpha))
		c.draw_line(middle,b,Color(1,0.83,0.53,0.62*alpha))
		c.draw_line(b+(a-b).limit_length(4),b,Color(1,0.96,0.83,alpha))
	for entry in flashes:
		var t: float = entry.time
		var frame := mini(11,2+int((t-0.032)*32)) if t>=0.032 else int(t>=0.016)
		var dir: Vector2 = entry.dir
		var pivot: Vector2 = entry.at
		# Two bright frames, then let the dissipating smoke rise in world space.
		var scale_by := 0.71 if frame<2 else 0.8
		if t<0.05:
			c.draw_circle(pivot,16,Color(1,0.63,0.22,0.21*(1-t/0.05)))
		if dir.x<0:
			c.draw_set_transform(pivot,Vector2(-dir.x,-dir.y).angle(),Vector2(-scale_by,scale_by))
		else:
			c.draw_set_transform(pivot,dir.angle(),Vector2(scale_by,scale_by))
		var fade := 1.0-smoothstep(0.14,0.34,t)
		c.draw_texture_rect_region(ATLAS,Rect2(-44,-40,96,72),Rect2(frame*96,entry.row*72,96,72),Color(1,1,1,fade))
	c.draw_set_transform(Vector2.ZERO)
	for shell in cases:
		var center: Vector2 = shell.pos.round()
		var ray := Vector2.RIGHT.rotated(shell.angle)*1.6
		var alpha := smoothstep(0,0.42,shell.life)
		c.draw_line(center-ray,center+ray,Color(0.59,0.34,0.12,alpha),2)
		c.draw_line(center-ray,center,Color(1,0.87,0.49,alpha))
