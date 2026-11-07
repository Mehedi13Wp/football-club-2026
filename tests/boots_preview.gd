extends SceneTree
var game
var frames:=0
func _init():
 game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
func shot(name: String):
 var picture=get_root().get_texture().get_data()
 picture.flip_y()
 picture.save_png("res://Logs/"+name+".png")
func _idle(_delta):
 frames+=1
 game.paused=true
 if frames==2:
  game.set_physics_process(false)
  var actor=game.player
  actor.translation=Vector3(0,1,-43)
  actor.visual.free()
  actor.visual=load("res://tests/boots_preview_visual.gd").new()
  actor.add_child(actor.visual)
  actor.visual.setup(Color(0.12,0.5,1),10)
  actor.visual.scale=Vector3.ONE*1.18
  actor.visual.translation.y=0.18
  game.controls.visible=false
  game.broadcast.visible=false
  game.message.visible=false
  game.control_status.visible=false
  game.commentary_caption.visible=false
  for item in game.match_menu:item.visible=false
  actor.selection_arrow.visible=false
  actor.marker.visible=false
  game.camera.translation=actor.translation+Vector3(2.4,0.8,4)
  game.camera.v_offset=0
  game.camera.fov=38
  game.camera.look_at(actor.translation+Vector3(0,0.1,0),Vector3.UP)
 if frames==6:shot("boots-option-player")
 if frames==7:
  game.camera.translation=game.player.translation+Vector3(0.55,-0.45,0.9)
  game.camera.fov=40
  game.camera.look_at(game.player.translation+Vector3(0,-0.88,0.04),Vector3.UP)
 if frames==11:
  shot("boots-option-detail")
  print("BOOTS_PREVIEW_SAVED")
  quit()

