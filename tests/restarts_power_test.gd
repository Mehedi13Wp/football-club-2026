extends SceneTree
var game
var failures:=0
func check(ok: bool,title: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+title)
func _init():
 game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 game.skip_intro()
 game.set_physics_process(false)
 call_deferred("checks")
func checks():
 var rules=game.restarts
 for sign_z in [-1.0,1.0]:
  var defending: int=0 if sign_z>0 else 1
  var corner=rules.classify(Vector3(10,0.2,sign_z*52),Vector3(10,0.2,sign_z*53),defending)
  check(corner.kind=="CORNER" and corner.team==1-defending,"defender last touch awards corner at either end")
  var goal_kick=rules.classify(Vector3(10,0.2,sign_z*52),Vector3(10,0.2,sign_z*53),1-defending)
  check(goal_kick.kind=="GOAL KICK" and goal_kick.team==defending,"attacker last touch awards goal kick")
 for sign_x in [-1.0,1.0]:
  var throw_in=rules.classify(Vector3(sign_x*33,0.2,12),Vector3(sign_x*35,0.2,12),1)
  check(throw_in.kind=="THROW-IN" and throw_in.team==0 and abs(throw_in.spot.z-12)<0.01,"throw-in belongs to opposing team at exit position")
 check(rules.classify(Vector3(33,0.2,0),Vector3(34.1,0.2,0),0).empty(),"whole ball must cross line")
 var soft=game.Actions.shot(Vector3(0,0.22,-44),-52.5,0,0)
 var hard=game.Actions.shot(Vector3(0,0.22,-44),-52.5,0,1)
 check(hard.length()>soft.length()+10,"charged close-range shot has materially more power")
 for kind in ["CORNER","GOAL KICK","THROW-IN"]:
  for team in [0,1]:
   game._apply_reset()
   game.kickoff=0
   rules.begin(game,{"kind":kind,"team":team,"spot":Vector3(33.5 if kind!="GOAL KICK" else 4,0.18,-52 if kind=="CORNER" else 25)})
   var remaining: float=game.remaining
   game._physics_process(0.1)
   check(game.remaining==remaining,"clock paused during restart")
   if team==0:game.pass_ball()
   else:rules.step(game,1.5)
   check(not rules.active and game.ball.linear_velocity.length()>5,"user/CPU can execute "+kind)
   check(game.last_touch_team==team,"restart records correct last touch")
   if kind=="THROW-IN":
    rules.taker.visual.animate(0.1,Vector3.ZERO)
    check(rules.taker.visual.animation_state=="throw","throw-in uses two-arm gesture rather than kick")
 game._apply_reset()
 game.kickoff=0
 game.player.translation=Vector3(0,1,-40)
 game.ball_owner=game.player
 game.ball.translation=Vector3(0,0.18,-40.7)
 var c=game.controls
 c._press(Vector2(220,610),2)
 c._press(c.SPRINT,3)
 c._press(c.SHOOT,4)
 var drift:=InputEventScreenDrag.new()
 drift.index=4
 drift.position=c.SHOOT+Vector2(-95,0)
 c._input(drift)
 check(c.shot_finger==4,"normal thumb drift retains shooting finger")
 c._process(0.7)
 check(c.sprinting and c.movement.x>0.4 and c.shot_power>0.8,"three fingers independently move sprint and charge")
 c._release_action(4)
 check(game.ball_owner==null and game.ball.linear_velocity.length()>27,"release fires strong shot")
 check(c.sprinting and c.movement.x>0.4,"shot release retains joystick and sprint")
 c.clear_touches()
 c._press(c.SHOOT,4)
 c.clear_touches()
 check(c.shot_finger==-1 and c.shot_power==0,"focus/reset cancels pending charge")
 game.free()
 if failures==0:print("RESTARTS_POWER_PASS")
 quit(failures)
