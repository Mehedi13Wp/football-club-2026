extends Reference
const Config = preload("res://scripts/match_config.gd")
# Original offline football calculations. No Unity/Photon code or asset data copied.
static func pass_target(origin: Vector3, receiver: Vector3, motion: Vector3) -> Vector3:
 var distance := origin.distance_to(receiver)
 var travel := clamp(distance / 18.0, 0.1, 1.0)
 var lead := motion.limit_length(1) * Config.AI_SPEED * travel * 0.65
 var target := receiver + lead
 target.x = clamp(target.x,-32,32)
 target.z = clamp(target.z,-50,50)
 target.y = Config.BALL_RADIUS
 return target

static func ground_pass(origin: Vector3, target: Vector3) -> Vector3:
 var direction := target-origin
 direction.y = 0
 return direction.normalized()*clamp(direction.length()*1.05+5.0,10,24)+Vector3.UP*0.25

static func shot(origin: Vector3, goal_z: float, aim: float, power := 0.5) -> Vector3:
 var target := Vector3(clamp(aim,-1,1)*2.65,0.65,goal_z)
 var horizontal := target-origin
 horizontal.y = 0
 var speed: float=lerp(22.0,34.0,clamp(power,0,1))+clamp(horizontal.length()*0.04,0,2)
 var travel := horizontal.length()/speed
 # Aim at a reachable height; cap loft on long shots rather than launching over goal.
 var vertical := clamp((target.y-origin.y)/max(travel,0.05)+4.9*travel,0.8,5.0)
 return horizontal.normalized()*speed+Vector3.UP*vertical

static func dribble_position(actor: Vector3, facing: Vector3, motion: Vector3, seconds: float) -> Vector3:
 var stride := (0.5+0.5*sin(seconds*13.0))*0.14*motion.length()
 var target := actor+facing.normalized()*(0.72+stride)
 target.y = Config.BALL_RADIUS
 return target
