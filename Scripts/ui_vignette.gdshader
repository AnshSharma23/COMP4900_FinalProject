shader_type canvas_item;

uniform vec4 vignette_color : source_color = vec4(1.0, 1.0, 1.0, 0.2);
uniform float inner_radius : hint_range(0.0, 1.0) = 0.85;
uniform float outer_radius : hint_range(0.0, 1.5) = 1.3;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	float dist = distance(UV, vec2(0.5)) * 2.0;
	float vignette = smoothstep(inner_radius, outer_radius, dist);
	COLOR = vec4(vignette_color.rgb, vignette * vignette_color.a);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
