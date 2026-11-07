extends SceneTree
var failures:=0
func check(ok: bool,label: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+label)
func _init():call_deferred("checks")
func checks():
 var v=load("res://scripts/player_visual.gd").new()
 get_root().add_child(v)
 v.setup(Color.yellow,1)
 v.locomotion=load("res://scripts/football_gait.gd").new()
 v.keeper_focus=Vector3(0,0,1)
 v.keeper_ready=1.0
 v.locomotion.actual_speed=1.7
 for i in range(60):v.animate(1.0/60.0,Vector3(1,0,0))
 check(abs(v.rotation.y)<0.05,"keeper faces ball while shuffling sideways")
 check(v.locomotion.travel_direction.x>0.95,"foot trajectory follows sideways movement")
 check(v.locomotion.hip_drop>0.07,"keeper has bent-knee ready stance")
 var heights=[]
 for height in [0.3,2.1]:
  v.save_pose(0,height)
  for i in range(12):v.animate(1.0/60.0,Vector3.ZERO)
  heights.append(v.skeleton.get_bone_global_pose(v.skeleton.find_bone("wrist.L")).origin.y)
 check(heights[1]>heights[0]+0.25,"high and low saves reach different heights")
 for i in range(90):v.animate(1.0/60.0,Vector3.ZERO)
 check(v.save_left==0 and abs(v.rig.rotation.z)<0.01,"save recovers to balanced stance")
 v.keeper_focus=Vector3.ZERO
 v.keeper_ready=0
 v.rotation.y=0
 v.animate(1.0/60.0,Vector3(0,0,-1))
 check(abs(v.rotation.y)<=5.0/60.0+0.001,"direction reversal cannot snap body 180 degrees")
 v.free()
 if failures==0:print("KEEPER_MOTION_PASS")
 quit(failures)
