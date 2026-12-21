shader_type canvas_item;

uniform float mass : hint_range(0.0, 1.0);

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	vec2 edge = abs(p) - 0.68;
	float d = length(max(edge, vec2(0.0))) + min(max(edge.x, edge.y), 0.0) - 0.29;
	float aa = max(fwidth(d), 0.006);
	float rim = 1.0 - smoothstep(0.01, 0.16, abs(d + 0.045));
	float light = sin(TIME * 2.0 + p.y * 4.0 + sin(p.x * 5.0));
	float heat = 0.5 + 0.25 * light + 0.25 * mass;
	vec3 body = mix(vec3(0.43, 0.004, 0.062), vec3(0.99, 0.043, 0.012),
			smoothstep(-0.95, -0.1, d) * 0.76 + 0.24 * heat);
	float shine = length((p + vec2(0.55, 0.76)) * vec2(0.57, 1.7));
	body += vec3(0.55, 0.24, 0.095) * pow(abs(p.y), 3.0);
	body += vec3(0.56, 0.36, 0.22) * rim;
	body += vec3(1.0, 0.96, 0.77) * (1.0 - smoothstep(0.025, 0.19, shine));
	body += vec3(0.85, 0.65, 0.37) * (1.0 - smoothstep(0.0, 0.1, distance(p, vec2(0.71, 0.74))));
	COLOR = vec4(body, (0.92 + 0.08 * rim) * (1.0 - smoothstep(-aa, aa, d)));
}
