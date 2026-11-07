extends Reference
var active:=false
var elapsed:=0.0
var saved_layers:=[]
const ENTRY_END:=6.8
const END:=13.0
func start(game):
 game.camera.set_cull_mask_bit(1,true)
 active=true
 elapsed=0
 saved_layers.clear()
 game.controls.clear_touches()
 game.controls.set_process_input(false)
 game.controls.visible=false
 for item in game.match_menu:item.visible=false
 game.message.visible=false
 game.control_status.visible=false
 game.commentary_caption.visible=false
 game.replay_skip.text="SKIP INTRO  >"
 game.replay_skip.visible=true
 game.ball.mode=RigidBody.MODE_STATIC
 for team in game.teams:
  for actor in team:
   saved_layers.append(actor.collision_layer)
   actor.collision_layer=0
   actor.velocity=Vector3.ZERO
   actor.last_motion=Vector3.ZERO
   actor.translation=origin(actor)
   actor.marker.visible=false
   actor.selection_arrow.visible=false
func origin(actor) -> Vector3:
 return Vector3(-37-(actor.number-1)*0.9,1,-1.5 if actor.team==0 else 1.5)
func lineup(actor) -> Vector3:
 return Vector3(-2.8 if actor.team==0 else 2.8,1,(actor.number-6)*2.15)
func step(game,delta: float):
 elapsed+=delta
 var center:=Vector3.ZERO
 for team in game.teams:
  for actor in team:
   # Broadcast cut: two orderly columns walk out, then show the completed line-up.
   var walking: bool=elapsed<6.8
   actor.translation=origin(actor)+Vector3(1.7*min(elapsed,6.8),0,0) if walking else lineup(actor)
   actor.last_motion=Vector3(0,0,0.38) if walking else Vector3.ZERO
   actor.actual_speed=1.7 if walking else 0.0
   actor.visual.locomotion.actual_speed=actor.actual_speed
   actor.visual.locomotion.sprint_requested=false
   actor.facing=Vector3(1,0,0) if walking else Vector3(1 if actor.team==0 else -1,0,0)
   if walking:actor.last_motion=Vector3(0.38,0,0)
   actor.visual.rotation.y=atan2(actor.facing.x,actor.facing.z)
   actor.visual.animate(delta,actor.last_motion)
   center+=actor.translation
 center/=22.0
 center.y=1
 game.camera.translation=center+Vector3(16,10,25)
 game.camera.v_offset=0
 game.camera.fov=49
 game.camera.look_at(center,Vector3.UP)
 game.broadcast.update()
 if elapsed>=END:finish(game)
func cancel(game):
 if not active:return
 active=false
 var index:=0
 for team in game.teams:
  for actor in team:
   actor.collision_layer=saved_layers[index]
   actor.last_motion=Vector3.ZERO
   actor.velocity=Vector3.ZERO
   actor.actual_speed=0
   index+=1
 game.controls.visible=true
 game.controls.set_process_input(true)
 for item in game.match_menu:item.visible=true
 game.message.visible=true
 game.control_status.visible=true
 game.commentary_caption.visible=true
 game.replay_skip.visible=false
 game.replay_skip.text="SKIP REPLAY  >"
 game.ball.mode=RigidBody.MODE_RIGID
 game.camera.initialized=false
func finish(game):
 if not active:return
 cancel(game)
 game._apply_reset()
 game.kickoff=0.8
 game.match_audio.fx("whistle")
 game.match_audio.cue("kickoff",3)
