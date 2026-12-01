shader_type canvas_item;
render_mode unshaded;
uniform float clock = 0.0;
uniform float phase = 0.0;
uniform float strength : hint_range(0.0,1.0) = 0.7;
varying vec4 vertex_tint;
void vertex() {
    vertex_tint = COLOR;
}
void fragment() {
    vec4 tex = texture(TEXTURE,UV);
    // COLOR already contains the sampled texture in fragment. Use vertex tint instead.
    float blue = smoothstep(0.05,0.4,tex.b-tex.r);
    float value = max(tex.b,tex.g);
    float gate = blue*smoothstep(0.30,0.85,value);
    float band = pow(max(0.0,1.0-abs(fract(UV.y*1.5-clock*2.8+phase)-0.5)*2.0),4.0);
    vec3 lit = mix(tex.rgb,vec3(0.16,0.75,1.0),gate*0.22*strength);
    lit = mix(lit,vec3(0.73,0.95,1.0),gate*band*strength*0.65);
    COLOR = vec4(lit,tex.a)*vertex_tint;
}
