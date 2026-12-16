shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;

uniform float grain : hint_range(0.0, 0.5) = 0.04;
uniform float desaturate : hint_range(0.0, 1.0) = 0.35;
uniform float vignette : hint_range(0.0, 1.0) = 0.3;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec3 col = texture(screen_tex, SCREEN_UV).rgb;

	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(col, vec3(lum), desaturate);

	float frame = floor(TIME * 24.0);
	float n = hash(SCREEN_UV * vec2(1931.0, 1373.0) + mod(frame, 97.0) * 1.37);
	col += (n - 0.5) * grain;

	vec2 c = SCREEN_UV - 0.5;
	col *= 1.0 - vignette * dot(c, c) * 2.0;

	COLOR = vec4(col, 1.0);
}
