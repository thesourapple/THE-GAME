float band(float t, float lo, float hi, float edge) {
	return smoothstep(lo-edge, lo+edge, t) * (1.0-smoothstep(hi-edge, hi+edge, t));
}
