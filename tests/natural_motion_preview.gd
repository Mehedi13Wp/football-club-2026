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
   var actor=game.teams[0][i+1]
   actor.visible=true
   actor.translation=Vector3((i-1)*2.5,1,0)
   actor.visual.rotation.y=0.35
   actor.visual.locomotion.actual_speed=[1.7,4.4,6.4][i]
   actor.visual.locomotion.sprint_requested=i==2
   actor.visual.locomotion.phase=0.1+i*0.2
   for step in range(30):actor.visual.animate(1.0/60,Vector3(0,0,1))
  game.camera.translation=Vector3(5,3.2,10)
  game.camera.fov=43
  game.camera.v_offset=0
  game.camera.look_at(Vector3(0,1,0),Vector3.UP)
 if frames==5:
  var picture=get_root().get_texture().get_data()
  picture.flip_y()
  picture.save_png("res://Logs/natural-motion-preview.png")
  print("MOTION_PREVIEW_SAVED")
  quit()
