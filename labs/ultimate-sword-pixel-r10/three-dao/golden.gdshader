shader_type canvas_item;
void fragment() {
 vec4 c=COLOR;
 float v=dot(c.rgb,vec3(0.299,0.587,0.114));
 vec3 gold=mix(vec3(0.50,0.23,0.035),vec3(1.0,0.86,0.38),smoothstep(0.05,0.85,v));
 COLOR=vec4(gold,c.a);
}
