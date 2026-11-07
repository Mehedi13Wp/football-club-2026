extends SceneTree
var failures:=0
func check(ok: bool,title: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+title)
func _init():
 get_root().size=Vector2(1280,720)
 call_deferred("checks")
func checks():
 var club=get_root().get_node("Club")
 club.profile=club.defaults()
 club.profile.name="NFC"
 club.profile.sound=false
 club.save_path="D:/football-club-2026/Logs/release-home-test-unused.json"
 var expected: String=to_json(club.profile)
 var home=load("res://scenes/home.tscn").instance()
 home.set_script(load("res://tests/release_home_fixture.gd"))
 get_root().add_child(home)
 set_current_scene(home)
 check(not home.preview_available() and not is_instance_valid(home.preview_button),"Play Home omits development preview action")
 check(home.home_art.texture.resource_path=="res://assets/ui/home/cinematic-home-v2.png","approved original artwork present in release path")
 var stack=[home]
 while not stack.empty():
  var node=stack.pop_back()
  if node is TextureRect and node.texture!=null:check(not "portraits-preview" in node.texture.resource_path,"no celebrity photo loaded")
  for child in node.get_children():stack.append(child)
 for i in range(4):yield(self,"idle_frame")
 var picture=get_root().get_texture().get_data()
 picture.flip_y()
 check(picture.save_png("res://Logs/football-club-2026-final-home.png")==OK,"release Home screenshot saved")
 home.show_settings()
 var privacy_button=null
 for child in home.content.get_children():
  if child is Button and child.text=="PRIVACY POLICY":privacy_button=child
 check(is_instance_valid(privacy_button),"privacy available from Settings")
 privacy_button.emit_signal("pressed")
 check(home.page=="privacy" and home.content.get_node("PrivacyText").text.find("Mehedi13Wp")>=0,"readable in-app policy and developer contact")
 check(home.PRIVACY_URL=="https://mehedi13wp.github.io/football-club-2026/privacy-policy.html","existing published policy URL retained")
 check(home.content.get_node("PrivacyText").text.find("does not collect")>=0,"policy states offline collection behaviour")
 home.show_home()
 check(to_json(club.profile)==expected,"release menu and policy preserve club state")
 if failures==0:print("RELEASE_HOME_PASS")
 quit(failures)
