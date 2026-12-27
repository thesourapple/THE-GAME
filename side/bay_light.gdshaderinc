uniform float travel;

#include "res://side/light_band.gdshaderinc"

// Frame, mullions and the rising bottom edge stay registered to the actual
// geometry. The penumbra grows slightly towards the viewer.
float window_light(vec2 point, float spread) {
	float shutter_y = point.y + travel;
	float open = smoothstep(170.0-spread, 170.0+spread, shutter_y);
	float glass = band(shutter_y, 61.0, 119.0, spread)
		* (1.0-band(shutter_y, 88.0, 92.0, spread));
	float bars = 1.0-band(abs(point.x-857.0), 27.5, 30.5, spread);
	float left = band(point.x, 770.0, 944.0, spread) * max(open, bars*glass);
	float fixed_panes = band(point.x, 969.0, 1137.0, spread)
		* band(point.y, 53.0, 136.0, spread)
		* (1.0-band(abs(point.x-1053.0), 26.0, 30.0, spread))
		* (1.0-band(point.y, 92.0, 96.0, spread));
	return max(left*smoothstep(58.0,62.0,point.y),fixed_panes);
}
