shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, fog_disabled;
#include "res://side/bay_light.gdshaderinc"

// Two shallow layers of suspended dust, one behind the wrecks and one
// between the wrecks and the lift. Solid objects occlude them by depth.
uniform float art_offset;
varying vec2 ray;
varying vec2 step_uv;
varying float near_layer;
varying vec2 site;
void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	site = vec2(p.x+art_offset, -p.y);
	vec2 eye = vec2(CAMERA_POSITION_WORLD.x+art_offset, -CAMERA_POSITION_WORLD.y);
	vec2 slope = (site-eye)/(CAMERA_POSITION_WORLD.z-p.z);
	near_layer = step(-78.0,p.z);
	step_uv = slope+vec2(0.48,0.47);
	// Project the ray through this point to the window, then sample
	// towards the eye along the same line for a soft shaft of light.
	ray = site+slope*(128.0+p.z);
}
void fragment() {
	float d = 6.0+near_layer*45.0;
	float blur = 3.5+near_layer*3.0;
	float scatter = window_light(ray-step_uv*d,blur)
		+window_light(ray-step_uv*(d+15.0),blur)
		+window_light(ray-step_uv*(d+30.0),blur);
	float fade = smoothstep(0.0,35.0,min(site.x-747.0,1220.0-site.x));
	float high = smoothstep(41.0,81.0,site.y);
	float low = 1.0-smoothstep(142.0,171.0,site.y);
	float glow = 1.0-smoothstep(4.0,69.0,abs(ray.y-81.0));
	ALBEDO = mix(vec3(1.0,0.89,0.66),vec3(0.99,0.75,0.45),near_layer);
	ALPHA = fade*high*low*(scatter*mix(0.075,0.052,near_layer)+glow*0.045);
}
