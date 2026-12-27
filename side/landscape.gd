extends Node2D

const SKY := preload("res://side/dusk.png")
const RELAY := preload("res://side/relay.png")
const TREES := preload("res://side/treeline.png")
const POST := preload("res://side/station.png")
const LANE := preload("res://side/lane.png")
const GATE := preload("res://side/shutter.png")
const EDGE := preload("res://side/verge.png")
var scroll := 0.0
var clock := 0.0
var door := 0.0

func redraw(camera: float, elapsed: float, opening: float) -> void:
	scroll = roundf(camera)
	clock = elapsed
	door = opening
	queue_redraw()

func _draw() -> void:
	draw_texture(SKY,Vector2(roundf(scroll*0.92),0))
	draw_texture(RELAY,Vector2(roundf(scroll*0.70),0))
	draw_texture(TREES,Vector2(roundf(scroll*0.38),0))
	for i in 3:
		var p := Vector2(fposmod(92.0 + clock*8 + i*7,560) - 34 + scroll*0.75,51 + i*3 + 3*sin(0.6*clock + i)).round()
		var v := roundf(1.4*sin(clock*7+i))
		draw_line(p,p+Vector2(2,v),Color("#365152"))
		draw_line(p,p+Vector2(-2,v),Color("#365152"))
	draw_texture(POST,Vector2.ZERO)
	var open_height := roundf(door * 78)
	if open_height < 78:
		draw_texture_rect_region(GATE,Rect2(789,89,75,78-open_height),Rect2(0,open_height,75,78-open_height))
	var signal_color := Color("#9ef296") if door>0 else Color("#ff7052")
	draw_rect(Rect2(771,118,4,4),signal_color)
	draw_circle(Vector2(773,120),7,Color(signal_color,0.15))
	draw_texture(LANE,Vector2.ZERO)
	for lamp in [361,724,826]:
		var top := 84 if lamp==826 else 99
		var spread := 48 if lamp==826 else 34
		for i in 4:
			var w := spread-i*6
			var color := Color(1.0,0.75,0.43,0.034 + 0.005*sin(17*clock))
			draw_colored_polygon(PackedVector2Array([Vector2(lamp-9,top),Vector2(lamp+9,top),
				Vector2(lamp+w,171),Vector2(lamp-w,171)]),color)
	for i in 35:
		var p := Vector2(fposmod(i*283.4 + sin(clock + i)*6 + clock*2,890),
			96 + sin(i*78.5)*51 + 4*sin(clock*1.3 + i))
		draw_rect(Rect2(p.round(),Vector2.ONE),Color(0.95,0.82,0.51,0.28 + 0.24*sin(clock*1.4+i)))

func front(canvas: Node2D) -> void:
	canvas.draw_texture(EDGE,Vector2(-roundf(scroll*0.24),0))
