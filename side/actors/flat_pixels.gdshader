shader_type canvas_item;
render_mode unshaded;

// Assembly in the actor's coordinate system gives all rotated pieces the
// same pixel grid. Subpixel movement of the whole figure still reaches the
// window normally. Silhouettes, contact shadows and UI are left alone.
varying vec2 joint_space;
varying vec4 ink;

void vertex() {
	joint_space = VERTEX;
	ink = COLOR;
}

void fragment() {
	// Only the 40x40 body cells are drawn as quads in joint space.
	if (abs(TEXTURE_PIXEL_SIZE.y - 1.0/40.0) < 0.00001) {
		vec2 delta = floor(joint_space) + 0.5 - joint_space;
		vec2 texel = UV + dFdx(UV) * (delta.x / dFdx(joint_space.x))
		                + dFdy(UV) * (delta.y / dFdy(joint_space.y));
		COLOR = texture(TEXTURE, texel) * ink;
	}
}
