extends RefCounted

# The rectangular body is in room coordinates at z=0. The camera sees
# the top and one side of the box, with a continuous change of side.
const Partition := preload("res://side/partition.gd")
var texture: Texture2D
var body: Rect2
var back_z: float
var front_z: float
var face: Rect2
var side: Rect2
var top: Rect2

func _init(atlas: Texture2D, bounds: Rect2, back: float, front: float,
		front_uv: Rect2, side_uv: Rect2, top_uv: Rect2) -> void:
	assert(bounds.has_area() and back>=0.0 and front>back and front<Partition.FOCAL)
	texture = atlas
	body = bounds
	back_z = back
	front_z = front
	face = front_uv
	side = side_uv
	top = top_uv

func plane(room_x: float, eye_x: float, z: float) -> Rect2:
	var magnification := Partition.FOCAL/(Partition.FOCAL-z)
	var eye := Vector2(eye_x,Partition.HORIZON)
	var corner := eye+(body.position+Vector2(room_x,0)-eye)*magnification
	return Rect2(corner,body.size*magnification)

func draw(canvas: Node2D, room_x: float, cam: float, player_x: float, cover: Callable) -> void:
	var eye_x := cam+192
	var far_face := plane(room_x,eye_x,back_z)
	var near_face := plane(room_x,eye_x,front_z)
	var span := far_face.merge(near_face)
	if span.end.x<cam or span.position.x>cam+384:
		return
	var opacity := Partition.cover_alpha(span.position.x,span.end.x,player_x,cover)
	var a := far_face.position
	var b := far_face.end
	var c := near_face.position
	var d := near_face.end
	var lid := PackedVector2Array([a,Vector2(b.x,a.y),Vector2(d.x,c.y),c])
	# At eye height the top has no projected area.
	if absf(a.y-c.y)>0.001:
		Partition.textured_quad(canvas,lid,top,Color(1,1,1,opacity),texture)
	if a.x<c.x-0.2 or b.x>d.x+0.2:
		var show_left := a.x<c.x
		var prev := far_face
		var strip := side
		strip.size.x /= 8
		# A single triangulated quad bends horizontal rails near its diagonal.
		for i in 8:
			var next := plane(room_x,eye_x,lerpf(back_z,front_z,(i+1)/8.0))
			var x1 := prev.position.x if show_left else prev.end.x
			var x2 := next.position.x if show_left else next.end.x
			var corners := PackedVector2Array([Vector2(x1,prev.position.y),Vector2(x2,next.position.y),
					Vector2(x2,next.end.y),Vector2(x1,prev.end.y)])
			Partition.textured_quad(canvas,corners,strip,Color(0.87,0.93,1,opacity),texture)
			strip.position.x += strip.size.x
			prev = next
	canvas.draw_texture_rect_region(texture,near_face,face,Color(0.78,0.81,0.86,opacity))
