extends Reference
const INTERVAL := 1.0/15.0
const MAX_FRAMES := 66
var frames := []
var accumulator := 0.0
var active := false
var elapsed := 0.0
var scorer := 0
var saved_shapes := []
func clear():
 frames.clear()
 accumulator=0
 active=false
 elapsed=0
func record(game, delta: float, force := false):
 accumulator+=delta
 if not force and accumulator<INTERVAL:return
 accumulator=0
 var actors:=[]
 for team in game.teams:
  for actor in team:
   var pose:={"position":actor.translation,"facing":actor.facing,"motion":actor.last_motion,"yaw":actor.visual.rotation.y,"kick":actor.visual.kick_left,"phase":actor.visual.phase}
   if actor.keeper:
    var v=actor.visual
    pose["keeper"]={"save":v.save_left,"side":v.save_side,"height":v.save_height,"reach":v.keeper_reaching,"hold":v.keeper_holding,"target":v.keeper_ball_target,"release":v.keeper_release_left,"release_target":v.keeper_release_target}
   actors.append(pose)
 frames.append({"ball":game.ball.translation,"actors":actors})
 if frames.size()>MAX_FRAMES:frames.pop_front()
func begin(game, side: int):
 scorer=side
 record(game,0,true)
 active=true
 elapsed=0
 game.controls.clear_touches()
 game.controls.set_process_input(false)
 game.controls.visible=false
 for item in game.match_menu:item.visible=false
 game.message.visible=false
 game.control_status.visible=false
 game.commentary_caption.visible=false
 game.buffered_action=""
 game.action_seconds=0
 game.ball.mode=RigidBody.MODE_STATIC
 # Replay poses must not collide with the live world's rigid bodies.
 saved_shapes.clear()
 for team in game.teams:
  for actor in team:
   saved_shapes.append(actor.collision_layer)
   actor.collision_layer=0
 game.replay_skip.visible=true
func step(game, delta: float):
 elapsed+=delta
 var duration: float=max(INTERVAL,(frames.size()-1)*INTERVAL)
 var play: float=max(0,elapsed-0.8)*0.72
 var phase: float=clamp(play/INTERVAL,0,max(0,frames.size()-1))
 var index:=int(phase)
 var next_index: int=int(min(index+1,frames.size()-1))
 var a: Dictionary=frames[index]
 var b: Dictionary=frames[next_index]
 var amount: float=phase-index
 game.ball.translation=a.ball.linear_interpolate(b.ball,amount)
 var count:=0
 for team in game.teams:
  for actor in team:
   var before: Dictionary=a.actors[count]
   var after: Dictionary=b.actors[count]
   actor.translation=before.position.linear_interpolate(after.position,amount)
   actor.facing=before.facing.linear_interpolate(after.facing,amount)
   actor.last_motion=before.motion
   actor.visual.rotation.y=lerp_angle(before.yaw,after.yaw,amount)
   actor.visual.kick_left=before.kick
   actor.visual.phase=before.phase
   if before.has("keeper"):
    var ka: Dictionary=before.keeper
    var kb: Dictionary=after.keeper
    var v=actor.visual
    v.save_left=lerp(ka.save,kb.save,amount)
    v.save_side=ka.side
    v.save_height=ka.height
    v.keeper_reaching=ka.reach
    v.keeper_holding=ka.hold
    v.keeper_ball_target=ka.target.linear_interpolate(kb.target,amount)
    v.keeper_release_left=lerp(ka.release,kb.release,amount)
    v.keeper_release_target=ka.release_target.linear_interpolate(kb.release_target,amount)
   actor.visual.animate(delta*0.72,before.motion)
   count+=1
 var goal_z: float=-52.5 if scorer==0 else 52.5
 var focus: Vector3=game.ball.translation.linear_interpolate(Vector3(0,0.8,goal_z),0.2)
 focus.x=clamp(focus.x,-20,20)
 focus.z=clamp(focus.z,-51,51)
 var position: Vector3=focus+Vector3(19,13,9 if scorer==0 else -9)
 game.camera.translation=position
 game.camera.v_offset=0
 game.camera.fov=48
 game.camera.look_at(focus,Vector3.UP)
 game.broadcast.update()
 if play>=duration+0.6:
  finish(game)
func finish(game):
 if not active:return
 active=false
 var count:=0
 for team in game.teams:
  for actor in team:
   actor.collision_layer=saved_shapes[count]
   actor.last_motion=Vector3.ZERO
   actor.visual.kick_left=0
   actor.visual.save_left=0
   actor.visual.keeper_holding=false
   actor.visual.keeper_reaching=false
   actor.visual.keeper_release_left=0
   count+=1
 game.controls.visible=true
 for item in game.match_menu:item.visible=true
 game.message.visible=true
 game.control_status.visible=true
 game.commentary_caption.visible=true
 game.controls.set_process_input(true)
 game.replay_skip.visible=false
 game.camera.initialized=false
 game.ball.mode=RigidBody.MODE_RIGID
 clear()
 game.reset_positions()
