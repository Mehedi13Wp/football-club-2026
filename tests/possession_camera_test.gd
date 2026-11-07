extends SceneTree
var failures:=0
func check(ok: bool,title: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+title)
func _init():call_deferred("checks")
func checks():
 var camera=load("res://scripts/broadcast_camera.gd").new()
 get_root().add_child(camera)
 camera.follow(1.0/60,Vector3(0,1,20),Vector3(0,0.2,0),false,Vector3(0,1,0),true)
 check(abs(camera.focus.z)<0.01,"possession camera centres on actual owner rather than distant selected player")
 var close: float=camera.boom.length()
 var old: Vector3=camera.translation
 camera.follow(1.0/60,Vector3(0,1,20),Vector3(0,0.2,-25),true,Vector3(0,1,-24),true)
 check(camera.translation.distance_to(old)<3.0,"switching owner/view is smooth rather than a cut")
 for i in range(180):camera.follow(1.0/60,Vector3.ZERO,Vector3.ZERO,false,Vector3.ZERO,false)
 check(camera.boom.length()>close,"loose ball opens the camera slightly")
 var right: Vector3=camera.input_direction(Vector2.RIGHT)
 var up: Vector3=camera.input_direction(Vector2.UP)
 var origin: Vector2=camera.unproject_position(Vector3.ZERO)
 check(camera.unproject_position(right).x>origin.x and camera.unproject_position(up).y<origin.y,"camera retains screen-relative joystick axes")
 check(not camera.get_cull_mask_bit(1),"roof hidden during live play")
 camera.free()
 if failures==0:print("POSSESSION_CAMERA_PASS")
 quit(failures)
