uniform vec2 joints[6];
uniform bool cast_shadow = false;

float limb(vec2 point,vec2 a,vec2 b) {
	vec2 dir = b-a;
	float along = clamp(dot(point-a,dir)/max(0.001,dot(dir,dir)),0.0,1.0);
	return distance(point,a+along*dir);
}

// Intersect the ray with the actor's plane. The shadow shortens when
// crouching and breaks at the same window mullions as the sunlight.
float silhouette(vec2 point, vec2 pose[6]) {
	float body = limb(point,pose[0],pose[1])-5.5;
	float a = min(limb(point,pose[1],pose[2]),limb(point,pose[2],pose[3]));
	float b = min(limb(point,pose[1],pose[4]),limb(point,pose[4],pose[5]));
	return smoothstep(-0.65,0.65,min(body,min(a,b)-3.0));
}
