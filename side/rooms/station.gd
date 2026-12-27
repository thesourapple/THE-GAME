extends "res://side/rooms/layout.gd"

const Shop := preload("res://side/rooms/minimart.gd")
const Stock := preload("res://side/rooms/stockroom.gd")
const Workshop := preload("res://side/rooms/workshop.gd")

func _init() -> void:
	append(Shop.new())
	append(Stock.new())
	append(Workshop.new())
	for room in rooms:
		preload("res://side/rooms/station_finish.gd").apply_to(room)
