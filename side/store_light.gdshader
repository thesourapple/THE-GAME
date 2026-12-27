shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D marks : source_color, filter_nearest, repeat_disable;
#include "res://side/light_band.gdshaderinc"
#include "res://side/store_sun.gdshaderinc"
#include "res://side/actor_shadow.gdshaderinc"
uniform vec2 clerk_joints[6];
uniform bool clerk_visible = false;
#include "res://side/rooms/floor.gdshaderinc"
uniform float art_offset;
uniform bool stockroom;
varying vec3 site;
void vertex() {
	ground = UV2.x;
	vec3 p = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	site = vec3(p.x,-p.y,p.z);
}
void fragment() {
	float surface_x = site.x+floor_correction(site.z);
	float x = surface_x+art_offset;
	float object_x = site.x+art_offset;
	float y = site.y;
	float z = site.z;
	vec2 joins = floor_edges(z)+art_offset;
	bool back = stockroom;
	vec2 slope = sun_slope(back);
	float d = z+128.0;
	vec2 ray = vec2(x,y)-d*slope;
	float sun = through_glass(ray,back,0.75+max(d,0.0)*0.005)*smoothstep(8.0,20.0,d);
	float edge = min(x-joins.x,joins.y-x);
	vec3 paint = COLOR.rgb;
	if (ground>0.5) {
		float pitch = back?57.0:27.0;
		vec2 uv = (vec2(x,z)+vec2(11.0,9.0))/pitch;
		vec2 seam = abs(fract(uv)-0.5)*pitch;
		float grout = smoothstep(0.28,0.74,min(seam.x,seam.y));
		float tile = mod(floor(uv.x)+floor(uv.y),2.0);
		vec4 wear = x>=0.0 && x<747.0 && z>=-128.0 && z<136.0 ? texelFetch(marks,ivec2(int(x*0.5),244+int((z+128.0)*0.5)),0) : vec4(0.0);
		paint *= mix(0.48,1.0,grout)*(1.0-tile*(back?0.03:0.095));
		paint = mix(paint,wear.rgb,0.78*wear.a);
		paint *= 0.72;
		float rack = max(band(object_x,199.0,346.0,4.0),band(object_x,375.0,460.0,4.0));
		float bench = max(band(object_x,86.0,177.0,6.0),band(object_x,525.0,624.0,5.0));
		float racks = max(rack*band(z,-123.0,-56.0,10.0),bench*band(z,-44.0,1.5,6.0));
		float boxes = band(object_x,639.0,739.0,9.0)*band(z,-103.0,-35.0,5.0);
		paint *= 1.0-0.58*max(racks,boxes);
		float aisle = max(band(object_x,187.0,219.0,5.0),band(object_x,355.0,387.0,5.0));
		paint *= 1.0-0.68*aisle*band(z,29.0,97.0,7.0);
		sun *= 1.0-aisle*band(z,27.0,106.0,5.0);
		float past = x-slope.x*z;
		float counter = back?band(past,525.0,625.0,2.0):band(past,86.0,178.0,2.0);
		sun *= 1.0-counter*band(z,-42.0,62.0,2.0);
		if (sun>0.0 && z>0.0) {
			vec2 p = vec2(surface_x,y)-z*slope;
			if (cast_shadow) sun *= silhouette(p,joints);
			if (clerk_visible) sun *= silhouette(p,clerk_joints);
		}
	} else {
		paint *= 0.55+0.45*smoothstep(13.0,68.0,y);
		sun *= 0.68;
	}
	float ao = smoothstep(0.0,23.0,d);
	paint *= (0.56+ao*0.44)*(0.62+0.38*smoothstep(0.0,42.0,edge));
	vec3 hot = back ? paint*vec3(1.18,1.54,1.7)+vec3(0.10,0.12,0.16)
					: paint*vec3(1.86,1.44,1.03)+vec3(0.25,0.19,0.12);
	vec3 result = mix(paint,hot,sun);
	if(z< -133.0) result = mix(COLOR.rgb,vec3(1.0,0.78,0.55),0.38);
	ALBEDO = mix(result,vec3(0.041,0.054,0.09),smoothstep(30.0,113.0,z));
}
