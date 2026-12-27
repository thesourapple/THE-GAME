extends RefCounted

# Author at this density at z=0. All travel, physics and anchors stay in world units.
const WORLD := Vector2i(384,216)
const NATIVE := Vector2i(640,360)
const UNIT := float(WORLD.x)/NATIVE.x
const STANDING_PX := 83
const CLEARANCE_PX := 99
const DOOR := CLEARANCE_PX*UNIT
const HANDLE := 48*UNIT

static func size_of(region: Rect2) -> Vector2:
	return region.size*UNIT
