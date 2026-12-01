shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
uniform sampler2D light_tex : filter_nearest, repeat_disable;
varying vec4 tint;
void vertex(){ tint=COLOR; }
void fragment(){
 vec4 c=texture(TEXTURE,UV);
 vec3 l=texture(light_tex,UV).rgb;
 COLOR=vec4((c.rgb*c.a+l)*tint.rgb*tint.a,c.a*tint.a);
}
