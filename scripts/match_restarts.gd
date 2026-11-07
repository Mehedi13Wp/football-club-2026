extends Reference
const Config=preload("res://scripts/match_config.gd")
const Actions=preload("res://scripts/football_actions.gd")
var active:=false
var kind:=""
var team:=0
var spot:=Vector3.ZERO
var taker
var seconds:=0.0

var corner_roles:={}
var corner_live:=0.0
func reset():
 active=false
 corner_live=0.0
 corner_roles.clear()
func tick_live(delta: float):
 corner_live=max(0.0,corner_live-delta)
# A new bounded variation is chosen once per corner, never every frame.
var corner_serial:=0
func corner_target(actor) -> Vector3:
 var role: Dictionary=corner_roles[actor.get_instance_id()]
 var target: Vector3
 if role.has("mark"):
  var mark=role.mark
  var lateral: float=role.offset
  target=mark.translation+Vector3(lateral,0,sign(spot.z)*1.1)
  if not active and mark.actual_speed>0.2:
   target+=mark.velocity*0.16
 else:
  target=role.base
  if role.runner:
   var t: float=seconds if active else role.release_time
   var shift:=Vector3((sin(t*1.9+role.phase)-sin(role.phase))*1.15,0,(cos(t*1.45+role.phase)-cos(role.phase))*0.85)
   target+=shift
   if not active:
    var elapsed: float=2.8-corner_live
    var progress: float=clamp((elapsed-role.delay)/1.65,0,1)
    var curved: Vector3=target.linear_interpolate(role.finish,progress)
    curved.x+=sin(progress*PI)*role.curve
    target=curved
 target.x=clamp(target.x,-31.5,31.5)
 target.z=clamp(target.z,-50.5,50.5)
 target.y=1
 return target
func arrange_corner(game):
 corner_serial+=1
 var rng:=RandomNumberGenerator.new()
 rng.seed=2026+corner_serial*101+team*37+int(spot.x)*3
 var attackers:=[]
 for actor in game.teams[team]:
  if actor!=taker and not actor.keeper:attackers.push_front(actor)
 # Six varied starting positions around the goal, one short option, two covering.
 var slots:=[Vector2(4.9,45.2),Vector2(-4.3,43.6),Vector2(0.7,41.1),Vector2(-6.6,46.4),Vector2(7.3,40.0),Vector2(-1.7,38.5),Vector2(24.5,43.5),Vector2(-13,29),Vector2(10,23)]
 var finishes:=[Vector2(2.2,48.0),Vector2(-2.5,47.3),Vector2(0.4,45.3),Vector2(-4.8,47.9),Vector2(4.9,44.5),Vector2(-0.9,42.2)]
 for i in range(attackers.size()):
  var actor=attackers[i]
  var jitter:=Vector2(rng.randf_range(-0.7,0.7),rng.randf_range(-0.65,0.65))
  var base:=Vector3((slots[i].x+jitter.x)*sign(spot.x),1,(slots[i].y+jitter.y)*sign(spot.z))
  var finish: Vector3=base
  if i<6:finish=Vector3((finishes[i].x+jitter.x)*sign(spot.x),1,(finishes[i].y+jitter.y)*sign(spot.z))
  corner_roles[actor.get_instance_id()]={"base":base,"runner":i<6,"finish":finish,"phase":rng.randf_range(0,TAU),"delay":rng.randf_range(0,0.6),"curve":rng.randf_range(-1.3,1.3),"release_time":0.0}
  actor.translation=base
 var zones:=[Vector2(1.9,49.4),Vector2(-3.5,49),Vector2(20,40),Vector2(1,31)]
 var index:=0
 for actor in game.teams[1-team]:
  if actor.keeper:continue
  if index<6:
   var offset: float=(-0.85 if index%2==0 else 0.9)*sign(spot.x)+rng.randf_range(-0.2,0.2)
   corner_roles[actor.get_instance_id()]={"mark":attackers[index],"offset":offset}
   actor.translation=corner_target(actor)
  else:
   var base:=Vector3((zones[index-6].x+rng.randf_range(-0.5,0.5))*sign(spot.x),1,zones[index-6].y*sign(spot.z))
   corner_roles[actor.get_instance_id()]={"base":base,"runner":false}
   actor.translation=base
  index+=1
 for side in game.teams:
  for actor in side:
   if actor==taker:continue
   actor.facing=((spot-actor.translation)*Vector3(1,0,1)).normalized()
   actor.visual.rotation.y=atan2(actor.facing.x,actor.facing.z)

# Whole ball crossing; choose first crossed boundary on diagonal exits.
func classify(before: Vector3,after: Vector3,last_team: int) -> Dictionary:
 var candidates:=[]
 for axis in [0,2]:
  var extent: float=(34.0 if axis==0 else 52.5)+Config.BALL_RADIUS
  for side in [-1.0,1.0]:
   if after[axis]*side<=extent:continue
   var change: float=after[axis]-before[axis]
   var amount: float=clamp((extent*side-before[axis])/change,0,1) if abs(change)>0.0001 else 0.0
   candidates.append({"axis":axis,"side":side,"t":amount,"point":before.linear_interpolate(after,amount)})
 if candidates.empty():return {}
 var first: Dictionary=candidates[0]
 for candidate in candidates:
  if candidate.t<first.t:first=candidate
 var point: Vector3=first.point
 if first.axis==0:
  return {"kind":"THROW-IN","team":1-last_team,"spot":Vector3(first.side*34.0,Config.BALL_RADIUS,clamp(point.z,-51.5,51.5))}
 var defending: int=0 if first.side>0 else 1
 if last_team==defending:
  return {"kind":"CORNER","team":1-defending,"spot":Vector3(33.5 if point.x>=0 else -33.5,Config.BALL_RADIUS,first.side*52.0)}
 return {"kind":"GOAL KICK","team":defending,"spot":Vector3(4.0 if point.x>=0 else -4.0,Config.BALL_RADIUS,first.side*47.0)}
