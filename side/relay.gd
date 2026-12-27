extends Node2D

const TILE := preload("res://side/relay_hall.png")
const EXIT := 1060.0
const MAX_SCROLL := 736.0
const LOW_LEFT := 332.0
const LOW_RIGHT := 393.0
const LOW_EDGE := 132.0
const FLOOR_Y := preload("res://side/partition.gd").FLOOR_Y
const STAND_HEIGHT := 52.0 # 50 px mannequin plus room for the head to bob.
const PANEL := 952.0
var opening := 0.0
var raised := false
var powered := false
var gate := 0.0
var clock := 0.0

func reset() -> void:
	raised = false
	opening = 0
	powered = false
	gate = 0
	clock = 0
	queue_redraw()

func shutter_bottom() -> float:
	return roundf(LOW_EDGE - 75.0*opening)

func needs_low_stance() -> bool:
	return FLOOR_Y-shutter_bottom() < STAND_HEIGHT

func under_shutter(x: float) -> bool:
	return x>LOW_LEFT and x<LOW_RIGHT and needs_low_stance()

func tick(dt: float, x: float) -> void:
	clock += dt
	if x>=LOW_RIGHT:
		raised = true
	if raised:
		opening = minf(1,opening+dt*1.25)
	if powered:
		gate = minf(1,gate+dt*0.95)
	queue_redraw()

func blocks(a: Vector2, b: Vector2) -> bool:
	var bottom := shutter_bottom()
	if bottom<=57:
		return false
	var metal := Rect2(343,57,39,bottom-57)
	if metal.has_point(a) or metal.has_point(b):
		return true
	for edge in [343,382]:
		if Geometry2D.segment_intersects_segment(a,b,Vector2(edge,57),Vector2(edge,bottom)) != null:
			return true
	for edge in [57,bottom]:
		if Geometry2D.segment_intersects_segment(a,b,Vector2(343,edge),Vector2(382,edge)) != null:
			return true
	return false

func shutter(x: int, w: int, bottom: int) -> void:
	if bottom<=57:
		return
	draw_rect(Rect2(x,57,w,bottom-57),Color("#122127"))
	for j in range(bottom-6,57,-6):
		draw_rect(Rect2(x,j,w,4),Color("#304646"))
		draw_rect(Rect2(x,j,w,1),Color("#556660"))
	draw_rect(Rect2(x,bottom-4,w,4),Color("#152127"))
	for u in range(x+1,x+w-5,9):
		draw_line(Vector2(u,bottom-1),Vector2(u+4,bottom-4),Color("#c88f50"),2)
	draw_rect(Rect2(x,bottom-1,w,1),Color("#715141"))

func lamp(p: Vector2, active: bool) -> void:
	var led := Color("#91f3b3") if active else Color("#fc7044")
	draw_circle(p,7,Color(led,0.12))
	draw_rect(Rect2(p-Vector2(2,1),Vector2(4,2)),led)

func _draw() -> void:
	draw_texture(TILE,Vector2.ZERO)
	shutter(343,39,int(shutter_bottom()))
	shutter(1027,64,roundi(166-gate*109))
	lamp(Vector2(362,51),raised)
	lamp(Vector2(1059,51),powered)
	lamp(Vector2(952,127),powered)
	draw_line(Vector2(952,135),Vector2(956,131 if powered else 139),Color("#ebbb69"),2)
	if not raised:
		var y := 119+roundi(sin(clock*4))
		for i in 2:
			draw_line(Vector2(357,y+4*i),Vector2(362,y+3+4*i),Color("#ffd98a"))
			draw_line(Vector2(362,y+3+4*i),Vector2(367,y+4*i),Color("#ffd98a"))
	for u in [21,277,433,639,681,997]:
		var n := int(clock*3.0+u)%5
		draw_rect(Rect2(u,85+n*13,2,1),Color("#8ce6ac"))
	for i in 52:
		var x := fposmod(i*41.17+clock*2.0+sin(i*6.9+clock)*2,1115)
		var y := 105+51*sin(i*4.7)+6*cos(clock+i)
		draw_rect(Rect2(Vector2(x,y).round(),Vector2.ONE),Color(0.93,0.84,0.52,0.28+0.24*sin(clock+i)))
