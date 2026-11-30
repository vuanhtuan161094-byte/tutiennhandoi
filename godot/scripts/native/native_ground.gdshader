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
 float meadow=noise2(t*.20);
 vec3 grass=mix(vec3(.19,.28,.16),vec3(.46,.48,.28),n);
 grass=mix(grass,vec3(.22,.35,.22),smoothstep(.52,.85,meadow)*.45);
 grass+=vec3((grain-.5)*.037+(blades-.5)*.022);
 grass=mix(grass,grass*vec3(1.08,1.01,.83),smoothstep(.62,.82,patch)*.55);
 float path_dist=min(abs(d.x+sin(d.y*.17)*.85),abs(d.y+sin(d.x*.15)*.9));
 float path=1.-smoothstep(1.1,2.7,path_dist+(n-.5)*1.5);
 float square=1.-smoothstep(5.0,7.0,length(d)+(n-.5)*1.4);
 vec2 key=floor(t/32.);
 vec2 camp=key*32.+vec2(16.5);
 if(key.x==8. && key.y==8.){camp=vec2(256.5,276.5);}
 float camp_dist=length((t-camp)*vec2(.95,1.10));
 float clearing=(1.-smoothstep(2.7,5.8,camp_dist+(patch-.5)*1.8))*.88;
 vec3 dirt=mix(vec3(.43,.35,.23),vec3(.64,.55,.37),n);
 dirt+=vec3((grain-.5)*.047);
 float edge=clamp(max(max(path,square),clearing),0.,1.);
 float grit=noise2(terrain_pos*.46);
 dirt+=vec3(smoothstep(.79,.95,grit)*.07);
 vec3 col=mix(grass,dirt,edge);
 float border=4.*edge*(1.-edge);
 col=mix(col,col*vec3(.90,.93,.81),border*.25);
 COLOR=vec4(col,1.);
}
