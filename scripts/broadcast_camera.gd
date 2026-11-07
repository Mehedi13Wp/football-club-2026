extends Camera
# Elevated broadcast view: stable sideline axes, continuous possession follow.
var focus:=Vector3.ZERO
var initialized:=false
var boom:=Vector3(24,21,0)
var view_fov:=42.0
func follow(delta: float,actor: Vector3,ball: Vector3,tactical: bool,holder:=Vector3.ZERO,controlled:=false):
 set_cull_mask_bit(1,false)
 var target: Vector3=holder*0.65+ball*0.35 if controlled else actor*0.15+ball*0.85
 target.y=0
 target.x=clamp(target.x,-28,28)
 target.z=clamp(target.z,-43,43)
 var wing_zoom:=1.0
 if abs(ball.z)>34:
  # Pull centrally and widen at the goal line so both posts remain visible.
  target.x=clamp(target.x,-6,6)
  wing_zoom+=clamp(abs(ball.x)/34.0,0,1)*0.6
 var live_boom:=Vector3(23.2,20.3,0) if controlled and abs(ball.z)<30 else Vector3(24,21,0)
 if not controlled and abs(ball.z)<30:live_boom=Vector3(26,22.5,0)
 var desired_boom: Vector3=Vector3(52,44,0) if tactical else live_boom*wing_zoom
 var desired_fov: float=44.0 if tactical else 42.0
 if not initialized:
  focus=target
  boom=desired_boom
  view_fov=desired_fov
  initialized=true
 else:
  var dt: float=max(delta,0)
  focus=focus.linear_interpolate(target,1.0-exp(-dt*4.5))
  boom=boom.linear_interpolate(desired_boom,1.0-exp(-dt*2.8))
  view_fov=lerp(view_fov,desired_fov,1.0-exp(-dt*2.8))
 fov=view_fov
 translation=focus+boom
 look_at(focus,Vector3.UP)
 v_offset=-1.8
func input_direction(stick: Vector2) -> Vector3:
 var right:=global_transform.basis.x
 var down:=global_transform.basis.z
 right.y=0
 down.y=0
 return (right.normalized()*stick.x+down.normalized()*stick.y).limit_length(1)
