shader_type canvas_item;
uniform float forca = 0.0;
uniform vec4 cor : source_color = vec4(0.91, 0.13, 0.23, 1.0);
void fragment() {
	vec2 q = abs(UV - 0.5) * 2.0;
	float b = smoothstep(0.78, 1.3, length(q * vec2(0.92, 1.0)));
	COLOR = vec4(cor.rgb, b * forca * 0.6);
}
