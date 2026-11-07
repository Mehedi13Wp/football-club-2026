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
func run_checks():
	game.paused = true
	var nets := 0
	for child in game.get_children():
		if child is ImmediateGeometry and str(child.name).begins_with("GoalNet"):
			nets += 1
	check(nets == 2, "net geometry at both ends")
	for side in [-1, 1]:
		for wing in [-20, 0, 20]:
			var actor := Vector3(wing, 1, side * 43)
			game.camera.initialized = false
			game.camera.follow(0.1, actor, actor - Vector3(0, 0.88, side), false)
			for post in [-3.66, 3.66]:
				for y in [0.15, 2.44]:
					var point := Vector3(post, y, side * 52.5)
					var screen: Vector2 = game.camera.unproject_position(point)
					check(not game.camera.is_position_behind(point) and Rect2(25, 90, 1230, 450).has_point(screen), "goal mouth framed for either end and wing: " + str(screen))
			var screen_actor: Vector2 = game.camera.unproject_position(actor)
			var right: Vector3 = game.camera.input_direction(Vector2.RIGHT)
			check(game.camera.unproject_position(actor + right).x > screen_actor.x, "right input moves screen right")
			var up: Vector3 = game.camera.input_direction(Vector2.UP)
			check(game.camera.unproject_position(actor + up).y < screen_actor.y, "up input moves screen up")
	# Real touch events must use the same canvas coordinates as the drawn pad.
	var controls = game.controls
	controls.rect_scale = Vector2(1.5, 1.5)
	var touch := InputEventScreenTouch.new()
	touch.index = 7
	touch.pressed = true
	touch.position = Vector2(220, 610) * 1.5
	controls._input(touch)
	check(controls.movement.x > 0.4, "scaled UI touch reaches drawn joystick")
	touch.pressed = false
	controls._input(touch)
	check(controls.movement == Vector2.ZERO, "release clears scaled touch")
	controls.rect_scale = Vector2.ONE
	touch.index = 8
	touch.pressed = true
	touch.position = Vector2(390, 490)
	controls._input(touch)
	var drag := InputEventScreenDrag.new()
	drag.index = 8
	drag.position = Vector2(450, 490)
	controls._input(drag)
	check(controls.movement.x > 0.5 and abs(controls.movement.y) < 0.01, "floating thumb origin moves in intended direction")
	var second := InputEventScreenTouch.new()
	second.index = 9
	second.pressed = false
	controls._input(second)
	check(controls.movement.x > 0.5, "other finger release preserves movement")
	touch.pressed = false
	controls._input(touch)
	check(controls.finger == -1 and controls.movement == Vector2.ZERO, "controlling finger release stops movement")
	check(game.player.selection_arrow.visible, "controlled player has overhead marker")
	game._apply_reset()
	game.ball_lock = 0
	for team in game.teams:
		for actor in team:
			actor.translation = Vector3(9, 1, 10)
	var owner = game.teams[0][4]
	var rival = game.teams[1][4]
	owner.translation = Vector3(0, 1, 0)
	owner.last_motion = Vector3.ZERO
	game.ball.translation = Vector3(0, 0.18, -0.8)
	game._update_possession(0.02)
	check(game.ball_owner == owner and game.possession_state == "controlled", "first touch acquires stable possession")
	for step in range(30):
		owner.translation += Vector3(0.04, 0, -0.06)
		owner.facing = Vector3(0.55, 0, -0.83).normalized()
		game._update_possession(1.0 / 60.0)
		check(game.ball_owner == owner and game._flat_distance(owner.translation, game.ball.translation) < 0.85, "ball remains at feet across sustained dribbling")
	check(game.ball.mode == RigidBody.MODE_KINEMATIC, "controlled ball does not roll away")
	owner.facing = Vector3(0, 0, 1)
	game._update_possession(0.02)
	check(game.ball.translation.z > owner.translation.z, "ball follows direction changes")
	owner.translation = Vector3(0, 1, 0)
	owner.facing = Vector3(0, 0, -1)
	game._handle_ball(owner)
	rival.decision_cooldown = 1.0 # Isolate the challenge from the subsequent CPU pass decision.
	rival.translation = Vector3(0, 1, -1.3)
	game._update_possession(0.1)
	check(game.ball_owner == owner and game.possession_state == "contested", "nearer opponent cannot instantly flip owner")
	game._update_possession(0.21)
	check(game.ball_owner == rival, "sustained challenge transfers possession")
	game._kick(owner, Vector3(0, 1, -12))
	game._update_possession(0.01)
	check(game.ball_owner == null and game.possession_state == "released" and game.ball.mode == RigidBody.MODE_RIGID and game.ball.linear_velocity.z < -10, "kick releases ball into free physics with reacquisition cooldown")
	game._apply_reset()
	check(game.ball_owner == null and game.possession_state == "free", "kickoff clears stale possession")
	game.ball_lock = 0
	for team in game.teams:
		for actor in team:
			actor.translation = Vector3(9, 1, 10)
	var receiver = game.teams[0][2]
	receiver.translation = Vector3(0, 1, 0)
	game.ball.translation = Vector3(0, 0.18, -0.5)
	game._update_possession(0.02)
	check(game.ball_owner == receiver and game.player == receiver, "human controls own outfield ball winner automatically")
	if failures == 0:
		print("BROADCAST_POSSESSION_PASS")
	quit(failures)
