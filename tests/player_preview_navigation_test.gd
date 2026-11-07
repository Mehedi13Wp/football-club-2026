extends SceneTree
var failures:=0
func check(ok: bool,title: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+title)
func _init():call_deferred("checks")
func checks():
 var club=get_root().get_node("Club")
 club.save_path="D:/football-club-2026/Logs/test-preview-navigation.json"
 club.profile=club.defaults()
 club.profile.name="Preview Test FC"
 club.profile.coins=1350000
 club.profile.kit=2
 club.profile.sound=false
 check(club.save(),"navigation fixture saved")
 var expected: String=to_json(club.profile)
 var home=load("res://scenes/home.tscn").instance()
 get_root().add_child(home)
 set_current_scene(home)
 check(home.preview_available() and is_instance_valid(home.preview_button),"development/editor Home exposes preview button")
 if not is_instance_valid(home.preview_button):
  quit(1)
  return
 home.preview_button.emit_signal("pressed")
 var start:=OS.get_ticks_msec()
 while current_scene==home and OS.get_ticks_msec()-start<15000:yield(self,"idle_frame")
 var preview=current_scene
 check(preview!=home and preview.name=="PlayerPreview","real Home button opens PlayerPreview")
 if preview==home:
  quit(1)
  return
 check(preview.visual.skeleton.get_bone_count()==163,"actual navigation loads existing rig")
 preview.motion_buttons.sprint.emit_signal("pressed")
 for i in range(3):yield(self,"idle_frame")
 check(preview.current_motion=="sprint" and preview.visual.locomotion.state=="sprint","sprint touch button advances existing gait")
 preview.view_buttons.side.emit_signal("pressed")
 check(preview.current_view=="side","preview view button responds")
 check(preview.placeholder_label.text.find("PROCEDURAL PLACEHOLDER")>=0,"phone preview remains labelled")
 preview.home_button.emit_signal("pressed")
 start=OS.get_ticks_msec()
 while current_scene==preview and OS.get_ticks_msec()-start<15000:yield(self,"idle_frame")
 check(current_scene!=preview and current_scene.get("page")=="home","Back to Home returns to club Home")
 check(to_json(club.profile)==expected,"preview roundtrip preserves all club/coin state")
 club.load_profile()
 check(to_json(club.profile)==expected,"saved profile also unchanged")
 if failures==0:print("PLAYER_PREVIEW_NAVIGATION_PASS")
 quit(failures)
