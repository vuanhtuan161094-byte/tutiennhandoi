shader_type canvas_item;
// Original pixel-grid traveling emissive accent, independent from solid relief.
uniform float phase = 0.0;
uniform bool master_energy = false;
void fragment(){
 vec4 c=COLOR;
 float q=floor(UV.x*176.0)/176.0;
 float ripple=0.55+0.45*sin(phase*23.0-q*20.0);
 if (master_energy) {
  // Retain the authored palette and bright contour, expose the world through the body.
  float v=max(c.r,max(c.g,c.b));
  float w=min(c.r,min(c.g,c.b));
  float body=0.38+0.20*v;
  float edge=clamp((w-0.30)/0.55,0.0,1.0)*clamp((v-0.55)/0.45,0.0,1.0);
  float lum=edge*0.90*(0.81+0.19*sin(phase*18.0));
  COLOR=vec4(c.rgb,c.a*(body+lum*(1.0-body)));
 } else {
  COLOR=vec4(c.rgb*(0.78+0.22*ripple),c.a*ripple);
 }
}
