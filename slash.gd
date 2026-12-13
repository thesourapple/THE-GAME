extends RefCounted

# The knife, the arc and the damage check all use the same 60 Hz timeline.
const DURATION := 21.0 / 60.0
const CONTACT := 8.0 / 60.0
const RANGE := 36.0
const HALF_ANGLE := 1.26
const PUSH_TIME := 0.21
const PUSH_LENGTH := 19.0
const BLADE := preload("res://art/blade.png")
const CENTER := 44
# Frame, local angle, extension of the arm, shift of the torso.
const KEYS := [
	[0,-0.40,10.0,0.0], [3,-1.30,12.0,-1.0], [5,-1.53,13.0,-2.0],
	[6,-1.20,14.0,-1.0], [7,-0.63,16.0,1.0], [8,0.0,17.0,3.0],
	[9,0.58,17.0,3.0], [10,1.06,16.0,2.0], [12,1.40,14.0,1.0],
	[15,1.46,12.0,0.0], [18,1.01,10.0,0.0], [21,0.15,10.0,0.0]
]
var trails: Array[Texture2D] = []
var spark := Vector2.ZERO
var spark_ray := Vector2.RIGHT
var spark_life := 0.0
var finishing := false

func _init() -> void:
	for frame in range(6,17):
		trails.append(make_trail(frame))

func key_at(frame: float) -> Vector3:
	for i in range(1,KEYS.size()):
		var a: Array = KEYS[i-1]
		var b: Array = KEYS[i]
		if frame<=b[0]:
			var weight := inverse_lerp(a[0],b[0],frame)
			return Vector3(a[1],a[2],a[3]).lerp(Vector3(b[1],b[2],b[3]),weight)
	return Vector3(0.15,10.0,0.0)

func connects(delta: Vector2, facing: Vector2) -> bool:
	return delta.length_squared()<=RANGE*RANGE+0.001 and delta.normalized().dot(facing)>=cos(HALF_ANGLE)

# Bake once in local coordinates. The leading edge tracks the hand. The
# trailing edge then peels away in two thin, broken crescents.
func make_trail(frame: int) -> Texture2D:
	var img := Image.create(CENTER*2,CENTER*2,false,Image.FORMAT_RGBA8)
	var front := minf(HALF_ANGLE,key_at(frame).x+0.24)
	var decay := smoothstep(10.0,17.0,float(frame))
	var back := -HALF_ANGLE+decay*1.82
	var power := (1.0-decay)*smoothstep(5.0,8.0,float(frame))
	for y in img.get_height():
		for x in img.get_width():
			var v := Vector2(x-CENTER+0.5,y-CENTER+0.5)
			var a := v.angle()
			if a<back or a>front:
				continue
			var t := (a-back)/(front-back)
			var thickness := sqrt(t)*smoothstep(0.0,0.23,t)*(1.0-smoothstep(0.83,1.0,t)*0.9)
			var outer := RANGE+decay*3.0-4.0*(1.0-t)-1.5*absf(a)
			var edge := outer-v.length()
			var color: Color
			if edge>=0 and edge<1.0+thickness*4.0:
				color=Color("#fffce4") if edge<0.9+thickness*1.8 else Color("#b2efff")
			elif edge>0 and edge<thickness*13.0:
				color=Color("#5ad7f5")
				color.a=0.78*(1.0-edge/14.0)
			elif edge>=0 and v.length()>14.0:
				color=Color("#6de6ff")
				color.a=0.16*thickness
			elif (t>0.09 and t<0.47 or t>0.57 and t<0.86) and absf(edge+3.0)<thickness*1.35:
				color=Color("#bffff6")
			else:
				continue
			color.a*=power
			img.set_pixel(x,y,color)
	return ImageTexture.create_from_image(img)

func pose(origin: Vector2, direction: Vector2, side: float, remaining: float) -> Dictionary:
	var frame := (DURATION-remaining)*60.0
	var key := key_at(frame)
	var ray := direction.rotated(key.x*side)
	var lean := (direction*key.z).round()
	var pivot := origin.round()+Vector2(0,2)+lean
	var grip := (pivot+ray*key.y).round()
	var shoulder := pivot+Vector2(side*8,1)
	return {"grip":grip,"ray":ray,"flip":side,"shoulder":shoulder,"lean":lean,
		"behind":ray.y< -0.35 or (direction.y< -0.5 and ray.y<=0.25),"frame":roundi(frame)}

func draw_arm(canvas: Node2D, p: Dictionary, hand: Texture2D) -> void:
	var grip: Vector2=p.grip
	var ray: Vector2=p.ray
	var shoulder: Vector2=p.shoulder
	var elbow := (shoulder.lerp(grip,0.48)+Vector2(2*p.flip,2)).round()
	for band in [[8,Color("#293a30")],[6,Color("#41633c")],[3,Color("#89a753")]]:
		var shift := Vector2.UP if band[0]==3 else Vector2.ZERO
		canvas.draw_line(shoulder+shift,elbow+shift,band[1],band[0])
		canvas.draw_line(elbow+shift,grip+shift,band[1],band[0])
		canvas.draw_rect(Rect2(elbow+shift-Vector2.ONE*band[0]*0.5,Vector2.ONE*band[0]),band[1])
	canvas.draw_set_transform(grip,ray.angle(),Vector2(0.79,p.flip*0.79))
	canvas.draw_texture(BLADE,Vector2(-7,-8))
	if p.frame>=6 and p.frame<=11:
		canvas.draw_rect(Rect2(7,-2,13,2),Color("#ffffff"))
		canvas.draw_rect(Rect2(19,-3,4,2),Color("#cdffff"))
	canvas.draw_set_transform(Vector2.ZERO)
	canvas.draw_texture_rect(hand,Rect2(grip-Vector2(4,4),Vector2(8,8)),false)

func draw_wave(canvas: Node2D, origin: Vector2, direction: Vector2, side: float, remaining: float) -> void:
	var index := roundi((DURATION-remaining)*60.0)-6
	if index<0 or index>=trails.size():
		return
	canvas.draw_set_transform(origin.round()+Vector2(0,2),direction.angle(),Vector2(1,side))
	canvas.draw_texture(trails[index],Vector2(-CENTER,-CENTER))
	canvas.draw_set_transform(Vector2.ZERO)

func impact(at: Vector2, direction: Vector2, fatal: bool) -> void:
	spark=at
	spark_ray=direction
	spark_life=0.15
	finishing=fatal

func draw_impact(canvas: Node2D) -> void:
	if spark_life<=0:
		return
	var t := 1.0-spark_life/0.15
	var size := 1.25 if finishing else 1.0
	for i in 8:
		var ray := spark_ray.rotated(0.28+i*TAU/8.0)
		var from := spark+ray*(2+t*17)*size
		var to := from+ray*(1.0-t)*size*(10 if i%2==0 else 5)
		var tint := Color("#fff7bc") if i%2==0 else Color("#ffa34d")
		tint.a=1.0-t*t
		canvas.draw_line(from.round(),to.round(),tint,2 if t<0.55 else 1)
	if t<0.3:
		canvas.draw_rect(Rect2(spark.round()-Vector2(3,3),Vector2(6,6)),Color.WHITE)

