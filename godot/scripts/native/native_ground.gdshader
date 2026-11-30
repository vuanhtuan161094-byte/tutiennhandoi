shader_type canvas_item;
render_mode unshaded;
varying vec2 terrain_pos;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise2(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.,1.)),f.x),f.y);}
void vertex(){terrain_pos=(MODEL_MATRIX*vec4(VERTEX,0.,1.)).xy;}
void fragment(){
 vec2 t=vec2(terrain_pos.x/64.+terrain_pos.y/32.,terrain_pos.y/32.-terrain_pos.x/64.);
 vec2 d=t-vec2(256.5);
 float n=noise2(t*.13)*.65+noise2(t*.55)*.35;
 float grain=noise2(terrain_pos*.12);
 vec3 grass=mix(vec3(.145,.24,.18),vec3(.35,.43,.25),n);
 grass+=vec3((grain-.5)*.035);
 float path_dist=min(abs(d.x+sin(d.y*.17)*.85),abs(d.y+sin(d.x*.15)*.9));
 float path=1.-smoothstep(1.1,2.7,path_dist+(n-.5)*1.5);
 float square=1.-smoothstep(3.7,5.3,length(d)+(n-.5)*1.1);
 vec3 dirt=mix(vec3(.35,.32,.235),vec3(.52,.47,.34),n);
 vec3 col=mix(grass,dirt,max(path,square));
 COLOR=vec4(col,1.);
}
