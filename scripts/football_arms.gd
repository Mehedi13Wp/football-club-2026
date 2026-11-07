extends Reference
# Anatomical arm directions solved in skeleton space, including the rig's bent rest elbows.
var ready_weight:=0.0
var save_weight:=0.0
var save_side:=0.0
var save_height:=0.0
var hand_targets:={}
var limbs:=[]
var hierarchy:=[]
func prepare(sk: Skeleton,rest: Array):
 if not limbs.empty():return
 for side in ["L","R"]:
  var shoulder:=sk.find_bone("upperarm01."+side)
  var elbow:=sk.find_bone("lowerarm01."+side)
  var wrist:=sk.find_bone("wrist."+side)
  limbs.append({"side":side,"shoulder":shoulder,"elbow":elbow,"wrist":wrist,"upper":rest[shoulder].origin.distance_to(rest[elbow].origin),"lower":rest[elbow].origin.distance_to(rest[wrist].origin)})
  for joint in [shoulder,elbow,wrist]:
   var bone: int=joint
   while bone>=0:
    if not hierarchy.has(bone):hierarchy.append(bone)
    bone=sk.get_bone_parent(bone)
 hierarchy.sort()
func align(a: Vector3,b: Vector3) -> Basis:
 var from:=a.normalized()
 var to:=b.normalized()
 var axis:=from.cross(to)
 if axis.length()<0.00001:return Basis.IDENTITY
 return Basis(axis.normalized(),acos(clamp(from.dot(to),-1,1)))
func apply(sk: Skeleton,rest: Array,phase: float,weight: float,pace: float,sprint: bool):
 prepare(sk,rest)
 var run: float=clamp((pace-1.8)/2.6,0,1)
 var amplitude: float=lerp(0.30,0.65,run)*weight
 if sprint:amplitude=0.82*weight
 var flex: float=lerp(0.12,lerp(0.30,1.0,run),weight)
 if sprint:flex=lerp(0.12,1.15,weight)
 var desired:={}
 for limb in limbs:
  var shoulder: int=limb.shoulder
  var elbow: int=limb.elbow
  var wrist: int=limb.wrist
  var side_sign: float=1.0 if limb.side=="L" else -1.0
  var cycle: float=phase*TAU+(0 if limb.side=="L" else PI)
  var swing: float=-cos(cycle)*amplitude-0.18*run*weight
  var upper: Vector3=Vector3(side_sign*0.055,-cos(swing),sin(swing)).normalized()*limb.upper
  var lower: Vector3=Vector3(side_sign*0.015,-cos(swing+flex),sin(swing+flex)).normalized()*limb.lower
  var ready_upper: Vector3=Vector3(side_sign*0.22,-0.94,0.24).normalized()*limb.upper
  var ready_lower: Vector3=Vector3(side_sign*0.12,-0.30,0.95).normalized()*limb.lower
  upper=upper.linear_interpolate(ready_upper,ready_weight).normalized()*limb.upper
  lower=lower.linear_interpolate(ready_lower,ready_weight).normalized()*limb.lower
  var reach_dir:=Vector3(save_side*0.65,clamp((save_height-1.25)*0.85,-0.8,0.8),0.75).normalized()
  upper=upper.linear_interpolate(reach_dir*limb.upper,save_weight).normalized()*limb.upper
  lower=lower.linear_interpolate(reach_dir*limb.lower,save_weight).normalized()*limb.lower
  if hand_targets.has(limb.side):
   var shoulder_position: Vector3=sk.get_bone_global_pose(shoulder).origin
   var offset: Vector3=hand_targets[limb.side]-shoulder_position
   var distance: float=clamp(offset.length(),abs(limb.upper-limb.lower)+0.015,limb.upper+limb.lower-0.015)
   var direction: Vector3=offset.normalized()
   var along: float=(limb.upper*limb.upper-limb.lower*limb.lower+distance*distance)/(2.0*distance)
   var bend: float=sqrt(max(0.0,limb.upper*limb.upper-along*along))
   var pole:=Vector3(side_sign*0.45,-0.8,-0.25)
   pole=(pole-direction*pole.dot(direction)).normalized()
   upper=direction*along+pole*bend
   lower=direction*distance-upper
  var upper_turn:=align(rest[elbow].origin-rest[shoulder].origin,upper)
  var lower_turn:=align(rest[wrist].origin-rest[elbow].origin,lower)
  desired[shoulder]=upper_turn*rest[shoulder].basis
  desired[elbow]=lower_turn*rest[elbow].basis
  desired[wrist]=lower_turn*rest[wrist].basis
 var world:={}
 for bone in hierarchy:
  var local: Transform=sk.get_bone_rest(bone)
  var parent:=sk.get_bone_parent(bone)
  var parent_basis: Basis=world[parent] if parent>=0 else Basis.IDENTITY
  var pose: Transform=sk.get_bone_pose(bone)
  if desired.has(bone):
   pose.basis=local.basis.inverse()*parent_basis.inverse()*desired[bone]
   sk.set_bone_pose(bone,pose)
  world[bone]=parent_basis*local.basis*pose.basis
