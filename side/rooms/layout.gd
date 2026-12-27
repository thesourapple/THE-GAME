extends RefCounted

const Room25D := preload("res://side/rooms/room_25d.gd")

# Ordered from left to right. A doorway takes the ID of the room it leads
# into, leaving save data independent of furniture and camera positions.
var rooms: Array[Room25D] = []
var by_id := {}
var gates := {}
var left_of_gate := {}
var width := 0.0
var anchors := {}
var opened := {}
var hinges := {}
var passed := {}
var explored := {}

# Give repeated rooms a prefix so each can expose e.g. its own "bed".
func append(room: Room25D, anchor_prefix := "") -> void:
	assert(not by_id.has(room.id),"Duplicate room ID "+room.id)
	room.left = width
	for name in room.anchors:
		var key := anchor_prefix+str(name)
		assert(not anchors.has(key),"Duplicate room anchor "+key)
		anchors[key] = Vector2(room.left,0)+room.anchors[name]
	if not rooms.is_empty():
		left_of_gate[room.id] = rooms.back()
		gates[room.id] = room.left
		opened[room.id] = false
		hinges[room.id] = 0.0
		passed[room.id] = false
	rooms.append(room)
	by_id[room.id] = room
	width = room.right

func destination(key: String, from_right: bool) -> Room25D:
	return left_of_gate[key] if from_right else by_id[key]

func at(x: float) -> Room25D:
	for room in rooms:
		if x<room.right:
			return room
	return rooms.back()

func reset() -> void:
	explored.clear()
	for key in gates:
		opened[key] = false
		hinges[key] = 0.0
		passed[key] = false

func restore(doors: Dictionary, visited: Dictionary, x: float, inside: bool) -> void:
	reset()
	for key in gates:
		opened[key] = doors.get(key,false)
		hinges[key] = 1.0 if opened[key] else 0.0
		passed[key] = inside and x>gates[key]
	for id in visited:
		if by_id.has(id):
			explored[id] = true

func visit(x: float) -> void:
	explored[at(x).id] = true

func advance(dt: float, x: float) -> void:
	visit(x)
	for key in gates:
		hinges[key] = move_toward(hinges[key],1.0 if opened[key] else 0.0,dt*3.0)
		if x>gates[key]+10:
			passed[key] = true

func closed(key: String) -> bool:
	return not opened[key] or hinges[key]<0.88

func darkness(id: String, x: float) -> float:
	if explored.has(id) or at(x).id==id:
		return 0.0
	var room: Room25D = by_id[id]
	var center := room.left+room.width*0.5
	var open := 1.0
	for key in gates:
		var wall: float = gates[key]
		if (x<wall)!=(center<wall):
			open = minf(open,hinges.get(key,0.0))
	return 0.92*(1.0-smoothstep(0.0,0.92,open))

func limits(x: float, inset: float, gap: float) -> Vector2:
	var bounds := Vector2(inset,width-inset)
	for key in gates:
		if closed(key):
			var wall: float = gates[key]
			if x<wall:
				bounds.y = minf(bounds.y,wall-gap)
			else:
				bounds.x = maxf(bounds.x,wall+gap)
	return bounds

func blocked(a: float,b: float) -> bool:
	for key in gates:
		var wall: float = gates[key]
		if (a-wall)*(b-wall)<=0 and closed(key):
			return true
	return false
