extends RefCounted

# Local space in sprite pixels, up = positive Y. Two contacts per 48 px.
const STRIDE := 48.0
const WALK_TIME := 1.20
const ANKLES := [
	[11, 2.45, 13],
	[9, 2.3, 4],
	[7, 2.25, 0],
	[5, 2.25, 0],
	[3, 2.25, 0],
	[1, 2.25, 0],
	[-1, 2.25, 0],
	[-3, 2.25, 0],
	[-5, 2.25, 0],
	[-7, 2.25, 0],
	[-9, 2.55, -5],
	[-10.9, 3.28, -15],
	[-12.3, 4.52, -32],
	[-12.9, 5.42, -50],
	[-12.5, 6.35, -56],
	[-10.9, 7.2, -51],
	[-8.4, 7.6, -41],
	[-5.7, 7.6, -31],
	[-2.6, 7.1, -21],
	[0.6, 6.5, -12],
	[4, 5.7, -3],
	[7.2, 4.7, 7],
	[9.8, 3.8, 14],
	[11.1, 3, 16],
]

# The 20 keys and timing from the side-view study.
# ms, distance, pelvis, shoulder, skull, tilt, near knee/heel/toe,
# far knee/heel/toe, near elbow/wrist, far elbow/wrist.
const ROLL_TIME := 0.65
const ROLL := [
	[40, 0, Vector2(-1, 22), Vector2(3, 35), Vector2(6, 42), 14, Vector2(6, 12), Vector2(4, 2.25), 0, Vector2(-6, 12), Vector2(-6, 2.25), 0, Vector2(-1, 27), Vector2(5, 21), Vector2(6, 27), Vector2(11, 22)],
	[40, 0, Vector2(-2, 18), Vector2(5, 30), Vector2(10, 36), 24, Vector2(7, 12), Vector2(4, 2.25), 0, Vector2(-3, 8), Vector2(-8, 2.25), 0, Vector2(3, 21), Vector2(10, 17), Vector2(9, 22), Vector2(16, 20)],
	[35, 1, Vector2(-3, 14), Vector2(7, 23), Vector2(13, 27), 53, Vector2(8, 11), Vector2(4, 2.25), 0, Vector2(-4, 4.5), Vector2(-12, 3.8), -23, Vector2(10, 15), Vector2(15, 9), Vector2(14, 18), Vector2(20, 12)],
	[35, 3, Vector2(-4, 14), Vector2(9, 18), Vector2(15, 18), 85, Vector2(6, 10), Vector2(3, 2.25), -3, Vector2(-8, 5), Vector2(-17, 4.9), -37, Vector2(14, 11), Vector2(17, 3), Vector2(17, 13), Vector2(22, 6)],
	[30, 6, Vector2(-5, 17), Vector2(8, 13), Vector2(12, 9.5), 123, Vector2(2, 8.6), Vector2(-7, 4), -26, Vector2(-12, 9), Vector2(-22, 7), -42, Vector2(14, 8), Vector2(15, 1.95), Vector2(17, 10), Vector2(20, 1.9)],
	[25, 10, Vector2(-5, 20), Vector2(6, 10), Vector2(7.4, 7), 153, Vector2(-6, 9), Vector2(-16, 9), -70, Vector2(-15, 15), Vector2(-24, 15), -84, Vector2(13, 7), Vector2(10, 2), Vector2(15, 9), Vector2(15, 1.9)],
	[25, 15, Vector2(-3, 21), Vector2(5, 7), Vector2(2, 6.6), 175, Vector2(-10, 13), Vector2(-18, 19), -113, Vector2(-14, 19), Vector2(-21, 25), -117, Vector2(12, 4.9), Vector2(6, 2.1), Vector2(11, 7), Vector2(10, 2.2)],
	[25, 20, Vector2(0, 19.5), Vector2(4, 5.9), Vector2(-1.9, 6.4), 194, Vector2(-10, 16), Vector2(-14, 26), -146, Vector2(-10, 20), Vector2(-11, 31), -145, Vector2(9, 2.9), Vector2(2, 2.6), Vector2(10, 5), Vector2(5, 2.5)],
	[25, 25, Vector2(4, 17), Vector2(0, 4.9), Vector2(-6, 6.3), 211, Vector2(-7, 18), Vector2(-7, 29), -155, Vector2(-6, 21), Vector2(-3, 31), -167, Vector2(5, 3), Vector2(-2, 2.1), Vector2(7, 5), Vector2(2, 2.7)],
	[25, 29, Vector2(6, 13), Vector2(-4, 4.8), Vector2(-10, 6.4), 237, Vector2(-4, 19), Vector2(2, 28), -185, Vector2(-3, 20), Vector2(5, 27), 168, Vector2(2, 4.1), Vector2(3, 12), Vector2(2, 8), Vector2(1, 15)],
	[25, 33, Vector2(6, 9), Vector2(-7, 4.9), Vector2(-13, 7.4), 268, Vector2(0, 18), Vector2(10, 24), 145, Vector2(2, 19), Vector2(13, 22), 152, Vector2(1, 5), Vector2(4, 12), Vector2(0, 11), Vector2(6, 16)],
	[25, 37, Vector2(5, 5), Vector2(-8, 7), Vector2(-14, 12), 290, Vector2(5, 16), Vector2(15, 16), 115, Vector2(8, 15), Vector2(18, 11), 92, Vector2(0, 6), Vector2(6, 11), Vector2(-4, 12), Vector2(3, 17)],
	[25, 41, Vector2(2, 4.6), Vector2(-8, 11), Vector2(-11, 17), 317, Vector2(8, 14), Vector2(16, 7), 50, Vector2(12, 10), Vector2(20, 4), 35, Vector2(0, 10), Vector2(6, 15), Vector2(-10, 6.5), Vector2(-11, 2)],
	[30, 44, Vector2(-1, 4.7), Vector2(-6, 16), Vector2(-6, 23), 340, Vector2(8, 12), Vector2(14, 2.7), 15, Vector2(9.3, 8), Vector2(17, 2.25), 0, Vector2(1, 14), Vector2(8, 17), Vector2(-11, 10), Vector2(-12, 2)],
	[35, 47, Vector2(-3, 5), Vector2(0, 18), Vector2(2, 25), 372, Vector2(7.5, 12), Vector2(11, 2.25), 0, Vector2(7, 8), Vector2(10, 3.5), 24, Vector2(6, 14), Vector2(13, 18), Vector2(-9, 12), Vector2(-11, 3)],
	[40, 50, Vector2(-3, 8), Vector2(4, 20), Vector2(9, 26), 390, Vector2(7, 13), Vector2(8, 2.25), 0, Vector2(5, 8), Vector2(2, 2.8), -17, Vector2(10, 14), Vector2(17, 15), Vector2(-5, 14), Vector2(-11, 9)],
	[40, 52, Vector2(-2, 11), Vector2(6, 22), Vector2(11, 27), 390, Vector2(8, 14), Vector2(6, 2.25), 0, Vector2(2, 6), Vector2(-6, 3.8), -20, Vector2(12, 16), Vector2(18, 13), Vector2(-2, 17), Vector2(-7, 12)],
	[40, 53, Vector2(-2, 15), Vector2(5, 27), Vector2(10, 32), 386, Vector2(9, 12), Vector2(5, 2.25), 0, Vector2(1, 6), Vector2(-8, 4.3), -34, Vector2(8, 19), Vector2(14, 14), Vector2(-1, 21), Vector2(-4, 14)],
	[45, 54, Vector2(-1, 20), Vector2(3, 33), Vector2(6, 39), 377, Vector2(8, 12), Vector2(4, 2.25), 0, Vector2(0, 10), Vector2(-7, 3), -12, Vector2(3, 25), Vector2(7, 18), Vector2(-1, 25), Vector2(-1, 17)],
	[40, 55, Vector2(0, 23.6), Vector2(1.4, 37.4), Vector2(3.4, 44.3), 368, Vector2(6, 12), Vector2(3.6, 2.25), 0, Vector2(1, 12), Vector2(-4, 2.25), 0, Vector2(-1, 29), Vector2(2, 21), Vector2(0, 29), Vector2(2, 21)],
]

static func roll_frame(seconds: float) -> float:
	var ms := seconds * 1000.0
	for i in ROLL.size() - 1:
		if ms < ROLL[i][0]:
			return i + ms / ROLL[i][0]
		ms -= ROLL[i][0]
	return ROLL.size() - 1.0

static func distance(seconds: float) -> float:
	var f := roll_frame(seconds)
	var i := int(f)
	return lerpf(ROLL[i][1], ROLL[mini(i + 1, ROLL.size() - 1)][1], f - i)
