extends SceneTree
var game
var failures:=0
func check(value: bool, title: String):
 if not value:
  failures+=1
  printerr("FAIL: "+title)
func _init():
 game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 game.skip_intro()
 call_deferred("checks")
func prepare_recording():
 game.restart_match()
 game._apply_reset()
 game.kickoff=0
 for i in range(40):
  game.ball.translation=Vector3(0,0.4,-43-i*0.24)
  game.player.translation=Vector3(0,1,-42-i*0.17)
  game.replay.record(game,1.0/15.0)
func checks():
 prepare_recording()
 game.previous_ball=Vector3(0,0.4,-52.5)
 game.ball.translation=Vector3(0,0.4,-53.2)
 game._tick_game(0.01)
 check(game.score==[1,0] and game.replay.active,"goal starts automatic replay with correct score")
 check(not game.controls.visible and game.replay_skip.visible,"replay replaces gameplay controls with skip")
 check(game.ball.mode==RigidBody.MODE_STATIC,"replay stops live ball simulation")
 var clock: float=game.remaining
 game._presentation_step(0.3)
 game.broadcast._process(0)
 check(game.broadcast.score_label.text=="1 : 0" and game.broadcast.clock_label.text=="03:00","scoreboard shows replay score and frozen clock")
 check(game.remaining==clock and game.score==[1,0],"replay does not consume match time or score twice")
 check(game.ball.translation.z>-52.5,"replay returns to recorded buildup")
 var elapsed: float=game.replay.elapsed
 game._notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
 game._presentation_step(0.3)
 check(game.replay.elapsed==elapsed,"focus loss pauses replay")
 game._notification(MainLoop.NOTIFICATION_WM_FOCUS_IN)
 game.skip_replay()
 check(not game.replay.active and game.reset_pending and game.controls.visible,"skip restores controls and schedules kickoff")
 game._physics_process(0.01)
 check(game.ball.translation.distance_to(Vector3(0,game.Config.BALL_RADIUS,1))<0.01 and game.kickoff>0,"kickoff restores live positions")
 for team in game.teams:
  for actor in team:check(actor.collision_layer==1,"actor collisions restored after replay")
 prepare_recording()
 game.replay.begin(game,1)
 for _i in range(50):
  if game.replay.active:game._presentation_step(0.25)
 check(not game.replay.active and game.controls.visible,"automatic replay completes without user input")
 prepare_recording()
 game.replay.begin(game,0)
 game.restart_match()
 check(not game.replay.active and game.replay.frames.empty() and game.score==[0,0],"restart cancels replay and clears history")
 game._apply_reset()
 for _i in range(100):game.replay.record(game,0.07)
 check(game.replay.frames.size()==66,"recording history stays bounded")
 check(is_instance_valid(game.broadcast) and not game.hud.visible,"broadcast scoreboard replaces legacy text HUD")
 if failures==0:print("GOAL_REPLAY_PASS")
 quit(failures)
