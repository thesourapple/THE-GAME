extends RefCounted

const Glade := preload("res://rooms/glade.gd")
var layout: Glade
var active := false
var elapsed := 0.0
var wave := 0
var next_at := 4.0
var warning := 0.0
var marks := []
var clear_time := 0.0

func begin(room) -> void:
	layout=room.route[room.stage]
	active=false
	elapsed=0
	wave=0
	next_at=4.0
	warning=0
	marks.clear()
	clear_time=0
	for point in layout.initial:
		var at := room.terrain.spawn(point,room.enemies) as Vector2
		if at.is_finite():room.spawn_enemy(at)
		else:push_error("No safe start for enemy in "+layout.title)

func tick(room,dt: float) -> void:
	var alive=room.enemies.filter(func(e):return e.phase!="dead")
	if not active:
		active=not room.bullets.is_empty() or room.swing>0
		for e in alive:
			if e.pos.distance_to(room.hero)<100:
				active=true
		return
	elapsed+=dt
	if wave<layout.waves.size():
		var count := layout.waves[wave]
		if marks.is_empty() and alive.size()+count<=5 and (elapsed>=next_at or alive.is_empty()):
			var first:=2 if room.hero.x<320 else 0
			marks=[layout.edges[first],layout.edges[first+1]]
			if count==3:
				marks.append(layout.edges[2-first+(1 if room.hero.y<170 else 0)])
			warning=1.0
		elif not marks.is_empty():
			warning-=dt
			if warning<=0:
				if warning < -0.75:
					# Give a fresh warning on a free edge if the old one is camped.
					for i in marks.size():
						for edge in layout.edges:
							if room.terrain.clear(edge,edge,14) and not marks.has(edge) and edge.distance_to(room.hero)>100 and not alive.any(func(e):return e.pos.distance_to(edge)<35):
								marks[i]=edge
								break
					warning=1.0
					return
				for point in marks.duplicate():
					if not room.terrain.clear(point,point,14) or point.distance_to(room.hero)<42 or alive.any(func(e):return e.pos.distance_to(point)<30):
						continue
					room.spawn_enemy(point)
					marks.erase(point)
				if marks.is_empty():
					wave+=1
					next_at=elapsed+3.0
	elif alive.is_empty():
		clear_time+=dt
		if clear_time>=0.45 and room.hero.distance_to(layout.exit)<=24:
			room.leave_glade()

func draw(room) -> void:
	if room.passage.busy():return
	if not active:
		room.label(Vector2(205,27),"Подойди ближе или начни бой",13,Color("#fdf1ce"))
	elif elapsed<0.55:
		for e in room.enemies:
			room.label(e.pos+Vector2(-3,-37),"!",17,Color("#ffb84f"))
	elif clear_time>0:
		room.label(Vector2(205,27),"Путь открыт. Иди к стрелке",13,Color("#fff1bf"))
		var p := layout.exit
		room.draw_circle(p,17,Color("#112c2dd9"))
		room.draw_arc(p,16,0,TAU,32,Color("#eac574"),1)
		room.draw_set_transform(p,layout.outward().angle())
		p=Vector2.ZERO
		for j in 2:
			var x := roundi(p.x+sin(room.time*5)*2)-9+j*8
			for i in range(-3,4):
				room.draw_rect(Rect2(x+6-abs(i)*2,p.y+i*2-1,4,2),Color("#fff2a8"))
		room.draw_set_transform(Vector2.ZERO)
	for point in marks:
		room.draw_circle(point,11,Color("#281f28"))
		room.label(point+Vector2(-3,6),"!",17,Color("#ffb84f"))

