extends SceneTree
var game
var actor
var frames:=0
var caption
func _init():
 game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 game.skip_intro()
 game.paused=true
 game.set_physics_process(false)
 for team in game.teams:
  for player in team:player.visible=false
 game.controls.visible=false
 game.broadcast.visible=false
 for item in game.match_menu:item.visible=false
 game.message.visible=false
 game.control_status.visible=false
 game.commentary_caption.visible=false
 actor=game.teams[0][9]
 actor.visible=true
 actor.translation=Vector3(0,1,0)
 actor.visual.rotation.y=0.35
 actor.visual.locomotion=load("res://tests/authored_motion_candidate.gd").new()
 game.camera.translation=Vector3(3,2.1,5.5)
 game.camera.fov=38
 game.camera.look_at(Vector3(0,1.2,0),Vector3.UP)
 caption=Label.new()
 caption.rect_position=Vector2(30,30)
 caption.add_font_override("font",game._font(30))
 game.controls.get_parent().add_child(caption)
 var folder=Directory.new()
 folder.make_dir_recursive("res://Logs/candidate-frames")
func _idle(_delta):
 if frames>=60:
  print("CANDIDATE_VIDEO_FRAMES_READY")
  quit()
  return
 var section: int=frames/20
 var speed: float=[0.0,4.4,6.4][section]
 caption.text="FREE ANIMATION CANDIDATE — "+["IDLE","JOG","SPRINT"][section]+" | REVIEW ONLY"
 actor.visual.locomotion.actual_speed=speed
 actor.visual.locomotion.sprint_requested=section==2
 actor.visual.animate(1.0/10.0,Vector3(0,0,1) if speed>0 else Vector3.ZERO)
 if frames>0:
  var picture=get_root().get_texture().get_data()
  picture.flip_y()
  picture.save_png("res://Logs/candidate-frames/frame-%03d.png"%frames)
 frames+=1
