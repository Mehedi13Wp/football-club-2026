extends SceneTree
var game
var failures:=0
func _init():
 game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 game.skip_intro()
 game.set_physics_process(false)
 call_deferred("review")
func review():
 game.kickoff=0
 for x in [0,28]:
  game.player.translation=Vector3(x,1,0)
  game.ball.translation=Vector3(x,0.153,0)
  game.camera.initialized=false
  game.camera.follow(1,game.player.translation,game.ball.translation,false)
  for i in range(4):yield(self,"idle_frame")
  var img=get_root().get_texture().get_data()
  img.flip_y()
  img.lock()
  var grass:=0
  for px in range(100,1180,40):
   for py in range(180,440,30):
    var color: Color=img.get_pixel(px,py)
    if color.g>color.r*1.2 and color.g>color.b*1.15:grass+=1
  img.unlock()
  if grass<100:
   failures+=1
   printerr("FAIL: pitch obscured at wing ",x)
  img.save_png("D:/football-club-2026/Logs/camera-wing-"+str(x)+".png")
 game.player.translation=Vector3(0,1,-30)
 for side in game.teams:
  for actor in side:
   if actor!=game.player:actor.translation=Vector3(25,1,30)
 game.ball_owner=game.player
 game.ball.mode=RigidBody.MODE_KINEMATIC
 game.ball.translation=Vector3(0,0.153,-30.8)
 game.shoot(1.0)
 var start: Vector3=game.ball.translation
 for i in range(20):yield(self,"physics_frame")
 print("SHOT_FLIGHT distance=",start.distance_to(game.ball.translation)," speed=",game.ball.linear_velocity.length())
 if start.distance_to(game.ball.translation)<8 or game.ball.linear_velocity.length()<28:
  failures+=1
  printerr("FAIL: actual charged shot loses power")
 if failures==0:print("CAMERA_SHOT_REVIEW_PASS")
 quit(failures)
