shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float spin;

vec2 rotate_pair(vec2 p, float a) {
	return mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p;
}

void vertex() {
	float phase = spin + mod(float(INSTANCE_ID), 157.0) * 0.04;
	VERTEX.xy = rotate_pair(VERTEX.xy, 0.14);
	VERTEX.yz = rotate_pair(VERTEX.yz, 0.08);
	VERTEX.zx = rotate_pair(VERTEX.zx, phase);
	VERTEX.y += sin(phase) * 0.045;
}

void fragment() {
	vec3 tint = COLOR.rgb;
	if (!OUTPUT_IS_SRGB) {
		tint = mix(pow((tint + 0.055) / 1.055, vec3(2.4)), tint / 12.92, lessThanEqual(tint, vec3(0.04045)));
	}
	ALBEDO = tint;
}
