extends SceneTree
var failures:=0
func check(value: bool,title: String):
 if not value:
  failures+=1
  printerr("FAIL: "+title)
func _init():call_deferred("checks")
func checks():
 var game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 game.paused=true
 var actor=game.teams[0][1]
 var gait=actor.visual.locomotion
 var sk=actor.visual.skeleton
 var rest=actor.visual.rest_global
 var foot: int=sk.find_bone("foot.L")
 for speed in [1.7,4.4,6.4]:
  gait.sprint_requested=speed>6
  gait.actual_speed=speed
  gait.phase=0.10
  gait.blend=1
  gait.apply(sk,rest,0,1)
  var a: Vector3=sk.get_bone_global_pose(foot).origin
  gait.apply(sk,rest,1.0/60,1)
  var b: Vector3=sk.get_bone_global_pose(foot).origin
  var slide: float=abs((b.z-a.z)*actor.visual.scale.x+speed/60.0)
  print("CONTACT speed=",speed," residual_world_m=",slide," ankle_y=",b.y)
  check(slide<0.025,"planted foot cancels player travel at walk/jog/sprint")
  check(abs(b.y-rest[foot].origin.y-gait.hip_drop)<0.04,"stance foot stays on ground")
  check(gait.state==("walk" if speed<2.2 else ("sprint" if speed>6 else "jog")),"distinct speed state")
 gait.actual_speed=0
 for i in range(60):gait.apply(sk,rest,1.0/60,0)
 check(gait.blend<0.01 and gait.state=="idle","stopping settles the legs")
 var start: Vector3=actor.translation
 game.intro.step(game,1)
 check(abs(actor.translation.distance_to(start)-1.7)<0.01,"entrance uses walking speed")
 check(abs(gait.phase-game.teams[0][2].visual.locomotion.phase)>0.01,"athletes have independent footstep phase")
 var count:=0
 for mesh in sk.get_children():
  if mesh is MeshInstance and mesh.visible:
   for surface in range(mesh.mesh.get_surface_count()):
    count+=mesh.mesh.surface_get_arrays(surface)[Mesh.ARRAY_INDEX].size()/3
 print("PLAYER_TRIANGLES ",count)
 check(count<30000,"visible match-camera body stays within triangle budget")
 game.paused=false
 for i in range(48):game._presentation_step(0.25)
 check(not game.intro.active and game.remaining==180,"entrance completes in 13 presentation seconds")
 if failures==0:print("NATURAL_MOTION_PASS")
 quit(failures)
