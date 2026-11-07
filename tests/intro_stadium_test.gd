extends SceneTree
var game
var failures:=0
func check(value: bool,title: String):
 if not value:
  failures+=1
  printerr("FAIL: "+title)
func _init():call_deferred("setup")
func setup():
 var club=get_root().get_node("Club")
 club.profile=club.defaults()
 club.active={}
 game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 call_deferred("checks")
func checks():
 check(game.intro.active and not game.controls.visible and game.replay_skip.visible,"fresh match enters skippable team entrance")
 check(game.match_audio.history.empty(),"kickoff voice waits until entrance ends")
 var clock: float=game.remaining
 game._presentation_step(5)
 check(game.remaining==clock and game.ball.mode==RigidBody.MODE_STATIC,"entrance freezes clock and live ball")
 game._presentation_step(5)
 for side in range(2):
  for actor in game.teams[side]:
   check(actor.translation.distance_to(game.intro.lineup(actor))<0.02,"all 22 players reach lineup")
   check(actor.facing.x>0.9 if side==0 else actor.facing.x< -0.9,"teams face one another")
 var elapsed: float=game.intro.elapsed
 game._notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
 game._presentation_step(0.5)
 check(game.intro.elapsed==elapsed,"focus loss pauses entrance")
 game._notification(MainLoop.NOTIFICATION_WM_FOCUS_IN)
 game.skip_intro()
 check(not game.intro.active and game.controls.visible and game.kickoff>0,"skip restores kickoff and controls")
 check(game.match_audio.history==["kickoff"],"whistle and welcome occur at kickoff")
 for team in game.teams:
  for actor in team:check(actor.collision_layer==1 and actor.translation==actor.home,"kickoff restores collision and formation")
 game.restart_match()
 check(game.intro.active and game.remaining==180,"restart begins a new entrance")
 game._presentation_step(13.1)
 check(not game.intro.active and game.remaining==180,"entrance completes automatically without consuming match time")
 var crowd:=0
 for child in game.get_children():
  if child.get_script()!=null and child.get_script().resource_path=="res://scripts/match_stadium.gd":crowd=child.spectator_count
 check(crowd>2500,"match stadium includes batched audience")
 check(game.match_audio.lines.kickoff.find("Black")>=0 and game.match_audio.lines.shot_red.begins_with("Black"),"commentary team identity matches dark kit")
 if failures==0:print("INTRO_STADIUM_PASS crowd=",crowd)
 quit(failures)
