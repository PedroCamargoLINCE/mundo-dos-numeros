shader_type canvas_item;
uniform vec2 centro = vec2(640.0, 360.0);
uniform float raio = 2000.0;
uniform vec4 cor : source_color = vec4(0.09, 0.14, 0.42, 1.0);
varying vec2 p;
void vertex() { p = VERTEX; }
void fragment() { COLOR = vec4(cor.rgb, smoothstep(raio - 1.5, raio + 1.5, distance(p, centro))); }
