extends SceneTree
var lab
var failures := 0
func check(value: bool, title: String):
	if not value:
		failures+=1
		printerr("FAIL: "+title)
func _init():
	lab=load("res://scenes/player_practice.tscn").instance()
	get_root().add_child(lab)
	call_deferred("checks")
func checks():
	check(lab.teams[0].size()==1 and lab.teams[1].empty(),"isolated one-player lab")
	lab.reset_ball()
	check(lab.ball_owner==lab.player,"reset gives player possession")
	lab.player.facing=Vector3(1,0,0)
	lab._physics_process(0.02)
	check(lab.ball.translation.x>lab.player.translation.x,"ball follows turn")
	lab.shoot()
	check(lab.ball_owner==null and lab.ball.mode==RigidBody.MODE_RIGID and lab.ball.linear_velocity.z<0,"shot releases toward goal")
	lab.reset_ball()
	lab.controls.movement=Vector2.RIGHT
	lab.pass_ball()
	var right: Vector3=lab.camera.input_direction(Vector2.RIGHT)
	check(lab.ball.linear_velocity.dot(right)>10,"pass follows joystick aim")
	lab.reset_ball()
	check(lab.ball.mode==RigidBody.MODE_KINEMATIC and lab.release_seconds==0,"reset clears free-flight state")
	lab.player.visual.kick_left=0 # Test locomotion independently of the preceding pass animation.
	var locomotion = lab.player.visual.locomotion
	check(locomotion!=null,"football gait controller loaded")
	locomotion.sprint_requested=false
	lab.player.visual.animate(0.15,Vector3(0,0,1))
	check(locomotion.state=="jog","movement selects authored jog")
	locomotion.sprint_requested=true
	lab.player.visual.animate(0.15,Vector3(0,0,1))
	check(locomotion.state=="sprint","sprint selects authored clip")
	lab._notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
	check(lab.paused and lab.controls.movement==Vector2.ZERO,"focus loss pauses and releases controls")
	lab._notification(MainLoop.NOTIFICATION_WM_FOCUS_IN)
	check(not lab.paused,"focus return resumes practice")
	lab.reset_ball()
	lab.player.facing=Vector3(0,0,1)
	lab.shoot()
	check(lab.ball.translation.z < lab.player.translation.z-0.8,"backward-facing shooter releases ball toward goal outside own capsule")
	lab.reset_ball()
	lab.controls.clear_touches()
	lab.controls._press(Vector2(220,610),2)
	lab.controls._press(Vector2(840,640),3)
	check(lab.controls.sprinting,"sprint finger captured")
	var drag:=InputEventScreenDrag.new()
	drag.index=3
	drag.position=Vector2(1160,635)
	lab.controls._input(drag)
	check(not lab.controls.sprinting and lab.controls.shot_finger==3 and lab.ball_owner==lab.player,"slide from sprint to shoot begins charging")
	lab.controls._process(0.5)
	lab.controls._release_action(3)
	check(lab.ball_owner==null and lab.ball.linear_velocity.length()>15,"release charged shot fires actual shot")
	check(lab.controls.movement.x>0.4,"action slide preserves movement finger")
	lab.reset_ball()
	lab.controls._press(Vector2(840,640),3)
	drag.position=Vector2(990,640)
	lab.controls._input(drag)
	check(lab.ball_owner==null and lab.ball.linear_velocity.length()>10,"slide to pass fires actual directional pass")
	lab.controls.clear_touches()
	if failures==0:
		print("PLAYER_LAB_PASS")
	quit(failures)

