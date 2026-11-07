extends SceneTree
var game
var frames:=0
func _init():
 game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 game.skip_intro()
func shot(name: String):
 var picture=get_root().get_texture().get_data()
 picture.flip_y()
 picture.save_png("res://Logs/"+name+".png")
func _idle(_delta):
 frames+=1
 game.paused=true
 if frames==2:
  game.player.translation=Vector3(-2,1,-43)
  game.ball.translation=Vector3(-2,0.15,-44)
  game.camera.initialized=false
  game.camera.follow(0.1,game.player.translation,game.ball.translation,false)
 if frames==3:shot("scoreboard-player-update")
 if frames==4:
  for i in range(40):
   game.ball.translation=Vector3(0,0.3,-43-i*0.25)
   game.replay.record(game,1.0/15.0)
  game.score=[1,0]
  game.replay.begin(game,0)
  game.replay.step(game,0.4)
 if frames==5:shot("goal-overlay")
 if frames==6:game.replay.step(game,1.5)
 if frames==7:shot("goal-replay")
 if frames==8:
  game.replay.finish(game)
  game.controls.visible=false
  game.message.visible=false
  game.control_status.visible=false
  game.commentary_caption.visible=false
  game.camera.translation=game.player.translation+Vector3(2.4,0.8,4)
  game.camera.v_offset=0
  game.camera.fov=38
  game.camera.look_at(game.player.translation+Vector3(0,0.1,0),Vector3.UP)
 if frames==9:
  shot("player-kit-closeup")
  print("PRESENTATION_PREVIEWS_SAVED")
  quit()
