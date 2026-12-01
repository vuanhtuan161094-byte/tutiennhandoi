shader_type canvas_item;
render_mode unshaded;
uniform float clock = 0.0;
uniform float phase = 0.0;
uniform float strength : hint_range(0.0,1.0) = 0.7;
void fragment() {
	vec4 tex = texture(TEXTURE,UV);
	vec4 tint = COLOR;
	// Illuminate only pre-existing blue/cyan pixels, preserve dark blade and alpha.
	float gate = smoothstep(0.38,0.86,max(tex.b,tex.g)) * smoothstep(0.03,0.32,tex.b-tex.r);
	float band = pow(max(0.0,1.0-abs(fract(UV.y*2.0-clock*2.6+phase)-0.5)*2.0),5.0);
	float shimmer = gate*band*strength;
	vec3 lit = mix(tex.rgb,vec3(0.68,0.94,1.0),shimmer*0.70);
	COLOR = vec4(lit,tex.a)*tint;
}
