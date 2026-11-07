extends Reference
# Bounded prediction plus wrist-contact catches, parries and hand-held distribution.
const Config=preload("res://scripts/match_config.gd")
var holds:={}
var recovery:={}
var actors:={}
func reset():
 for actor in actors.values():
  if not is_instance_valid(actor):continue
  actor.visual.keeper_holding=false
  actor.visual.keeper_reaching=false
  actor.visual.save_left=0.0
  actor.visual.keeper_release_left=0.0
 holds.clear()
 recovery.clear()
 actors.clear()
func prediction(game,actor) -> Dictionary:
 var velocity: Vector3=game.ball.linear_velocity
 var incoming: float=velocity.z*(1.0 if actor.team==0 else -1.0)
 if game.ball_owner!=null or incoming<2.0:return {}
 var time: float=(actor.translation.z-game.ball.translation.z)/velocity.z
 if time<0 or time>1.2:return {}
 var point: Vector3=game.ball.translation+velocity*time+Vector3.DOWN*4.9*time*time
 point.y=max(0.153,point.y)
 if abs(point.x)>5.0 or point.y>3.2:return {}
 return {"point":point,"time":time}
func prepare_save(game,actor,result: Dictionary):
 if result.empty() or float(recovery.get(actor.team,0))>0:return
 if result.time>0.42 or abs(result.point.x-actor.translation.x)>2.6:return
 var visual=actor.visual
 if visual.save_left<=0:
  var offset: Vector3=result.point-actor.translation
  var local: Vector3=Basis(Vector3.UP,-visual.rotation.y).xform(offset)
  visual.save_pose(clamp(local.x/1.8,-1,1),result.point.y)
 visual.keeper_reaching=true
 visual.keeper_ball_target=game.ball.translation
func inside_area(actor,point: Vector3) -> bool:
 var depth: float=point.z*sign(actor.home.z)
 return abs(point.x)<=20.0 and depth>=36.0 and depth<=52.5+Config.BALL_RADIUS
func close_threat(game,actor) -> bool:
 if not inside_area(actor,game.ball.translation):return false
 if game.ball_owner!=null and game.ball_owner.team==actor.team:return false
 if game.ball_owner==null and game.ball.linear_velocity.z*sign(actor.home.z)<-2.0 and game.ball.linear_velocity.length()>7.0:return false
 return game.ball.translation.y<3.2
func challenge_prediction(game,actor) -> Dictionary:
 var result:=prediction(game,actor)
 if not result.empty():return result
 if not close_threat(game,actor):return {}
 var distance: float=Vector2(game.ball.translation.x-actor.translation.x,game.ball.translation.z-actor.translation.z).length()
 if distance>4.0:return {}
 return {"point":game.ball.translation,"time":max(0.0,distance-0.8)/6.2}
func speed(game,actor) -> float:
 if not holds.has(actor.team) and close_threat(game,actor):return 6.2
 return Config.KEEPER_SPEED
func target(game,actor,fallback: Vector3) -> Vector3:
 if holds.has(actor.team):return actor.translation
 var shot:=prediction(game,actor)
 if not shot.empty():
  prepare_save(game,actor,shot)
  # Stay on the advanced line when the attacker shoots; do not retreat home.
  var depth: float=clamp(actor.translation.z*sign(actor.home.z),40.0,49.0)
  return Vector3(clamp(shot.point.x,-4.5,4.5),1,depth*sign(actor.home.z))
 if not close_threat(game,actor):return fallback
 var ball: Vector3=game.ball.translation
 var goal:=Vector3(0,1,actor.home.z)
 var approach: Vector3=(ball-goal)*Vector3(1,0,1)
 var distance: float=approach.length()
 var target: Vector3
 if actor.translation.distance_to(ball)<7.0:
  var lead: Vector3=game.ball_owner.velocity*0.10 if game.ball_owner!=null else game.ball.linear_velocity*0.10
  target=ball+lead
 else:
  target=goal+approach.normalized()*min(8.5,max(1.5,distance*0.70))
 target.x=clamp(target.x,-16.5,16.5)
 target.z=clamp(target.z*sign(actor.home.z),37.0,50.0)*sign(actor.home.z)
 target.y=1
 prepare_save(game,actor,challenge_prediction(game,actor))
 return target
