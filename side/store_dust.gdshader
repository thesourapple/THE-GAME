shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, fog_disabled;
#include "res://side/light_band.gdshaderinc"
#include "res://side/store_sun.gdshaderinc"
uniform float art_offset;
varying vec2 wall;
varying vec2 slope;
varying vec3 site;
void vertex() {
	vec3 p = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	site = vec3(p.x+art_offset,-p.y,p.z);
	vec2 eye = vec2(CAMERA_POSITION_WORLD.x+art_offset,-CAMERA_POSITION_WORLD.y);
	slope = (site.xy-eye)/(CAMERA_POSITION_WORLD.z-p.z);
	wall = site.xy+slope*(p.z+128.0);
}
void fragment() {
	bool back = site.x > 478.0;
	float near_plane = step(-70.0,site.z);
	float d = 9.0+near_plane*48.0;
	float blur = 1.8+near_plane*2.6;
	vec2 step_uv = slope+sun_slope(back);
	float air = through_glass(wall-d*step_uv,back,blur);
	air += through_glass(wall-(d+14.0)*step_uv,back,blur);
	air += through_glass(wall-(d+29.0)*step_uv,back,blur);
	float aperture = smoothstep(40.0,84.0,site.y)*(1.0-smoothstep(143.0,170.0,site.y));
	aperture *= smoothstep(0.0,38.0,abs(site.x-478.0));
	ALBEDO = back ? vec3(0.69,0.86,1.0) : vec3(1.0,0.81,0.50);
	ALPHA = air*aperture*(back?0.055:0.066);
}
