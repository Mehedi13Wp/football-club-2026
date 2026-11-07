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
 game.paused=true
 call_deferred("checks")
func checks():
 var keeper=game.teams[0][0]
 for height in [0.75,1.55,2.35]:
  for speed in [16.0,28.0]:
   game._apply_reset()
   game.kickoff=0
   keeper.translation=Vector3(0,1,49)
   keeper.visual.rotation.y=PI
   keeper.visual.keeper_focus=Vector3(0,0,-1)
   keeper.visual.keeper_ready=1
   game.ball_owner=null
   game.ball.mode=RigidBody.MODE_STATIC
   game.ball.translation=Vector3(0,height,45)
   game.previous_ball=game.ball.translation
   game.ball.linear_velocity=Vector3(0,1.5,speed)
   var outcome:="miss"
   var lift:=0.0
   var closest:=100.0
   var nearest_ball:=Vector3.ZERO
   var nearest_hand:=Vector3.ZERO
   for frame in range(60):
    var dt:=1.0/120.0
    game.keepers.target(game,keeper,keeper.home)
    keeper.visual.animate(dt,Vector3.ZERO)
    lift=max(lift,keeper.visual.keeper_jump_height)
    game.previous_ball=game.ball.translation
    game.ball.translation+=game.ball.linear_velocity*dt
    game.ball.linear_velocity.y-=9.8*dt
    game.keepers.update(game,dt)
    for hand in keeper.visual.keeper_hand_positions():
     if hand.distance_to(game.ball.translation)<closest:
      closest=hand.distance_to(game.ball.translation)
      nearest_ball=game.ball.translation
      nearest_hand=hand
    if game.keepers.holding(keeper):
     outcome="catch"
     check(game.ball.translation.distance_to(keeper.visual.keeper_hand_center())<0.03,"held ball attached to hands")
     break
    if game.possession_state=="parried":
     outcome="parry"
     break
    if game.ball.translation.z>50:break
   print("KEEPER_SHOT height=",height," speed=",speed," outcome=",outcome," lift=",lift," minhand=",closest," ball=",nearest_ball," hand=",nearest_hand)
   check(outcome==("catch" if speed<22 else "parry"),"reachable low/chest/high shots catch or parry by power")
   if outcome=="catch":
    game.keepers.update(game,0.25)
    check(game.ball.translation.distance_to(keeper.visual.keeper_hand_center())<0.03,"chest hold remains attached to hands")
    game.keepers.update(game,1.1)
    check(game.ball_owner==null and keeper.visual.keeper_release_left>0,"keeper distributes with hand follow-through")
   if height==2.35:check(lift>0.1,"high incoming shot triggers jump")
 game.keepers.reset()
 check(not keeper.visual.keeper_holding and not keeper.visual.keeper_reaching,"reset clears keeper hand state")
 game.free()
 if failures==0:print("KEEPER_HANDS_PASS")
 quit(failures)
