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
 game.set_process(false)
 game.paused=true
 for side in game.teams:
  for actor in side:actor.set_process(false)
 call_deferred("checks")
func checks():
 for side in [0,1]:
  for scenario in [{"across":false,"pace":4.4},{"across":true,"pace":4.4},{"across":false,"pace":6.4},{"across":true,"pace":6.4}]:
   var across: bool=scenario.across
   var pace: float=scenario.pace
   game._apply_reset()
   game.kickoff=0
   for roster in game.teams:
    for actor in roster:actor.translation=Vector3(28,1,0)
   var keeper=game.teams[side][0]
   var attacker=game.teams[1-side][9]
   var end: float=1.0 if side==0 else -1.0
   keeper.translation=Vector3(0,1,49*end)
   keeper.visual.rotation.y=PI if side==0 else 0
   keeper.visual.keeper_focus=Vector3(0,0,-end)
   keeper.visual.keeper_ready=1
   attacker.translation=Vector3(-4 if across else 0,1,(46 if across else 40)*end)
   var direction:=Vector3.RIGHT if across else Vector3(0,0,end)
   attacker.facing=direction
   # Suppress automatic AI shooting: this scenario reproduces a controlled dribble.
   game.player=attacker
   game.auto_play=false
   game.ball_owner=attacker
   game.ball.mode=RigidBody.MODE_KINEMATIC
   game._dribble(attacker)
   game.previous_ball=game.ball.translation
   var start: Vector3=keeper.translation
   var advanced:=0.0
   var outcome:="miss"
   var jump:=0.0
   var closest:=100.0
   var contact_ball:=Vector3.ZERO
   var contact_hand:=Vector3.ZERO
   for frame in range(180):
    var dt:=1.0/60.0
    if game.ball_owner==attacker:
     attacker.run(direction,pace,dt)
     game._dribble(attacker)
    var destination: Vector3=game.keepers.target(game,keeper,keeper.home)
    keeper.run(game.tactics.steer(game,keeper,destination),game.keepers.speed(game,keeper),dt)
    keeper.visual.keeper_focus=((game.ball.translation-keeper.translation)*Vector3(1,0,1)).normalized()
    keeper.visual.animate(dt,keeper.last_motion)
    game.keepers.update(game,dt)
    game._update_possession(dt)
    for hand in keeper.visual.keeper_hand_positions():
     var distance: float=hand.distance_to(game.ball.translation)
     if distance<closest:
      closest=distance
      contact_ball=game.ball.translation
      contact_hand=hand
    advanced=max(advanced,start.distance_to(keeper.translation))
    jump=max(jump,keeper.visual.keeper_jump_height)
    if game.keepers.holding(keeper):
     outcome="catch"
     check(game.ball_owner==keeper,"keeper wins controlled ball into hands")
     break
    if abs(game.ball.translation.z)>52.5 or (across and abs(game.ball.translation.x)>6.0):break
    game.previous_ball=game.ball.translation
    yield(self,"physics_frame")
   print("KEEPER_1V1 side=",side," across=",across," pace=",pace," outcome=",outcome," advance=",advanced," jump=",jump," minhand=",closest," ball=",contact_ball," hand=",contact_hand)
   check(outcome=="catch","keeper challenges dribbler in front of goal")
   check(advanced>0.5,"keeper advances to close down")
   check(jump<0.01,"ground ball uses low scoop rather than jumping")
 game._apply_reset()
 var keeper=game.teams[0][0]
 keeper.translation=Vector3(0,1,49)
 game.ball_owner=game.teams[0][9]
 game.ball.translation=Vector3(0,0.153,48)
 check(game.keepers.challenge_prediction(game,keeper).empty(),"keeper does not handle a teammate's controlled ball")
 game.ball_owner=null
 game.ball.translation=Vector3(0,0.153,30)
 check(game.keepers.challenge_prediction(game,keeper).empty(),"keeper does not hand-scoop outside penalty area")
 game.free()
 if failures==0:print("KEEPER_ONE_V_ONE_PASS")
 quit(failures)