func hold_position(actor) -> Vector3:
 var front: Vector3=actor.visual.global_transform.basis.z.normalized()
 return actor.translation+Vector3(0,0.55+actor.visual.keeper_jump_height*1.35,0)+front*0.48
func update(game,delta: float):
 for side in range(2):
  var actor=game.teams[side][0]
  actors[side]=actor
  var visual=actor.visual
  recovery[side]=max(0.0,float(recovery.get(side,0))-delta)
  if holds.has(side):
   if game.ball_owner!=actor:
    holds.erase(side)
    visual.keeper_holding=false
    visual.keeper_reaching=false
    continue
   holds[side]-=delta
   visual.keeper_holding=true
   visual.keeper_reaching=false
   visual.keeper_ball_target=hold_position(actor)
   visual.animate(0,Vector3.ZERO)
   game.ball.mode=RigidBody.MODE_KINEMATIC
   game.ball.translation=visual.keeper_hand_center()
   game.ball.linear_velocity=Vector3.ZERO
   game.ball.angular_velocity=Vector3.ZERO
   if holds[side]<=0:
    holds.erase(side)
    visual.keeper_holding=false
    game.distribute_keeper(actor,true)
   continue
  visual.keeper_holding=false
  var result:=challenge_prediction(game,actor)
  if result.empty() or float(recovery[side])>0:
   if visual.save_left<=0 or float(recovery[side])>0:visual.keeper_reaching=false
   continue
  prepare_save(game,actor,result)
  var offset: Vector3=game.ball.translation-actor.translation
  if not inside_area(actor,game.ball.translation):continue
  if Vector2(offset.x,offset.z).length()>2.6 or game.ball.translation.y<0.05 or game.ball.translation.y>3.2:continue
  visual.animate(0,actor.last_motion)
  var hands: Array=visual.keeper_hand_positions()
  var touch:=false
  for hand in hands:
   var closest: Vector3=Geometry.get_closest_point_to_segment(hand,game.previous_ball,game.ball.translation)
   if hand.distance_to(game.ball.translation)<0.45 or hand.distance_to(closest)<0.38:
    touch=true
  if not touch:continue
  var controlled: bool=game.ball_owner!=null
  var speed: float=game.ball_owner.velocity.length() if controlled else game.ball.linear_velocity.length()
  var side_reach: float=sign(offset.x) if abs(offset.x)>0.15 else (-1.0 if actor.translation.x>=0 else 1.0)
  game.last_touch_team=side
  recovery[side]=1.05
  if not controlled and (speed>22.0 or abs(offset.x)>1.4):
   visual.keeper_reaching=false
   game._release_controlled_ball()
   game.ball.linear_velocity=Vector3(side_reach*lerp(6.0,10.0,clamp(speed/35.0,0,1)),2.0,-sign(actor.home.z)*9.0)
   game.ball_lock=0.25
   game.possession_state="parried"
  else:
   game.ball_owner=actor
   game.ball_lock=0
   game.possession_state="keeper hold"
   game.ball.mode=RigidBody.MODE_KINEMATIC
   game.ball.linear_velocity=Vector3.ZERO
   game.ball.angular_velocity=Vector3.ZERO
   visual.keeper_holding=true
   visual.keeper_reaching=false
   # Contact begins between the hands, then transfers into the chest hold.
   visual.keeper_ball_target=game.ball.translation
   visual.animate(0,Vector3.ZERO)
   game.ball.translation=visual.keeper_hand_center()
   holds[side]=1.15
  game.match_audio.cue("keeper")
func holding(actor) -> bool:
 return holds.has(actor.team)
