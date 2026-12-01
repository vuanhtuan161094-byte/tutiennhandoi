shader_type canvas_item;
render_mode unshaded, blend_add;
uniform vec4 tint : source_color = vec4(0.65,0.95,0.83,1.0);
uniform float progress = 0.0;
uniform float power = 1.0;
uniform float sweep = 3.65;
uniform float radial_width = 0.18;
uniform float angle_offset = -2.4;
void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float a = mod(atan(p.y,p.x) - angle_offset + 6.2831853,6.2831853);
    float r = length(p);
    float tail = clamp(progress - 0.72,0.0,1.0)*sweep;
    float head = clamp(progress,0.0,1.0)*sweep;
    float u = (a-tail)/max(head-tail,0.001);
    float v = (0.84-r)/radial_width;
    vec4 s = texture(TEXTURE, vec2(clamp(u,0.0,1.0),clamp(v,0.0,1.0)));
    float gate = step(0.0,u)*step(u,1.0)*step(0.0,v)*step(v,1.0);
    float edge = smoothstep(0.0,0.13,v)*(1.0-smoothstep(0.66,1.0,v));
    float fade = smoothstep(0.0,0.22,u)*(1.0-smoothstep(0.94,1.0,u));
    float m = s.a*max(max(s.r,s.g),s.b)*gate*edge*fade;
    COLOR = vec4(tint.rgb,clamp(m*power*tint.a,0.0,1.0));
}