func begin(game,result: Dictionary):
 reset()
 active=true
 kind=result.kind
 team=result.team
 spot=result.spot
 seconds=0.0
 game._release_controlled_ball()
 game.controls.clear_touches()
 game.buffered_action=""
 game.action_seconds=0
 game.keepers.reset()
 game.pass_receiver=null
 game.ball.mode=RigidBody.MODE_STATIC
 game.ball.translation=spot
 game.ball.linear_velocity=Vector3.ZERO
 game.ball.angular_velocity=Vector3.ZERO
 game.ball_lock=0
 game.previous_ball=spot
 taker=game.teams[team][0] if kind=="GOAL KICK" else game.teams[team][1]
 if kind!="GOAL KICK":
  for actor in game.teams[team]:
   if not actor.keeper and actor.translation.distance_squared_to(spot)<taker.translation.distance_squared_to(spot):taker=actor
 for side in range(2):
  for i in range(game.teams[side].size()):
   var actor=game.teams[side][i]
   actor.velocity=Vector3.ZERO
   actor.last_motion=Vector3.ZERO
   actor.actual_speed=0
   actor.visual.locomotion.actual_speed=0
   if actor==taker:continue
   actor.translation=actor.home
   if kind=="THROW-IN" and side==team and not actor.keeper:
    actor.translation.z=clamp(spot.z+(i-5)*3.0,-46,46)
   if side!=team and actor.translation.distance_to(spot)<9.15:
    var away: Vector3=(actor.translation-spot).normalized()
    actor.translation=spot+away*9.5
    actor.translation.y=1
 if kind=="CORNER":arrange_corner(game)
 var inside:=Vector3(-sign(spot.x),0,-sign(spot.z)*0.5).normalized()
 if kind=="GOAL KICK":inside=Vector3(0,0,-sign(spot.z))
 taker.translation=spot-inside*0.8
 taker.translation.y=1
 taker.facing=inside
 taker.visual.rotation.y=atan2(inside.x,inside.z)
 if team==0:
  if not taker.keeper:game.select_player(game.teams[0].find(taker))
  game.manual_control()
 game.message.text=("YOU â€” " if team==0 else "CPU â€” ")+kind+(" | PASS: short / SHOOT: long" if team==0 else "")
 game.match_audio.cue("out")
func step(game,delta: float):
 seconds+=delta
 if kind=="CORNER":
  for side in game.teams:
   for actor in side:
    if corner_roles.has(actor.get_instance_id()):
     actor.run(game.tactics.steer(game,actor,corner_target(actor)),2.0,delta)
 game.ball.translation=spot
 if team==1 and seconds>=1.4:take(game,kind=="CORNER",0.5)
 elif team==0 and seconds>=8.0 and game.controls.action_fingers.empty():take(game,false,0.35)
func take(game,long_ball: bool,power: float):
 if not active:return
 var receiver=null
 var best:=INF
 for actor in game.teams[team]:
  if actor==taker or actor.keeper:continue
  var cost: float=actor.translation.distance_to(spot)
  if cost<best:
   receiver=actor
   best=cost
 var target: Vector3=receiver.translation if receiver!=null else spot+Vector3(0,0,-1 if team==0 else 1)*15
 if kind=="CORNER" and long_ball:target=Vector3(0,0.4,sign(spot.z)*43)
 elif long_ball:target=spot+Vector3(0,0,-1 if team==0 else 1)*lerp(20,38,power)
 var direction: Vector3=target-spot
 direction.y=0
 if team==0 and game.controls.movement.length()>0.2:
  direction=game.camera.input_direction(game.controls.movement)*max(8.0,direction.length())
 # Reject aim outside the field at the restart boundary.
 if abs(spot.x)>33 and direction.x*spot.x>0:direction.x=-direction.x
 if abs(spot.z)>46 and direction.z*spot.z>0:direction.z=-direction.z
 var velocity: Vector3=Actions.ground_pass(spot,spot+direction)
 if kind=="THROW-IN" or long_ball:
  var travel: float=clamp(direction.length()/18.0,0.45,1.8)
  velocity=direction/travel+Vector3.UP*(4.9*travel)
 active=false
 corner_live=2.8 if kind=="CORNER" and long_ball else 0.0
 if corner_live>0:
  for role in corner_roles.values():
   if role.has("release_time"):role.release_time=seconds
 game.ball.mode=RigidBody.MODE_RIGID
 game._kick(taker,velocity)
 if kind=="THROW-IN":taker.visual.throw_ball()
 game.ball.translation=spot+direction.normalized()*0.25
 game.ball.translation.y=1.8 if kind=="THROW-IN" else Config.BALL_RADIUS+0.04
 game.previous_ball=game.ball.translation
 game.pass_receiver=receiver if not long_ball else null
 game.last_touch_team=team
 game.message.text=kind+" taken"
 game.controls.clear_touches()
 game.manual_control()
