extends SceneTree
var game
var elapsed:=0.0
var checks:=0
var min_width:=100.0
var max_crowd:=0
func _init():
 game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 game.skip_intro()
 call_deferred("start")
func start():
 Engine.time_scale=6
 game.kickoff=0
 game.idle_seconds=2
 for team in game.teams:
  for actor in team:actor.set_process(false)
func _iteration(delta):
 if game==null or game.ball==null:return false
 game.paused=false
 if game.replay.active:game.skip_replay()
 elapsed+=delta
 if elapsed>8:
  for team in game.teams:
   var lo:=100.0
   var hi:=-100.0
   var crowd:=0
   for i in range(1,11):
    lo=min(lo,team[i].translation.x)
    hi=max(hi,team[i].translation.x)
    if game._flat_distance(team[i].translation,game.ball.translation)<5:crowd+=1
   min_width=min(min_width,hi-lo)
   max_crowd=max(max_crowd,crowd)
   checks+=1
 if elapsed>=35:
  print("LIVE_SPACING width_min=",min_width," crowd_max=",max_crowd," samples=",checks," remaining=",game.remaining)
  if checks>0 and min_width>30 and max_crowd<=4 and game.remaining<170:
   print("LIVE_SPACING_PASS")
   quit(0)
  else:
   printerr("FAIL: live match crowded or lost width")
   quit(1)
 return false
