extends SceneTree
var game
var failures:=0
func check(value: bool,title: String):
 if not value:
  failures+=1
  printerr("FAIL: "+title)
func _init():
 game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 game.skip_intro()
 call_deferred("checks")
func shape_case(ball_position: Vector3, owner_side: int, clustered: bool):
 game._apply_reset()
 game.paused=true
 game.ball.translation=ball_position
 game.ball_owner=null
 if owner_side>=0:
  game.ball_owner=game.teams[owner_side][9]
  game.ball_owner.translation=Vector3(ball_position.x,1,ball_position.z)
 if clustered:
  for team in game.teams:
   for i in range(1,11):
    if team[i]!=game.ball_owner:team[i].translation=Vector3(ball_position.x+i*0.04,1,ball_position.z)
 for _step in range(450):
  for side in range(2):
   var chaser=game.tactics.choose_chaser(game,side)
   for actor in game.teams[side]:
    if actor.keeper or actor==game.ball_owner:continue
    var target: Vector3=game.tactics.target(game,actor,chaser)
    actor.translation+=game.tactics.steer(game,actor,target)*game.Config.AI_SPEED*0.1
 for side in range(2):
  var lo:=100.0
  var hi:=-100.0
  var crowd:=0
  var pressers:=0
  var depths:=[0.0,0.0,0.0]
  var counts:=[0,0,0]
  for i in range(1,11):
   var actor=game.teams[side][i]
   lo=min(lo,actor.translation.x)
   hi=max(hi,actor.translation.x)
   if game._flat_distance(actor.translation,ball_position)<5:crowd+=1
   if actor.ai_role=="press":pressers+=1
   var line:=0 if actor.number<=5 else (1 if actor.number<=8 else 2)
   depths[line]+=actor.translation.z*(-1 if side==0 else 1)
   counts[line]+=1
  print("SHAPE side=",side," width=",hi-lo," near_ball=",crowd," pressers=",pressers)
  check(hi-lo>30,"team preserves width after sustained play")
  check(crowd<=3,"team does not swarm the ball")
  check(pressers<=1,"at most one primary presser per side")
  check(depths[0]/counts[0]<depths[1]/counts[1] and depths[1]/counts[1]<depths[2]/counts[2],"defence midfield attack remain ordered")
func checks():
 shape_case(Vector3(0,0.18,0),-1,false)
 shape_case(Vector3(8,0.18,-15),0,false)
 shape_case(Vector3(-18,0.18,25),1,false)
 shape_case(Vector3(0,0.18,0),-1,true)
 var gait=game.player.visual.locomotion
 gait.actual_speed=4.4
 gait.blend=1
 gait.sprint_requested=false
 var sk=game.player.visual.skeleton
 var rest=game.player.visual.rest_global
 var left: int=sk.find_bone("foot.L")
 gait.phase=0.08
 gait.apply(sk,rest,0,1)
 var first: Vector3=sk.get_bone_global_pose(left).origin
 gait.phase=0.18
 gait.apply(sk,rest,0,1)
 var second: Vector3=sk.get_bone_global_pose(left).origin
 check(first.z>second.z+0.1,"stance foot travels backwards against forward body movement")
 check(abs(second.y-(rest[left].origin.y+gait.hip_drop))<0.04,"stance ankle remains at ground-contact height")
 if failures==0:print("TEAM_SHAPE_GAIT_PASS")
 quit(failures)
