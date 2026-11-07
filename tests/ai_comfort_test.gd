extends SceneTree
var game
var failures := 0
func check(value: bool, title: String):
	if not value:
		failures += 1
		printerr("FAIL: " + title)
func _init():
	game = load("res://scenes/main.tscn").instance()
	get_root().add_child(game)
	game.skip_intro()
	call_deferred("run_checks")
func spread():
	game._apply_reset()
	game.kickoff = 0
	game.paused = false
	for side in range(2):
		for i in range(11):
			game.teams[side][i].translation = Vector3(-10 + i * 4, 1, -13 if side == 0 else 13)
func run_checks():
	spread()
	var cpu = game.teams[1][4]
	var receiver = game.teams[1][2]
	cpu.translation = Vector3(0, 1, -4)
	receiver.translation = Vector3(5, 1, 0)
	game.player.translation = Vector3(-1.7, 1, -4)
	game.ball.translation = Vector3(0, 0.18, -3.2)
	game.ball_owner = cpu
	var chaser = game.nearest_field(0)
	var pressure: Vector3 = game.tactics.target(game, chaser, chaser)
	check(chaser.ai_role == "press" and pressure.distance_to(game.ball.translation) < 3, "nearest defender pursues carrier")
	var covering = game.teams[0][1]
	game.tactics.target(game, covering, chaser)
	check(covering.ai_role == "cover", "other defender covers rather than joining chase")
	var support: Vector3 = game.tactics.target(game, receiver, cpu)
	check(receiver.ai_role == "support" and abs(support.x) >= 5, "support player occupies a separate lane")
	check(game.tactics.receiver(game, cpu) != null, "CPU finds available clear pass")
	game._handle_ball(cpu)
	check(game.ball_owner == null and game.ball.linear_velocity.x > 0 and game.ball.linear_velocity.z > 0, "CPU passes out of pressure toward teammate")
	spread()
	cpu.translation = Vector3(0, 1, 0)
	game.player.translation = Vector3(0, 1, -1)
	game.ball_owner = cpu
	game.ball.translation = Vector3(0, 0.18, -0.3)
	game.pass_ball()
	check(game.press_seconds > 0, "defensive pass button triggers press assistance")
	game.shoot()
	check(game.ball_owner == game.player and game.tackle_cooldown > 0, "defensive shoot button wins nearby ball with tackle")
	game.ball_owner = cpu
	game.tackle()
	check(game.ball_owner == cpu, "tackle cooldown prevents repeated instant steals")
	var controls = game.controls
	controls._press(Vector2(220, 610), 2)
	controls._press(Vector2(840, 640), 3)
	check(controls.sprinting and controls.movement.x > 0.4, "sprint and movement can be held together")
	var release := InputEventScreenTouch.new()
	release.index = 3
	release.pressed = false
	controls._input(release)
	check(not controls.sprinting and controls.movement.x > 0.4, "releasing sprint preserves joystick")
	controls.clear_touches()
	controls._press(Vector2(180, 610), 2)
	check(controls.movement == Vector2.ZERO, "thumb jitter inside deadzone does not move player")
	controls.clear_touches()
	spread()
	game.manual_control()
	game._update_assist(1.6, Vector2.ZERO)
	check(game.auto_play, "idle selected player enters auto play")
	game.player.translation = Vector3(0,1,-42)
	game.ball_owner = game.player
	game.ball.translation = Vector3(0,0.18,-42.7)
	game._handle_ball(game.player)
	check(game.ball_owner == null and game.ball.linear_velocity.z < -10, "idle selected player shoots toward goal")
	controls._press(Vector2(175,610),4)
	check(not game.auto_play, "touch immediately overrides automatic play")
	game._update_assist(2.0,Vector2.ZERO)
	check(not game.auto_play, "held neutral joystick retains manual control")
	controls.clear_touches()
	game._update_assist(1.6,Vector2.ZERO)
	check(game.auto_play, "release returns to automatic play")
	game._update_assist(0.01,Vector2.RIGHT)
	check(not game.auto_play, "keyboard movement overrides AI")
	spread()
	var keeper=game.teams[0][0]
	keeper.translation=Vector3(0,1,49)
	game.ball_owner=null
	game.ball.mode=RigidBody.MODE_RIGID
	game.ball.translation=Vector3(0,1.55,48.3)
	game.ball.linear_velocity=Vector3(0,0,16)
	game.keepers.update(game,0.016)
	check(game.ball_owner==keeper and game.keepers.holding(keeper), "reachable incoming shot is caught and held")
	game.keepers.update(game,1.3)
	check(game.ball_owner==null and game.ball.linear_velocity.z<0, "keeper distributes away from own goal after hold")
	game.keepers.reset()
	game.ball_owner=null
	game.ball.translation=Vector3(3,1,48.3)
	game.ball.linear_velocity=Vector3(0,0,16)
	game.keepers.update(game,0.016)
	check(game.ball_owner==null, "keeper cannot catch a remote shot")
	game.ball.translation=Vector3(0,1.55,48.3)
	game.ball.linear_velocity=Vector3(0,0,-16)
	game.keepers.update(game,0.016)
	check(game.ball_owner==null, "keeper ignores ball moving away from goal")
	game.ball.linear_velocity=Vector3(0,0,24)
	game.keepers.update(game,0.016)
	check(game.ball_owner==null and game.ball.linear_velocity.z<0, "fast reachable shot is parried back into play")
	var actions=load("res://scripts/football_actions.gd")
	var lead: Vector3=actions.pass_target(Vector3.ZERO,Vector3(0,1,-15),Vector3.RIGHT)
	check(lead.x>1 and lead.z<0, "pass leads a moving receiver")
	var still: Vector3=actions.pass_target(Vector3.ZERO,Vector3(0,1,-15),Vector3.ZERO)
	check(abs(still.x)<0.01, "stationary receiver is not led sideways")
	var shot: Vector3=actions.shot(Vector3(0,0.18,-40),-52.5,0.8)
	var arrival: float=12.5/-shot.z
	var height: float=0.18+shot.y*arrival-4.9*arrival*arrival
	check(shot.x>0 and height>0.1 and height<2.44, "aimed close shot reaches inside goal height")
	if failures == 0:
		print("AI_COMFORT_PASS")
	quit(failures)
