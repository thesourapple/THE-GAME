shader_type spatial;
// Painted values stay stable in the 384x216 viewport. Trace the afternoon
// light back to the glazed doors. Coordinates match the meshes in bay.gd.
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D surfaces : source_color, filter_nearest, repeat_disable;
#include "res://side/bay_light.gdshaderinc"
#include "res://side/actor_shadow.gdshaderinc"
uniform float drop;
#include "res://side/rooms/floor.gdshaderinc"
uniform float art_offset;
varying vec3 site;

void vertex() {
	ground = UV2.x;
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	site = vec3(p.x, -p.y, p.z);
}

// Paint and recessed drains share the slab's coordinate system. A separate
// set of thin 3D boxes here would slide against the anchored concrete.
vec3 bay_markings(vec3 slab, float x, float z) {
	bool rail = (x>=821.0 && x<824.0) || (x>=1083.0 && x<1086.0);
	if (rail && z>=-114.0 && z<131.0 && mod(z+114.0,50.0)<45.0)
		return vec3(1.0,0.74,0.35);
	if (z>=36.0 && z<39.0 && x>=785.0 && x<1183.0 && mod(x-785.0,51.0)<41.0)
		return vec3(0.98,0.81,0.44);
	float drain = min(abs(x-902.5),abs(x-1058.5));
	if (drain<=10.5 && z>=-74.0 && z<0.0) {
		bool groove = drain<=8.5 && mod(z+71.0,8.0)<4.0;
		return groove ? vec3(0.09,0.12,0.15) : vec3(0.21,0.25,0.28);
	}
	return slab;
}

void fragment() {
	float surface_x = site.x+floor_correction(site.z);
	float x = surface_x+art_offset;
	float y = site.y;
	float z = site.z;
	float depth = z+128.0;
	vec2 ray = vec2(x,y)-depth*vec2(0.48,0.47);
	float sun = window_light(ray, 0.65 + depth*0.005);
	float entrance = floor_edges(z).x+art_offset;
	float from_wall = min(min(x-entrance, 1220.0-x), depth);
	float ao = mix(0.55,1.0,smoothstep(0.0,38.0,from_wall));
	vec3 base = COLOR.rgb;
	// Pigment is applied before daylight. The floor is sampled in world
	// coordinates, whereas the shutter's flaking paint rises with the slats.
	vec4 stain = vec4(0.0);
	if (ground>0.5 && z >= -128.0 && z < 135.0 && x >= 747.0 && x < 1220.0) {
		stain = texelFetch(surfaces, ivec2(int(x-747.0), int(z+324.0)), 0);
	} else if (y >= 60.0 && z < -122.0 && x >= 770.0 && x < 944.0 && y+travel >= 119.0 && y+travel < 169.0) {
		stain = texelFetch(surfaces, ivec2(int(x-770.0+292.0), int(y+travel-60.0)), 0);
	}
	base = mix(base,stain.rgb,stain.a*0.87);
	// The near beam, two uprights, deck and vehicle intercept the same ray.
	float at_posts = x-(z+30.0)*0.48;
	float columns = max(band(at_posts,884.0,899.0,1.5),band(at_posts,1040.0,1055.0,1.5));
	float behind_lift = smoothstep(-31.0,-28.0,z);
	float deck_y = y-(z+28.0)*0.47-drop;
	float chassis = band(at_posts,882.0,1053.0,2.0)*band(deck_y,60.0,113.0,2.0);
	sun *= 1.0-behind_lift*max(columns,chassis);
	float contact = band(x,830.0,1076.0,12.0)*band(z,-54.0,18.0,8.0);
	vec3 paint = base * mix(0.65,1.04,smoothstep(0.0,90.0,y));
	if (ground>0.5) {
		if (cast_shadow && z>0.0) {
			sun *= silhouette(vec2(surface_x,y)-z*vec2(0.48,0.47),joints);
		}
		vec2 slab = mod(vec2(x-795.0,z-13.0),vec2(85.0,59.0));
		float seam = max(1.0-step(0.95,slab.x),1.0-step(1.7,slab.y));
		paint = bay_markings(base*(1.0-0.24*seam),x,z);
		paint *= 1.0-contact*(0.18+drop*0.007);
		float chest = band(x,1052.0,1132.0,5.0)*band(z,-40.0,-8.0,4.0);
		paint *= ao*(1.0-0.50*chest);
		float wrecks = max(band(x,759.0,825.0,8.0),band(x,940.0,1072.0,10.0));
		float underbody = wrecks*band(z,-107.0,-76.0,7.0);
		paint *= 1.0-0.55*underbody;
		sun *= 1.0-wrecks*band(z,-123.0,-67.0,7.0);
		sun *= 1.0-band(x-z*0.48,1055.0,1130.0,1.5)*band(z,0.0,68.0,1.0);
		paint *= vec3(0.74,0.77,0.82);
	} else {
		paint *= mix(0.70,1.0,smoothstep(0.0,45.0,170.0-y));
	}
	float edge = min(x-entrance,1220.0-x);
	sun *= smoothstep(0.0,22.0,depth);
	vec3 warm = paint*vec3(1.88,1.50,0.98) + vec3(0.27,0.23,0.12);
	vec3 shade = mix(paint,warm,sun);
	float bounce = (1.0-smoothstep(0.0,95.0,depth))*band(y,40.0,167.0,36.0);
	shade += bounce*vec3(0.12,0.083,0.045);
	shade *= mix(vec3(0.46,0.50,0.60),vec3(1.0),smoothstep(0.0,88.0,edge));
	shade *= 0.59+0.41*smoothstep(18.0,73.0,y);
	shade = mix(shade,vec3(0.037,0.052,0.09),0.94*smoothstep(36.0,111.0,z));
	ALBEDO = shade;
}
