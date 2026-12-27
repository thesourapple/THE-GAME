shader_type canvas_item;
render_mode unshaded;
varying vec4 tint;
void vertex(){
	tint = COLOR;
}

// Legacy 1 px / world unit artwork. At a stair-step corner continue the
// adjacent matching colour through the corner, never blend two palette colours.
// The room viewport and already dense sprites pass through unchanged.
void fragment(){
	vec2 step_uv = TEXTURE_PIXEL_SIZE;
	vec2 p = UV / step_uv;
	vec2 footprint = fwidth(p);
	vec2 d = fract(p)-0.5;
	if (max(footprint.x,footprint.y)<0.84 && min(footprint.x,footprint.y)>0.22 &&
			abs(d.x)+abs(d.y)>0.52 && min(abs(d.x),abs(d.y))>0.11) {
		vec2 h = vec2(sign(d.x)*step_uv.x,0.0);
		vec2 v = vec2(0.0,sign(d.y)*step_uv.y);
		vec4 a = texture(TEXTURE,UV+h);
		vec4 b = texture(TEXTURE,UV+v);
		vec4 c = texture(TEXTURE,UV-h);
		vec4 e = texture(TEXTURE,UV-v);
		if (distance(a,b)<0.03 && distance(a,c)>0.07 && distance(a,e)>0.07 &&
				distance(texture(TEXTURE,UV+h+v),a)<0.04) {
			COLOR = a*tint;
		}
	}
}
