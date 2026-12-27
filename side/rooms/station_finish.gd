extends RefCounted

const Grid := preload("res://side/world_grid.gd")
const ATLAS := preload("res://side/station_detail.png")
const DOOR := Rect2(160,56,55,99)
const WALL := Rect2(0,144,100,99)

static func apply_to(room) -> void:
	room.door_skin = ATLAS
	room.door_region = DOOR
	for surface in [room.left_wall,room.right_wall]:
		surface.skin = ATLAS
		surface.region = WALL
		surface.cladding = Rect2(160,160,96,96)

static func entrance(canvas: Node2D, x: float, bottom: float, paint: Color) -> void:
	var size := Grid.size_of(DOOR)
	var box := Rect2(Vector2(x-size.x/2,bottom-size.y),size)
	canvas.draw_rect(Rect2(box.position-Vector2(0,7),Vector2(size.x,7)),Color("#1e2935"))
	canvas.draw_rect(Rect2(box.position-Vector2(0,3),Vector2(size.x,1)),Color("#586262"))
	canvas.draw_rect(box,paint)
	canvas.draw_texture_rect_region(ATLAS,box,DOOR)
