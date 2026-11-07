extends SceneTree
var failures:=0
func check(ok: bool,title: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+title)
func _init():call_deferred("checks")
func checks():
 var store=load("res://scripts/club_store.gd").new()
 store.profile=store.defaults()
 store.save_path="D:/football-club-2026/Logs/test-leave-store.json"
 for mode in ["quick","league","cup"]:
  store.profile.coins=2500000
  store.begin_match(mode,1)
  check(store.abandon_match().charged==1000000,"one 1M quit fee in "+mode)
  check(store.abandon_match().charged==0 and store.profile.coins==1500000,"duplicate leave cannot charge again")
  store.load_profile()
  check(store.profile.coins==1500000,"fee persists on disk")
 store.profile.coins=300000
 store.begin_match("quick",1)
 check(store.abandon_match().charged==300000 and store.profile.coins==0,"low balance floors at zero")
 store.begin_match("training",1)
 check(store.abandon_match().charged==0,"practice has no fee")
 store.profile.coins=2000000
 store.begin_match("quick",1)
 store.finish_match([1,0])
 check(store.abandon_match().charged==0 and store.profile.coins==3000000,"completed match cannot incur quit fee")
 store.free()
 var failed=load("res://tests/quit_save_failure_store.gd").new()
 failed.profile=failed.defaults()
 failed.begin_match("quick",1)
 check(not failed.abandon_match().ok and failed.profile.coins==2000000 and not failed.active.done,"failed save rolls back fee and leaves match playable")
 failed.free()
 var club=get_root().get_node("Club")
 club.save_path="D:/football-club-2026/Logs/test-leave-ui.json"
 club.profile=club.defaults()
 club.profile.name="Leave Test FC"
 club.profile.sound=false
 club.begin_match("quick",1)
 var expected: String=to_json(club.profile)
 var previous_auto: bool=is_auto_accept_quit()
 var previous_back: bool=is_quit_on_go_back()
 var game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 set_current_scene(game)
 game.skip_intro()
 game.set_physics_process(false)
 game._notification(MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST)
 check(game.leave_dialog.visible and game.paused,"Android Back opens confirmation and pauses match")
 game._notification(MainLoop.NOTIFICATION_WM_FOCUS_IN)
 check(game.paused,"regaining focus cannot resume behind the dialog")
 game.leave_dialog.hide()
 for i in range(3):yield(self,"idle_frame")
 check(not game.paused and to_json(club.profile)==expected,"Cancel resumes without changing profile or coins")
 game.show_home_prompt()
 game.leave_dialog.emit_signal("confirmed")
 game.confirm_leave_match()
 for i in range(4):yield(self,"idle_frame")
 check(current_scene.get("page")=="home" and club.profile.coins==1000000,"confirmed leave returns Home and charges once")
 check(is_auto_accept_quit()==previous_auto and is_quit_on_go_back()==previous_back,"match restores normal Back/quit policy after exit")
 club.load_profile()
 check(club.profile.coins==1000000,"UI fee survives reload")
 # Full-time Continue/Back must preserve the already-settled result.
 club.begin_match("quick",1)
 game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 var home=current_scene
 set_current_scene(game)
 home.queue_free()
 game.skip_intro()
 game.set_physics_process(false)
 game.score=[2,0]
 game.finish_match()
 var settled: int=club.profile.coins
 game._notification(MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST)
 for i in range(4):yield(self,"idle_frame")
 check(club.profile.coins==settled and settled==2000000,"Back after full time has no additional penalty")
 if failures==0:print("MATCH_LEAVE_PASS")
 quit(failures)
