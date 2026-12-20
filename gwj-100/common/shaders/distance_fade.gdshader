shader_type spatial;
render_mode unshaded;

global uniform vec3 camera_pos;

global uniform float far_distance;

varying vec3 world_vertex;

uniform vec4 close_color : source_color = vec4(0.94, 0.54, 0.15, 1.0);
uniform vec4 far_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void vertex() {
	world_vertex = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
// Calculate the distance between the fragment and the character
	float chardistance = length(camera_pos - world_vertex);
    
// Calculate the alpha value based on the distance
	float percent_distance = clamp(chardistance, 0.0, far_distance) / far_distance;
	ALBEDO = mix(
		close_color, far_color, percent_distance
		).xyz;
}