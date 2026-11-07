extends Reference
# Original two-bone leg IK gait: planted feet travel opposite the body's velocity.
var travel_direction:=Vector3(0,0,1)
var ready_weight:=0.0
var sprint_requested:=false
var actual_speed:=0.0
var playback_rate:=1.0
var state:="idle"
var phase:=0.0
var time:=0.0
var duration:=0.6
var hip_drop:=0.0
var blend:=0.0
var active:=[]
var legs:=[]
var model_scale:=1.35
var stance_fraction:=0.5
var stride_reach:=0.0
func prepare(skeleton: Skeleton, rest_global: Array):
 if not legs.empty():return
 for side in ["L","R"]:
  var h:=skeleton.find_bone("upperleg01."+side)
  var k:=skeleton.find_bone("lowerleg01."+side)
  var f:=skeleton.find_bone("foot."+side)
  legs.append({"side":side,"hip":h,"knee":k,"foot":f,"upper":rest_global[h].origin.distance_to(rest_global[k].origin),"lower":rest_global[k].origin.distance_to(rest_global[f].origin)})
func turn(from: Vector3, to: Vector3) -> Basis:
 var a:=from.normalized()
 var b:=to.normalized()
 var axis:=a.cross(b)
 if axis.length()<0.00001:return Basis.IDENTITY
 return Basis(axis.normalized(),acos(clamp(a.dot(b),-1,1)))
func apply(skeleton: Skeleton, rest_global: Array, delta: float, movement: float):
 prepare(skeleton,rest_global)
 var pace: float=actual_speed if actual_speed>0.01 else movement*4.4
 var moving: bool=movement>0.025 and pace>0.08
 # Short, grounded walking steps; progressively longer jogging/sprint strides.
 state="idle" if not moving else ("walk" if pace<2.2 else ("sprint" if sprint_requested else "jog"))
 var run_blend: float=clamp((pace-1.8)/2.6,0,1)
 stance_fraction=lerp(0.62,0.38,run_blend)
 if sprint_requested:stance_fraction=0.40
 var reach: float=lerp(0.25,0.48,run_blend)
 if sprint_requested:reach=0.48
 var weight: float=clamp(pace/1.25,0,1) if moving else 0.0
 blend=lerp(blend,weight,1.0-exp(-delta*12.0))
 # During stance, world foot travel cancels body travel, including visual scale.
 var frequency: float=pace*stance_fraction/max(0.01,2.0*reach*model_scale)
 duration=1.0/max(frequency,0.01)
 if moving:phase=fmod(phase+delta*frequency,1.0)
 time=phase*duration
 stride_reach=reach*blend
 hip_drop=blend*(0.025+0.065*run_blend)+ready_weight*0.075
 var desired:={}
 for leg in legs:
  var side: String=leg.side
  var hip_index: int=leg.hip
  var knee_index: int=leg.knee
  var foot_index: int=leg.foot
  var hip: Vector3=rest_global[hip_index].origin
  var knee_rest: Vector3=rest_global[knee_index].origin
  var ankle: Vector3=rest_global[foot_index].origin
  var cycle: float=fmod(phase+(0.5 if side=="R" else 0.0),1.0)
  var stride: float
  var lift:=0.0
  if cycle<stance_fraction:
   stride=lerp(reach,-reach,cycle/stance_fraction)
  else:
   var swing: float=(cycle-stance_fraction)/(1.0-stance_fraction)
   # Early heel recovery behind the hip, then knee drive and late extension.
   var advance: float=smoothstep(0.18,0.94,swing)
   stride=lerp(-reach,reach,advance)
   lift=pow(sin(swing*PI),0.85)*lerp(0.055,0.39,run_blend)
  var target: Vector3=ankle+Vector3(0,hip_drop+lift*blend,0)+travel_direction*stride*blend+Vector3(0.045 if side=="L" else -0.045,0,0)*ready_weight
  var upper: float=hip.distance_to(knee_rest)
  var lower: float=knee_rest.distance_to(ankle)
  var offset: Vector3=target-hip
  var distance: float=clamp(offset.length(),abs(upper-lower)+0.001,upper+lower-0.001)
  var forward: Vector3=offset.normalized()
  var along: float=(upper*upper+distance*distance-lower*lower)/(2.0*distance)
  var bend: Vector3=(Vector3(0,0,1)-forward*forward.dot(Vector3(0,0,1))).normalized()
  var knee: Vector3=hip+forward*along+bend*sqrt(max(0,upper*upper-along*along))
  desired[hip_index]=turn(knee_rest-hip,knee-hip)*rest_global[hip_index].basis
  desired[knee_index]=turn(ankle-knee_rest,target-knee)*rest_global[knee_index].basis
  desired[foot_index]=rest_global[foot_index].basis
 if active.empty():
  for index in desired.keys():
   var bone: int=index
   while bone>=0:
    if not active.has(bone):active.append(bone)
    bone=skeleton.get_bone_parent(bone)
  active.sort()
 var world:={}
 for index in active:
  var rest: Transform=skeleton.get_bone_rest(index)
  var parent:=skeleton.get_bone_parent(index)
  var parent_basis: Basis=world[parent] if parent>=0 else Basis.IDENTITY
  var pose: Transform=skeleton.get_bone_pose(index)
  if desired.has(index):
   pose.basis=rest.basis.inverse()*parent_basis.inverse()*desired[index]
   skeleton.set_bone_pose(index,pose)
  world[index]=parent_basis*rest.basis*pose.basis
