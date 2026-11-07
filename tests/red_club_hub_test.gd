extends SceneTree
var failures:=0
var home
func check(ok: bool,title: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+title)
func find_button(text: String):
 for child in home.content.get_children():
  if child is Button and child.text.begins_with(text):return child
 return null
func _init():
 get_root().size=Vector2(1280,720)
 call_deferred("checks")
func checks():
 var club=get_root().get_node("Club")
 club.save_path="D:/football-club-2026/Logs/test-red-hub.json"
 club.profile=club.defaults()
 club.profile.name="Bengal United"
 club.profile.sound=false
 var expected: String=to_json(club.profile)
 home=load("res://scenes/home.tscn").instance()
 get_root().add_child(home)
 set_current_scene(home)
 var buttons:=[]
 for child in home.content.get_children():
  if child is Button:buttons.append(child)
 for i in range(buttons.size()):
  var rect: Rect2=buttons[i].get_rect()
  check(Rect2(Vector2.ZERO,Vector2(1280,720)).encloses(rect),"button inside safe canvas: "+buttons[i].text)
  for j in range(i+1,buttons.size()):check(not rect.intersects(buttons[j].get_rect()),"Home touch regions do not overlap")
 check(find_button("PLAY MATCH").rect_size.y>=80,"large Play target")
 check(is_instance_valid(home.home_art) and home.home_art.texture!=null,"approved cinematic menu artwork loaded")
 var transfer=home.content.get_node("HomeTransfers")
 check(transfer.disabled,"Transfers remains Coming Soon")
 for name in ["MY SQUAD","EDIT CLUB","COIN REQUEST","PRIVACY POLICY"]:
  find_button(name).emit_signal("pressed")
  check(home.page!="home","working Home navigation: "+name)
  home.show_home()
 check(to_json(club.profile)==expected,"Home navigation does not change progress or grant coins")
 for i in range(5):yield(self,"idle_frame")
 var picture=get_root().get_texture().get_data()
 picture.flip_y()
 check(picture.get_width()==1280 and picture.get_height()==720,"native Home render")
 check(picture.save_png("res://Logs/red-club-hub-implemented.png")==OK,"Home screenshot saved")
 if failures==0:print("RED_CLUB_HUB_PASS")
 quit(failures)
