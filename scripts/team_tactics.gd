extends Reference
const Config = preload("res://scripts/match_config.gd")
# Stable formation anchors prevent opponent-following feedback collapse.
var pressers := {}
func reset():pressers.clear()
func choose_chaser(game, side: int):
 var best=game.nearest_field(side)
 var current=pressers.get(side,null)
 if current!=null and current.translation.distance_to(game.ball.translation)<=best.translation.distance_to(game.ball.translation)+2.5:
  return current
 pressers[side]=best
 return best
func formation_anchor(game, actor) -> Vector3:
 var attack: float=-1.0 if actor.team==0 else 1.0
 var progress: float=game.ball.translation.z*attack
 var owner=game.ball_owner
 var own: bool=owner!=null and owner.team==actor.team
 var phase: float=5.0 if own else (-3.0 if owner!=null else 0.0)
 var depth: float
 if actor.number<=5:
  depth=clamp(-26.0+progress*0.38+phase,-43,5)
 elif actor.number<=8:
  depth=clamp(-5.0+progress*0.43+phase,-31,25)
 else:
  depth=clamp(16.0+progress*0.32+phase,-8,41)
 var width: float=actor.home.x*(0.98 if own else 0.9)
 width+=clamp(game.ball.translation.x*0.12,-3.5,3.5)
 return Vector3(clamp(width,-30,30),1,depth*attack)
func target(game, actor, chaser) -> Vector3:
 var ball: Vector3=game.ball.translation
 var owner=game.ball_owner
 var attack: float=-1.0 if actor.team==0 else 1.0
 var destination: Vector3=formation_anchor(game,actor)
 if actor.keeper:
  actor.ai_role="keeper"
  return Vector3(clamp(ball.x*0.4,-3,3),1,-attack*49)
 if game.restarts.corner_live>0 and owner==null and game.restarts.corner_roles.has(actor.get_instance_id()):
  actor.ai_role="corner_run" if actor.team==game.restarts.team else "corner_mark"
  return game.restarts.corner_target(actor)
 if actor==game.pass_receiver and owner==null:
  actor.ai_role="receive"
  destination=ball+game.ball.linear_velocity*0.18
 elif actor==owner:
  actor.ai_role="carry"
  destination=actor.translation+Vector3(clamp(-actor.translation.x*0.08,-1,1),0,attack*12)
 elif owner!=null and owner.team==actor.team:
  actor.ai_role="support"
  # Keep distinct lanes; offer nearby passing triangles without chasing the carrier.
  if actor.number>=6 and abs(actor.home.x-owner.translation.x)<12:
   destination.z=clamp(destination.z*0.6+(owner.translation.z+attack*(8 if actor.number>=9 else -7))*0.4,-44,44)
 elif actor==chaser:
  actor.ai_role="press"
  var velocity: Vector3=game.ball.linear_velocity
  if owner!=null:velocity=owner.last_motion*Config.NORMAL_SPEED
  destination=ball+velocity*clamp(actor.translation.distance_to(ball)/18.0,0.05,0.35)
 else:
  actor.ai_role="cover"
  # Mark locally while keeping at least 80% of the role's formation anchor.
  var mark=null
  var nearest:=13.0
  for opponent in game.teams[1-actor.team]:
   if opponent.keeper:continue
   var distance: float=opponent.translation.distance_to(destination)
   if distance<nearest:
    nearest=distance
    mark=opponent
  if mark!=null:
   var goal_side: Vector3=mark.translation+Vector3(0,0,-attack*2.5)
   destination=destination.linear_interpolate(goal_side,0.2)
 destination.y=1
 destination.x=clamp(destination.x,-32,32)
 destination.z=clamp(destination.z,-50,50)
 return destination
func steer(game, actor, destination: Vector3) -> Vector3:
 var direction: Vector3=(destination-actor.translation)*Vector3(1,0,1)
 var arrival: Vector3=direction/2.2
 if direction.length()<0.55:arrival=Vector3.ZERO
 var separation:=Vector3.ZERO
 for teammate in game.teams[actor.team]:
  if teammate==actor:continue
  var offset: Vector3=(actor.translation-teammate.translation)*Vector3(1,0,1)
  var distance:=offset.length()
  if distance<0.01:
   offset=Vector3(-1 if actor.number<teammate.number else 1,0,0)
   distance=0.01
  if distance<2.5:separation+=offset.normalized()*(2.5-distance)/2.5
 return (arrival.limit_length(1)+separation*1.15).limit_length(1)

func lane_clear(game, side: int, origin: Vector3, destination: Vector3) -> bool:
	var a := Vector2(origin.x, origin.z)
	var b := Vector2(destination.x, destination.z)
	for defender in game.teams[1 - side]:
		var point := Vector2(defender.translation.x, defender.translation.z)
		if point.distance_to(a) < 0.7:
			continue
		if Geometry.get_closest_point_to_segment_2d(point, a, b).distance_to(point) < 1.0:
			return false
	return true

func receiver(game, actor):
	var best = null
	var best_score := -INF
	var attack := -1.0 if actor.team == 0 else 1.0
	for teammate in game.teams[actor.team]:
		if teammate == actor or teammate.keeper:
			continue
		var distance: float = teammate.translation.distance_to(actor.translation)
		if distance < 2.5 or distance > 32 or not lane_clear(game, actor.team, actor.translation, teammate.translation):
			continue
		var score: float = (teammate.translation.z - actor.translation.z) * attack - distance * 0.15
		for defender in game.teams[1 - actor.team]:
			if defender.translation.distance_to(teammate.translation) < 2:
				score -= 8
		if score > best_score:
			best_score = score
			best = teammate
	return best
