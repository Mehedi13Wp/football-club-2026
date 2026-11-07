extends SceneTree
var failures:=0
func check(ok: bool,title: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+title)
func _init():call_deferred("checks")
func checks():
 var club=get_root().get_node("Club")
 club.save_path="D:/football-club-2026/Logs/test-club-match.json"
 club.profile=club.defaults()
 club.create_club("Integration FC",1,2)
 club.profile.sound=false
 club.start_league()
 var home=load("res://scenes/home.tscn").instance()
 get_root().add_child(home)
 set_current_scene(home)
 home.start_match("league",club.opponent("league"))
 var started:=OS.get_ticks_msec()
 while current_scene==home and OS.get_ticks_msec()-started<15000:
  yield(self,"idle_frame")

 var game=current_scene
 check(game!=home and game.get("club_context")==true,"loading opens real match with club context")
 if game==home:
  quit(1)
  return
 game.skip_intro()
 check(game.player.visual.shirt_color==club.KITS[1],"chosen club kit reaches real player")
 check(game.match_audio.muted,"saved sound setting applied to match")
 game.score=[2,1]
 game.finish_match()
 game.finish_match()
 check(club.profile.league.round==1 and club.profile.league.table[0].pts==3,"full-time result advances season exactly once")
 check(game.result_panel.visible and not game.controls.visible,"result action replaces match controls")
 game.return_home()
 yield(self,"idle_frame")
 yield(self,"idle_frame")
 check(current_scene.get("page")=="result","continue returns to saved result screen")
 club.load_profile()
 check(club.profile.league.round==1 and club.profile.name=="Integration FC","completed match survives save reload")
 if failures==0:print("CLUB_MATCH_PASS")
 quit(failures)
