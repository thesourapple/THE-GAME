extends "res://side/rooms/room_stage.gd"

# Runtime controls specific to the hoist and shutter. Static geometry
# and decoration are owned by the individual room classes.
var workshop
var daylight: ShaderMaterial
var _last := Vector3.INF
var _shadow := PackedVector2Array()
var _clerk_shadow := PackedVector2Array()

func _ready() -> void:
	super._ready()
	workshop = plan.by_id.bay
	daylight = paints.bay

func shadow_joints(actor: Node2D) -> PackedVector2Array:
	var points := PackedVector2Array()
	if actor and actor.visible and actor.pose.legs[0].size()>=3:
		var step := Vector2(384.0/size.x,216.0/size.y)
		points.append(actor.point(actor.pose.head).snapped(step))
		points.append(actor.point(actor.pose.hip).snapped(step))
		for leg in actor.pose.legs:
			points.append(actor.point(leg[1]).snapped(step))
			points.append(actor.point(leg[2]).snapped(step))
	return points

func sync(camera_left: float, opening: float, descent: float, hero: Node2D, clerk: Node2D = null) -> void:
	var state := Vector3(camera_left,roundf(112*opening),descent)
	var shadow := shadow_joints(hero)
	var other := shadow_joints(clerk)
	if state==_last and shadow==_shadow and other==_clerk_shadow:
		return
	if shadow!=_shadow:
		_shadow = shadow
		for material: ShaderMaterial in paints.values():
			material.set_shader_parameter("cast_shadow",not shadow.is_empty())
			if not shadow.is_empty():
				material.set_shader_parameter("joints",shadow)
	if other!=_clerk_shadow:
		_clerk_shadow = other
		for material: ShaderMaterial in [paints.shop,paints.stock]:
			material.set_shader_parameter("clerk_visible",not other.is_empty())
			if not other.is_empty():
				material.set_shader_parameter("clerk_joints",other)
	if state.x!=_last.x:
		align_camera(state.x+192)
	_last = state
	workshop.shutter.position.y = state.y
	workshop.platform.position.y = -state.z
	daylight.set_shader_parameter("travel",state.y)
	workshop.haze.set_shader_parameter("travel",state.y)
	daylight.set_shader_parameter("drop",state.z)
	render_target_update_mode = SubViewport.UPDATE_ONCE
