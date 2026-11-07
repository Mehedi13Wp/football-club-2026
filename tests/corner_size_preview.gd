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
 game.set_physics_process(false)
 call_deferred("review")
func capture(path: String):
 for i in range(4):yield(self,"idle_frame")
 var img=get_root().get_texture().get_data()
 img.flip_y()
 img.save_png("D:/football-club-2026/Logs/"+path+".png")
func review():
 var rules=game.restarts
 for side in [0,1]:
  for wing in [-1,1]:
   game._apply_reset()
   game.kickoff=0
   rules.begin(game,{"kind":"CORNER","team":side,"spot":Vector3(wing*33.5,0.153,-52 if side==0 else 52)})
   check(rules.corner_roles.size()==19,"all non-takers assigned roles")
   var depths:={}
   var marks:=0
   for actor in game.teams[side]:
    if actor==rules.taker or actor.keeper:continue
    depths[int(abs(actor.translation.z))]=true
   check(depths.size()>=6,"attackers spread across depths rather than rows")
   for actor in game.teams[1-side]:
    check(actor.translation.distance_to(rules.spot)>9.15,"opponents respect corner distance")
    if rules.corner_roles.has(actor.get_instance_id()) and rules.corner_roles[actor.get_instance_id()].has("mark"):marks+=1
   check(marks==6,"six distinct attacking runners marked")
   var starts:={}
   for actor in game.teams[side]:starts[actor.get_instance_id()]=actor.translation
   for frame in range(30):
    rules.step(game,1.0/60.0)
    yield(self,"physics_frame")
   var moved:=0.0
   for actor in game.teams[side]:moved+=actor.translation.distance_to(starts[actor.get_instance_id()])
   check(moved>0.1,"players adjust position before delivery")
   rules.take(game,true,0.5)
   check(rules.corner_live>2.5,"cross retains corner runs")
   rules.tick_live(3)
   check(rules.corner_live==0,"corner runs expire into normal tactics")
 game._apply_reset()
 game.kickoff=0
 rules.begin(game,{"kind":"CORNER","team":0,"spot":Vector3(33.5,0.153,-52)})
 game.camera.translation=Vector3(40,40,-21)
 game.camera.look_at(Vector3(0,0,-35),Vector3.UP)
 game.camera.set_cull_mask_bit(1,false)
 game.message.text="CORNER PREVIEW | Goal-mouth movement and close marking"
 yield(capture("corner-position-preview"),"completed")
 rules.reset()
 for side in game.teams:
  for actor in side:actor.translation=Vector3(28,1,40)
 var actors=[game.teams[0][9],game.teams[1][8],game.teams[0][7]]
 for i in range(3):
  actors[i].translation=Vector3((i-1)*3.4,1,0)
  actors[i].facing=Vector3(0,0,1)
  actors[i].visual.rotation.y=0
  actors[i].visual.animate(0.016,Vector3.ZERO)
 game.ball.mode=RigidBody.MODE_STATIC
 game.ball.translation=Vector3(0.8,0.153,0.8)
 game.camera.translation=Vector3(8,5.0,13)
 game.camera.look_at(Vector3(0,1,0),Vector3.UP)
 game.camera.v_offset=0
 game.controls.visible=false
 game.control_status.visible=false
 for item in game.match_menu:item.visible=false
 game.message.text="CURRENT SIZE | Player 1.35 / Ball diameter 0.306 m"
 yield(capture("size-current-preview"),"completed")
 for actor in actors:
  actor.visual.scale=Vector3.ONE*1.485
  actor.visual.translation.y=0.485
  actor.visual.animate(0.016,Vector3.ZERO)
 for node in game.ball.get_children():
  if node is MeshInstance:node.scale=Vector3.ONE*1.05
 game.ball.translation.y=0.153*1.05
 game.message.text="PROPOSED SIZE | Player +10% / Ball +5% | Preview only"
 yield(capture("size-proposed-preview"),"completed")
 if failures==0:print("CORNER_PREVIEW_PASS")
 quit(failures)
