shader_type spatial;
render_mode specular_disabled;
varying vec3 field;
varying vec3 view_position;
void vertex(){
 field=VERTEX;
 view_position=(MODELVIEW_MATRIX*vec4(VERTEX,1.0)).xyz;
}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float smooth_noise(vec2 p){
 vec2 cell=floor(p);
 vec2 f=fract(p);
 f=f*f*(3.0-2.0*f);
 return mix(mix(hash(cell),hash(cell+vec2(1.0,0.0)),f.x),mix(hash(cell+vec2(0.0,1.0)),hash(cell+vec2(1.0,1.0)),f.x),f.y);
}
float rectangle_edge(vec2 p,vec2 half_size){
 vec2 q=abs(p)-half_size;
 return abs(length(max(q,vec2(0.0)))+min(max(q.x,q.y),0.0));
}
void fragment(){
 vec2 p=field.xz;
 float distance_to_camera=length(view_position);
 // Approximate a pixel footprint without GLES3-only derivatives.
 float incidence=max(abs(dot(normalize(view_position),NORMAL)),0.3);
 float pixel=max(0.008,distance_to_camera*0.0011/incidence);
 float stripe=smoothstep(-0.10,0.10,sin((p.y+52.5)*0.52359878));
 float broad=smooth_noise(p*0.28);
 // Fine grass fades out before it becomes smaller than a screen pixel.
 float fine=(smooth_noise(p*3.0)-0.5)*(1.0-smoothstep(9.0,22.0,distance_to_camera));
 vec3 grass=mix(vec3(0.100,0.290,0.112),vec3(0.130,0.342,0.130),stripe);
 grass*=0.97+broad*0.06+fine*0.035;
 float lines=min(abs(p.y),abs(length(p)-9.15));
 lines=min(lines,abs(abs(p.x)-34.0));
 lines=min(lines,abs(abs(p.y)-52.5));
 vec2 end=vec2(p.x,abs(p.y));
 lines=min(lines,rectangle_edge(end-vec2(0.0,44.25),vec2(20.16,8.25)));
 lines=min(lines,rectangle_edge(end-vec2(0.0,49.75),vec2(9.16,2.75)));
 float arc=abs(length(end-vec2(0.0,41.5))-9.15);
 if(end.y<36.0) lines=min(lines,arc);
 lines=min(lines,abs(length(vec2(abs(p.x)-34.0,abs(p.y)-52.5))-1.0));
 float paint=1.0-smoothstep(max(0.0,0.055-pixel),0.055+pixel,lines);
 float center_spot=1.0-smoothstep(max(0.0,0.13-pixel),0.13+pixel,length(p));
 float penalty_spot=1.0-smoothstep(max(0.0,0.13-pixel),0.13+pixel,length(end-vec2(0.0,41.5)));
 paint=max(paint,max(center_spot,penalty_spot));
 ALBEDO=mix(grass,vec3(0.78,0.82,0.76),paint);
 ROUGHNESS=1.0;
 SPECULAR=0.0;
}
