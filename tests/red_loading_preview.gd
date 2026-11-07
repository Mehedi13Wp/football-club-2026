extends SceneTree
var home
var frames:=0
var captured_mid:=false
var previous:=0.0
var started:=0
func _init():call_deferred("setup")
func setup():
 var club=get_root().get_node("Club")
 club.save_path="D:/football-club-2026/Logs/test-loading-preview.json"
 club.profile=club.defaults()
 club.profile.name="Bengal United"
 home=load("res://scenes/home.tscn").instance()
 get_root().add_child(home)
 set_current_scene(home)
 started=OS.get_ticks_msec()
func capture(path):
 var picture=get_root().get_texture().get_data()
 picture.flip_y()
 picture.save_png(path)
func _idle(_delta):
 if home==null:return
 frames+=1
 if OS.get_ticks_msec()-started>20000:
  printerr("FAIL: loading preview timed out")
  quit(1)
  return
 if frames==4:
  capture("res://Logs/red-home-design.png")
  home.play_now()
 if frames<5:return
 if home.loading_display<previous or home.loading_display>home.loading_actual:
  printerr("FAIL: loading progress is invalid")
  quit(1)
  return
 previous=home.loading_display
 if not captured_mid and home.loading_display>=0.45 and home.loading_display<0.9:
  capture("res://Logs/red-loading-design.png")
  captured_mid=true
 if home.loading_display>=1.0:
  if home.loading_scene==null or not captured_mid:
   printerr("FAIL: loading completed without ready match or preview")
   quit(1)
   return
  capture("res://Logs/red-loading-complete.png")
  print("RED_LOADING_PREVIEW_PASS")
  quit()