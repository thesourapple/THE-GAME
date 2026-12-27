// The road faces the late sun. The narrow slats at the back of the
// storeroom face the sky and cast cooler, steeper stripes of light.
vec2 sun_slope(bool stock) {
	return stock ? vec2(-0.38,0.72) : vec2(0.52,0.51);
}

float through_glass(vec2 p, bool stock, float blur) {
	if(stock){
		float fins = 1.0-band(mod(p.y-49.0,11.0),4.0,7.0,blur);
		return band(p.x,542.0,642.0,blur)*band(p.y,45.0,92.0,blur)
			*(1.0-band(abs(p.x-593.0),15.0,18.0,blur))*fins;
	}
	float glass = band(p.x,88.0,394.0,blur)*band(p.y,54.0,131.0,blur);
	float bars = max(band(p.x,145.0,149.0,blur),band(p.x,206.0,215.0,blur));
	bars = max(bars,max(band(p.x,266.0,270.0,blur),band(p.x,331.0,335.0,blur)));
	return glass*(1.0-bars)*(1.0-band(p.y,74.0,78.0,blur));
}
