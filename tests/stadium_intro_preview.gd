extends SceneTree
var game
var frames:=0
func _init():
 game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 game.set_physics_process(false)
func shot(name: String):
 var picture=get_root().get_texture().get_data()
 picture.flip_y()
 picture.save_png("res://Logs/"+name+".png")
func _idle(_delta):
 frames+=1
 if frames==2:
  game.paused=true
  game.intro.step(game,10.4)
 if frames==5:shot("stadium-lineup")
 if frames==6:
  game.skip_intro()
  game.paused=true
  game.player.translation=Vector3(-2,1,-43)
  game.ball.translation=Vector3(-2,0.18,-44)
  game.camera.initialized=false
  game.camera.follow(0.1,game.player.translation,game.ball.translation,false)
 if frames==9:
  shot("stadium-match")
  print("STADIUM_INTRO_PREVIEW_SAVED")
  quit()
