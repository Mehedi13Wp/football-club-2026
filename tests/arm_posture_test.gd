extends SceneTree
var failures:=0
func check(value: bool,title: String):
 if not value:
  failures+=1
  printerr("FAIL: "+title)
func _init():call_deferred("checks")
func checks():
 var visual=load("res://scripts/player_visual.gd").new()
 get_root().add_child(visual)
 visual.setup(Color.blue,10)
 var sk=visual.skeleton
 var rest=visual.rest_global
 visual.arms.apply(sk,rest,0,0,0,false)
 for side in ["L","R"]:
  var wrist: Vector3=sk.get_bone_global_pose(sk.find_bone("wrist."+side)).origin
  var elbow: Vector3=sk.get_bone_global_pose(sk.find_bone("lowerarm01."+side)).origin
  var shoulder: Vector3=sk.get_bone_global_pose(sk.find_bone("upperarm01."+side)).origin
  print("IDLE ",side," wrist=",wrist," elbow=",elbow)
  check(wrist.y<elbow.y-0.15,"idle hand hangs below elbow")
  check(abs(wrist.z-shoulder.z)<0.08,"idle hand rests beside torso")
  check(abs(wrist.x)>0.18,"hand does not cross torso")
 for speed in [1.7,4.4,6.4]:
  var left=[]
  var right=[]
  for frame in range(24):
   visual.arms.apply(sk,rest,frame/24.0,1,speed,speed>6)
   left.append(sk.get_bone_global_pose(sk.find_bone("wrist.L")).origin.z)
   right.append(sk.get_bone_global_pose(sk.find_bone("wrist.R")).origin.z)
  print("SWING speed=",speed," left_min=",left.min()," left_max=",left.max()," right_min=",right.min()," right_max=",right.max())
  check(left.min()<0 and right.min()<0,"both arms swing behind torso during cycle")
  check(left.max()>0.12 and right.max()>0.12,"both arms swing forward during cycle")
  check(abs(left[0]-right[12])<0.015,"arms alternate half a cycle apart")
  check(abs(left[0]-left[12])>0.2,"arm is not stuck in forward pose")
 visual.free()
 if failures==0:print("ARM_POSTURE_PASS")
 quit(failures)
