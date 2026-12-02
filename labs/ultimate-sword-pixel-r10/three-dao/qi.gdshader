shader_type canvas_item;
// Original pixel-grid traveling emissive accent, independent from solid relief.
uniform float phase = 0.0;
void fragment(){
 vec4 c=COLOR;
 float q=floor(UV.x*176.0)/176.0;
 float ripple=0.55+0.45*sin(phase*23.0-q*20.0);
 COLOR=vec4(c.rgb*(0.78+0.22*ripple),c.a*ripple);
}
