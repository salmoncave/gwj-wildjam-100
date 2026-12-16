shader_type spatial;
render_mode unshaded;

uniform bool use_alpha_channel;
uniform vec4 line_color: source_color;
uniform float line_width = 0.01;
uniform float radius = 0.5;
uniform float feather = 0.005;

float circle(vec2 position) {
	return smoothstep(radius, radius + feather, dot(position, position) * 4.0);
}

void fragment() {
	float dist = length(UV - vec2(0.5));
	//float radius = 0.5;
	//float line_width = 0.01;
	//vec3 line_color = vec3( 1.0, 1.0, 0.0 );

	if (dist > radius - line_width && dist < radius) {
		circle(UV);
		ALBEDO = line_color.xyz;
		if (use_alpha_channel){
			ALPHA = line_color.a;
			}
	} else {
		ALPHA = 0.0;
	}
}
