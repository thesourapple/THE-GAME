// Only horizontal ground triangles carry the second UV tag. This keeps
// the correction off the furniture, door returns and moving lift.
uniform float floor_lock;
varying flat float ground;
float floor_correction(float z) {
	return ground*z*floor_lock;
}

// Edges stay at a constant world X. Apply the same texture-coordinate
// correction to the edge distance as to the painted floor.
uniform vec2 room_span;
vec2 floor_edges(float z) {
	return room_span + vec2(floor_correction(z));
}
