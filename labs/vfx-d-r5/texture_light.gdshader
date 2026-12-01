shader_type canvas_item;
render_mode unshaded, blend_add;
uniform vec4 tint : source_color = vec4(0.4,0.9,0.8,1.0);
uniform float power : hint_range(0.0, 2.0) = 1.0;
void fragment() {
    vec4 s = texture(TEXTURE, UV);
    float m = s.a * max(max(s.r,s.g),s.b);
    COLOR = vec4(tint.rgb, clamp(m * power * tint.a,0.0,1.0));
}
