extends SceneTree
var game
var frames:=0
func _init():
 game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 game.skip_intro()
 game.paused=true
 game.set_physics_process(false)
func _idle(_delta):
 frames+=1
 if frames==2:
  for team in game.teams:
   for actor in team:actor.visible=false
  game.controls.visible=false
  game.broadcast.visible=false
  for item in game.match_menu:item.visible=false
  game.message.visible=false
  game.control_status.visible=false
  game.commentary_caption.visible=false
  for i in range(3):
   var actor=game.teams[0][i]
   actor.visible=true
   actor.translation=Vector3((i-1)*2.5,1,0)
   actor.visual.rotation.y=0.0
   actor.visual.keeper_focus=Vector3(0,0,1)
   actor.visual.keeper_ready=1.0
   actor.visual.locomotion.actual_speed=[0.0,1.7,0.0][i]
   actor.visual.locomotion.sprint_requested=false
   actor.visual.locomotion.phase=0.1+i*0.2
   for step in range(30):actor.visual.animate(1.0/60,Vector3.RIGHT if i==1 else Vector3.ZERO)
   if i==2:
    actor.visual.save_pose(0.7,1.9)
    for step in range(12):actor.visual.animate(1.0/60,Vector3.ZERO)
  game.camera.translation=Vector3(5,3.2,10)
  game.camera.fov=43
  game.camera.v_offset=0
  game.camera.look_at(Vector3(0,1,0),Vector3.UP)
 if frames==5:
  var picture=get_root().get_texture().get_data()
  picture.flip_y()
  picture.save_png("res://Logs/keeper-motion-preview.png")
  print("MOTION_PREVIEW_SAVED")
  quit()
