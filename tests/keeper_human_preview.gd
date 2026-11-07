extends SceneTree
var game
var keeper
var failures:=0
func check(ok: bool,title: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+title)
func _init():
 game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 game.skip_intro()
 game.set_physics_process(false)
 game.paused=true
 call_deferred("review")
func capture(path: String):
 for i in range(4):yield(self,"idle_frame")
 var img=get_root().get_texture().get_data()
 img.flip_y()
 img.save_png("D:/football-club-2026/Logs/"+path+".png")
func review():
 for side in game.teams:
  for actor in side:actor.visible=false
 keeper=game.teams[0][0]
 keeper.visible=true
 keeper.translation=Vector3(0,1,0)
 keeper.visual.rotation.y=0
 keeper.visual.keeper_focus=Vector3(0,0,1)
 keeper.visual.keeper_ready=1
 game.controls.visible=false
 game.broadcast.visible=false
 game.control_status.visible=false
 game.commentary_caption.visible=false
 for item in game.match_menu:item.visible=false
 game.ball.mode=RigidBody.MODE_STATIC
 game.camera.translation=Vector3(4.5,3.0,8)
 game.camera.v_offset=0
 game.camera.fov=42
 game.camera.look_at(Vector3(0,1.3,0),Vector3.UP)
 for state in ["catch","jump","dive"]:
  var v=keeper.visual
  v.save_left=0
  v.rig.rotation=Vector3.ZERO
  v.keeper_holding=state=="catch"
  v.keeper_reaching=state!="catch"
  v.keeper_ball_target=Vector3(0,1.55,0.55) if state=="catch" else (Vector3(0.35,2.8,0.5) if state=="jump" else Vector3(1.25,0.65,0.4))
  v.save_pose(0 if state=="catch" else (0.18 if state=="jump" else 0.95),v.keeper_ball_target.y)
  for i in range(18):v.animate(1.0/60,Vector3.ZERO)
  game.ball.translation=v.keeper_hand_center()
  if state=="jump":check(v.keeper_jump_height>0.2,"high save visibly jumps")
  if state=="dive":check(abs(v.rig.rotation.z)>0.4,"side save includes body rotation")
  var gap: float=game.ball.translation.distance_to(v.keeper_ball_target)
  print(state," hand target error=",gap," lift=",v.keeper_jump_height)
  check(gap<0.55,"hands reach "+state+" ball")
  game.message.text="KEEPER PREVIEW | "+state.to_upper()
  yield(capture("keeper-human-"+state),"completed")
  for i in range(90):v.animate(1.0/60,Vector3.ZERO)
  check(v.save_left==0 and abs(v.rig.rotation.z)<0.01,"save recovers")
 if failures==0:print("KEEPER_HUMAN_PREVIEW_PASS")
 quit(failures)
