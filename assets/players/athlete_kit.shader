shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform vec4 shirt : hint_color;
uniform vec4 skin : hint_color;
uniform float shirt_number;
uniform bool head_only=false;
uniform bool high_detail=false;
uniform sampler2D number_atlas : hint_albedo;
varying float region;
varying vec3 pos;
varying float sleeve;
float digit(vec2 p,float n){
 if(p.x<0.0 || p.x>1.0 || p.y<0.0 || p.y>1.0){return 0.0;}
 return texture(number_atlas,vec2((n+p.x)/10.0,1.0-p.y)).a;
}
float number_mark(vec2 p){
 if(shirt_number<10.0){return digit(p,shirt_number);}
 return max(digit(vec2(p.x*2.2,p.y),floor(shirt_number/10.0)),digit(vec2((p.x-0.55)*2.2,p.y),mod(shirt_number,10.0)));
}
void vertex(){region=UV2.x;sleeve=UV2.y;pos=vec3(COLOR.r*1.3-0.65,COLOR.g*1.9,COLOR.b*0.7-0.2);}
void fragment(){
 float r=region;
 float arm_t=dot(vec2(abs(pos.x)-0.203573,pos.y-1.428956),vec2(0.170015,-0.197051))/0.06772;
 float neck=1.505-0.020*(1.0-smoothstep(0.02,0.08,abs(pos.x)));
 if(r<4.9 && !head_only){
  r=1.0;
  if(pos.y>1.0 && pos.y<1.525 && abs(pos.x)<0.42 && (abs(pos.x)<0.21 || arm_t<0.65)){r=0.0;}
  if(pos.y>neck && abs(pos.x)<0.085){r=1.0;}
  if(pos.y>0.7 && pos.y<=1.0 && abs(pos.x)<0.3){r=3.0;}
  if(pos.y>0.16 && pos.y<0.49){r=4.0;}
  if(pos.y<=0.16){r=2.0;}
 }

 if(head_only && pos.y<1.52){discard;}
 if(!head_only && high_detail && r>0.5 && r<1.5 && pos.y>=1.52){discard;}
 EMISSION=vec3(0.0);
 vec3 c=shirt.rgb;
 float rough=0.86;
 if(r<0.5){
  // Broad fabric panels stay readable at mobile match-camera distances.
  c*=mix(0.90,1.02,smoothstep(1.05,1.48,pos.y));
  if(abs(pos.x)>0.145 && abs(pos.x)<0.22 && pos.y<1.39){c*=0.72;}
  if(abs(pos.x)>0.23 && arm_t>0.60 && arm_t<0.65){c=mix(shirt.rgb,vec3(0.94),0.85);}
  if(abs(pos.y-neck)<0.006 && abs(pos.x)<0.088){c=mix(shirt.rgb,vec3(0.95),0.80);}
  if(abs(pos.x+0.077)<0.022 && pos.y>1.355 && pos.y<1.399 && pos.z>0.09){
   float shield=step(abs(pos.x+0.077),0.022*(0.35+0.65*smoothstep(1.355,1.372,pos.y)));
   c=mix(c,vec3(0.94,0.86,0.58),shield);
  }
  if(pos.z < -0.065 && pos.y>1.12 && pos.y<1.42){c=mix(c,vec3(0.95),number_mark(vec2((-pos.x+0.09)/0.18,(pos.y-1.14)/0.25)));}
  rough=0.91;
 } else if(r<1.5){
  c=skin.rgb;
  if(pos.y>1.54){
   if(pos.z>0.11){
    float lips=1.0-smoothstep(0.7,1.1,length(vec2(pos.x/0.034,(pos.y-1.602)/0.009)));
    c=mix(c,skin.rgb*vec3(0.83,0.65,0.65),lips*0.70);
    float brow=(1.0-smoothstep(0.001,0.003,abs(pos.y-(1.697+0.07*abs(pos.x)))))*step(0.013,abs(pos.x))*(1.0-step(0.055,abs(pos.x)));
    c=mix(c,vec3(0.11,0.075,0.055),brow*0.58);
   }
   float jaw=(1.0-smoothstep(1.59,1.635,pos.y))*smoothstep(1.55,1.58,pos.y)*smoothstep(0.035,0.10,pos.z);
   c*=1.0-jaw*0.10;
  }
  float face_fill=smoothstep(1.53,1.58,pos.y)*smoothstep(0.025,0.12,pos.z);
  EMISSION=c*face_fill*0.055;
  rough=0.70;
 } else if(r<2.5){discard;}
 else if(r<3.5){
  c=mix(vec3(0.91,0.94,0.98),vec3(0.035,0.05,0.07),step(shirt.b,0.3));
  if(abs(pos.x)>0.205){c=mix(shirt.rgb,c,0.25);}
  if(pos.y>0.97){c*=0.66;}
  if(pos.z>0.08 && pos.x>0.055 && pos.x<0.135 && pos.y>0.76 && pos.y<0.87){c=mix(c,mix(shirt.rgb,vec3(0.94),step(shirt.b,0.3)),number_mark(vec2((pos.x-0.055)/0.08,(pos.y-0.76)/0.11)));}
  rough=0.91;
 } else if(r<4.5){
  c=vec3(0.89,0.92,0.96);
  if(pos.y>0.43){c=shirt.rgb;}
  if(pos.y>0.455 && pos.y<0.465){c=vec3(0.93);}
  rough=0.93;
 } else {
  c=vec3(0.88,0.90,0.89);
  vec2 eye=vec2((abs(pos.x)-0.029)/0.0068,(pos.y-1.676)/0.0068);
  float iris=1.0-smoothstep(0.8,1.0,length(eye));
  c=mix(c,vec3(0.19,0.12,0.06),iris);
  c=mix(c,vec3(0.015),1.0-smoothstep(0.43,0.55,length(eye)));
  float glint=1.0-smoothstep(0.10,0.25,length(eye-vec2(-0.25,0.30)));
  c=mix(c,vec3(0.98),glint);
  rough=0.30;
 }
 ALBEDO=c;
 ROUGHNESS=rough;
 SPECULAR=r>0.5 && r<1.5 ? 0.24 : 0.18;
}