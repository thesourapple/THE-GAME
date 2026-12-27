extends RefCounted

# Work in screen space. The sign is committed only after a target has stayed
# past the far edge of the dead band. Yaw is the continuous shoulder turn.
const BAND := 8.0
const DWELL := 0.045
const TURN_TIME := 0.17
const PITCH_LIMIT := 1.41
var yaw := 1.0
var pitch := 0.0
var side := 1
var dwell := 0.0
var waiting := false
var locked_point := Vector2.ZERO
var pending_sec := 0.0

func reset(direction := 1) -> void:
	side = direction
	yaw = float(direction)
	pitch = 0
	dwell = 0
	cancel()

func cancel() -> void:
	waiting = false
	pending_sec = 0

func request(point: Vector2) -> void:
	if waiting:
		return
	waiting = true
	locked_point = point
	pending_sec = 0

func update(dt: float, point: Vector2, shoulder: Vector2, pivot_x: float) -> void:
	if waiting:
		pending_sec += dt
	var goal := locked_point if waiting else point
	var offset := goal - shoulder
	# Facing follows the stable point between the feet, not the swaying chest.
	var horizontal := goal.x-pivot_x
	if absf(horizontal) > BAND or (waiting and absf(horizontal) > 1.0):
		if horizontal*side < 0:
			dwell += dt
			if dwell >= DWELL or waiting:
				side = -side
				dwell = 0
		else:
			dwell = 0
	else:
		dwell = 0
	yaw = move_toward(yaw,float(side),2.0*dt/TURN_TIME)
	if offset.length_squared() < 9:
		return
	var desired := atan2(-offset.y,absf(offset.x)) - asin(1.25 / maxf(9,offset.length()))
	desired = clampf(desired,-PITCH_LIMIT,PITCH_LIMIT)
	# Bound angular speed as well as smoothing, even if the mouse teleports.
	var rate := 21.0 if waiting else 15.0
	var change := (desired-pitch)*(1.0-exp(-rate*dt))
	pitch += clampf(change,-rate*dt,rate*dt)

func can_fire(shoulder: Vector2) -> bool:
	if not waiting or yaw*side < 0.80:
		return false
	var offset := locked_point-shoulder
	var angle := atan2(-offset.y,absf(offset.x)) - asin(1.25 / maxf(9,offset.length()))
	return absf(angle-pitch) < 0.115 or pending_sec>=0.19
