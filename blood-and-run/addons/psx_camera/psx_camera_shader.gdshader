shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, fog_disabled;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

uniform vec3 fog_color : source_color = vec3(0.25, 0.12, 0.35);
uniform float fog_start : hint_range(0.0, 500.0) = 5.0;
uniform float fog_end : hint_range(1.0, 1000.0) = 60.0;
uniform float fog_density : hint_range(0.0, 1.0) = 1.0;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	vec3 screen_color = texture(screen_texture, SCREEN_UV).rgb;
	float depth = texture(depth_texture, SCREEN_UV).x;
	
	// Преобразование Reversed-Z глубины в линейную дистанцию (в метрах)
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	view.xyz /= view.w;
	float linear_depth = -view.z;
	
	// Плавный градиент от fog_start до fog_end
	float fog_factor = smoothstep(fog_start, fog_end, linear_depth) * fog_density;
	
	// Не закрашиваем небо, если нужно (уберите if, если небо тоже должно быть в тумане)
	if (depth <= 0.0001) {
		fog_factor = fog_density;
	}
	
	ALBEDO = mix(screen_color, fog_color, fog_factor);
}
