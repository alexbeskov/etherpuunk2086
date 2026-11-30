shader_type canvas_item;

uniform float lamp_level : hint_range(0.0, 1.0) = 1.0;
uniform float cinematic_strength : hint_range(0.0, 1.0) = 0.0;

float luminance(vec3 color) {
	return dot(color, vec3(0.2126, 0.7152, 0.0722));
}

float soft_oval(vec2 uv, vec2 center, vec2 radius) {
	return 1.0 - smoothstep(0.12, 1.0, length((uv - center) / radius));
}

vec3 cinematic_grade(vec3 room, vec2 uv, float practical_light) {
	float shadows = 1.0 - smoothstep(0.12, 0.56, luminance(room));
	float edge = smoothstep(0.24, 0.77, length((uv - vec2(0.55, 0.46)) * vec2(1.25, 0.98)));
	float near_floor = smoothstep(0.62, 0.94, uv.y);
	float indirect = 1.0 - practical_light;
	float falloff = (edge * (0.12 + 0.14 * shadows) + near_floor * 0.11 + shadows * 0.05)
		* (0.20 + 0.80 * indirect);
	vec3 graded = room * (1.0 - falloff);
	graded *= mix(vec3(1.0), vec3(0.91, 0.96, 1.0), shadows * indirect);

	// Keep the glass haze on distant blue midtones, away from dark window frames and bright signs.
	float glass = soft_oval(uv, vec2(0.66, 0.326), vec2(0.45, 0.09));
	float blue = smoothstep(0.025, 0.21, room.b - room.r);
	float midtones = smoothstep(0.08, 0.26, luminance(room)) * shadows;
	graded = mix(graded, vec3(0.20, 0.28, 0.40), glass * blue * midtones * 0.19);

	float lamp_halo = soft_oval(uv, vec2(0.396, 0.448), vec2(0.14, 0.066)) * lamp_level;
	graded += vec3(0.036, 0.018, 0.008) * lamp_halo;
	return mix(room, graded, cinematic_strength);
}

void fragment() {
	vec4 plate = texture(TEXTURE, UV);
	vec2 lamp_delta = (UV - vec2(0.396, 0.448)) / vec2(0.092, 0.058);
	vec2 desk_delta = (UV - vec2(0.33, 0.542)) / vec2(0.42, 0.15);
	vec2 wall_delta = (UV - vec2(0.115, 0.488)) / vec2(0.22, 0.16);
	float bulb = 1.0 - smoothstep(0.18, 0.96, length(lamp_delta));
	float desk = 1.0 - smoothstep(0.22, 1.0, length(desk_delta));
	float wall = 1.0 - smoothstep(0.2, 1.0, length(wall_delta));
	float amber = smoothstep(0.025, 0.31, plate.r - plate.b);
	float spill = max(desk, wall * 0.73) * (0.43 + amber * 0.57);
	float amount = (1.0 - lamp_level) * max(bulb, spill);
	vec3 unlit = mix(plate.rgb * vec3(0.38, 0.43, 0.61),
		luminance(plate.rgb) * vec3(0.14, 0.18, 0.29), max(amber * 0.64, bulb * 0.82));
	vec3 room = mix(plate.rgb, unlit, amount);

	float monitor = soft_oval(UV, vec2(0.676, 0.479), vec2(0.168, 0.087)) * 0.65;
	float practical = max(max(bulb, desk * 0.78) * lamp_level, monitor);
	COLOR = vec4(cinematic_grade(room, UV, practical), plate.a);
}
