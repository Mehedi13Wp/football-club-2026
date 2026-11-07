shader_type spatial;
varying vec3 field;
void vertex(){field=VERTEX;}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void fragment(){
 float stripe=step(0.5,fract((field.z+52.5)/12.0));
 float grain=hash(floor(field.xz*90.0));
 float patch=hash(floor(field.xz*2.0));
 ALBEDO=mix(vec3(0.075,0.23,0.085),vec3(0.12,0.31,0.11),stripe)*mix(0.85,1.1,grain)*mix(0.94,1.06,patch);
 ROUGHNESS=1.0;
}
