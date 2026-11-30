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
 float grain=noise2(terrain_pos*.24);
 float blades=noise2(vec2(terrain_pos.x*.42,terrain_pos.y*.16));
 float patch=noise2(t*.83);
 vec3 grass=mix(vec3(.16,.25,.16),vec3(.43,.48,.27),n);
 grass+=vec3((grain-.5)*.075+(blades-.5)*.035);
 grass=mix(grass,grass*vec3(1.08,1.01,.83),smoothstep(.62,.82,patch)*.55);
 float path_dist=min(abs(d.x+sin(d.y*.17)*.85),abs(d.y+sin(d.x*.15)*.9));
 float path=1.-smoothstep(1.1,2.7,path_dist+(n-.5)*1.5);
 float square=1.-smoothstep(3.7,5.3,length(d)+(n-.5)*1.1);
 vec3 dirt=mix(vec3(.38,.31,.215),vec3(.65,.53,.36),n);
 dirt+=vec3((grain-.5)*.095);
 float edge=clamp(max(path,square),0.,1.);
 float grit=noise2(terrain_pos*.46);
 dirt+=vec3(smoothstep(.73,.92,grit)*.055);
 vec3 col=mix(grass,dirt,edge);
 COLOR=vec4(col,1.);
}
