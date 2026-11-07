extends SceneTree
var home
var frames:=0
func _init():call_deferred("setup")
func setup():
 var club=get_root().get_node("Club")
 club.profile=club.defaults()
 club.profile.name="Bengal United"
 home=load("res://scenes/home.tscn").instance()
 get_root().add_child(home)
func _idle(_delta):
 if home==null:return
 frames+=1
 if frames in [3,6,9,12,15,18,21]:
  var picture=get_root().get_texture().get_data()
  picture.flip_y()
  picture.save_png("res://Logs/club-screen-%d.png"%frames)
  if frames==3:home.show_club()
  elif frames==6:
   var club=get_root().get_node("Club")
   club.save_path="D:/football-club-2026/Logs/test-preview-save.json"
   club.start_league()
   home.show_league()
  elif frames==9:home.show_quick()
  elif frames==12:home.show_squad()
  elif frames==15:home.show_transfers()
  elif frames==18:
   get_root().get_node("Club").profile.coins=1000000
   home.show_coins()
  else:
   print("CLUB_UI_PREVIEW_READY")
   quit()
