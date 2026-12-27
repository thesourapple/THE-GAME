shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://side/rooms/floor.gdshaderinc"
uniform vec3 light_tint : source_color = vec3(1.0);
varying vec3 site;

void vertex() {
	ground = UV2.x;
	site = vec3(VERTEX.x+VERTEX.z*floor_lock*UV2.x,-VERTEX.y,VERTEX.z);
}

void fragment() {
	vec2 joins = floor_edges(site.z);
	float edge = min(site.x-joins.x,joins.y-site.x);
	float lit = smoothstep(0.0,38.0,edge)*smoothstep(8.0,112.0,site.y);
	vec3 shade = COLOR.rgb*mix(vec3(0.48,0.52,0.60),light_tint,lit);
	ALBEDO = mix(shade,vec3(0.04,0.05,0.08),smoothstep(50.0,125.0,site.z));
}
