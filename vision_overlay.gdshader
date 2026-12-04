shader_type canvas_item;

## Darkens everything outside the player's vision cone.
## Uses world-space fragment positions from the overlay polygon.

uniform vec2 player_world = vec2(0.0);
uniform float cone_rotation = 0.0;
uniform float half_angle = 0.6;
uniform float cone_length = 1000.0;
uniform float darkness_alpha = 0.05;
uniform float inner_lit_radius = 28.0;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 delta = world_pos - player_world;
	float dist = length(delta);

	if (dist <= inner_lit_radius) {
		COLOR = vec4(0.0, 0.0, 0.0, 0.0);
		return;
	}

	float ang = atan(delta.y, delta.x);
	float diff = abs(atan(sin(ang - cone_rotation), cos(ang - cone_rotation)));
	bool in_cone = dist <= cone_length && diff <= half_angle;

	if (in_cone) {
		COLOR = vec4(0.0, 0.0, 0.0, 0.0);
	} else {
		COLOR = vec4(0.0, 0.0, 0.0, darkness_alpha);
	}
}
