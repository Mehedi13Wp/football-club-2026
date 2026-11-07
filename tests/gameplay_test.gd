extends SceneTree
var game
var failures := 0
func check(condition: bool, title: String):
	if not condition:
		failures += 1
		printerr("FAIL: " + title)
func _init():
	game = load("res://scenes/main.tscn").instance()
	get_root().add_child(game)
	game.skip_intro()
	call_deferred("run_checks")
func ready_play():
	game.restart_match()
	game._apply_reset()
	game.kickoff = 0
	game.paused = false
func run_checks():
	check(game.teams[0].size() == 11 and game.teams[1].size() == 11, "eleven players per team")
	for side in range(2):
		var keepers := 0
		for actor in game.teams[side]:
			if actor.keeper:
				keepers += 1
		check(keepers == 1, "one goalkeeper per team")
	game.select_player(10)
	check(game.player.number == 11, "last outfield player is controllable")
	game.select_player(game.Config.STARTER)
	check(game.player.team == 0 and not game.player.keeper, "human controls blue outfield player")
	for team in game.teams:
		for actor in team:
			check(actor.visual.skeleton.get_bone_count() == 163, "rigged model on every player")
	var avatar = game.player.visual
	var thigh: int = avatar.skeleton.find_bone("upperleg01.L")
	avatar.animate(0, Vector3.ZERO)
	var idle_pose: Transform = avatar.skeleton.get_bone_pose(thigh)
	avatar.animate(0.1, Vector3(0, 0, 1))
	check(avatar.animation_state == "run" and avatar.skeleton.get_bone_pose(thigh) != idle_pose, "running animates skeleton")
	game.player.play_kick()
	avatar.animate(0.1, Vector3.ZERO)
	check(avatar.animation_state == "kick", "kick action animates rig")
	avatar.animate(0.5, Vector3.ZERO)
	check(avatar.animation_state == "idle", "kick returns to idle")
	check(game.scoring_team(Vector3(0, 0.4, -52.5), Vector3(0, 0.4, -53.5)) == 0, "user goal")
	check(game.scoring_team(Vector3(0, 0.4, 52.5), Vector3(0, 0.4, 53.5)) == 1, "CPU goal")
	check(game.scoring_team(Vector3(4, 0.4, -52.5), Vector3(4, 0.4, -53.5)) == -1, "wide shot")
	check(game.scoring_team(Vector3(0, 0.4, -52.5), Vector3(0, 0.4, -52.6)) == -1, "ball must fully cross line")
	check(game.scoring_team(Vector3(3.39, 2.17, -52.5), Vector3(3.39, 2.17, -52.7)) == 0, "legal shot close to post and bar")
	check(game.scoring_team(Vector3(0, 2.35, -52.5), Vector3(0, 2.35, -53.5)) == -1, "whole ball must pass below crossbar")
	check(game.scoring_team(Vector3(0, 3, 52.5), Vector3(0, 3, 53.5)) == -1, "high CPU shot")
	check(game.scoring_team(Vector3(0, 0.4, -53.5), Vector3(0, 0.4, -20)) == -1, "no repeated goal")
	ready_play()
	var selected_before: int = game.selected_index
	game.controls._press(Vector2(1160, 500), 1)
	check(game.selected_index != selected_before and game.player.team == 0 and not game.player.keeper, "touch switch keeps human on own outfield team")
	ready_play()
	var touch := InputEventScreenTouch.new()
	touch.index = 0
	touch.pressed = true
	touch.position = Vector2(220, 610)
	game.controls._input(touch)
	check(game.controls.movement.x > 0.4, "joystick movement")
	game.controls._press(Vector2(1160, 635), 1)
	game.controls._process(0.45)
	game.controls._release_action(1)
	check(game.ball_lock > 0 and game.ball.linear_velocity.z < -10, "shoot while holding movement")
	check(game.controls.movement.x > 0.4, "shoot retains movement touch")
	touch.pressed = false
	game.controls._input(touch)
	check(game.controls.movement == Vector2.ZERO, "release movement")
	ready_play()
	selected_before = game.selected_index
	game.controls._press(Vector2(990, 640), 1)
	check(game.selected_index == selected_before and game.pass_receiver != null and game.ball_lock > 0, "pass retains passer control until reception")
	check(game.ball.linear_velocity.length() > 8 and game.player.team == 0, "pass has velocity toward blue teammate")
	ready_play()
	game.ball.translation.x = 4
	game._tick_game(0.02)
	check(game.nearest_field(1).last_motion.length() > 0, "CPU chases ball")
	check(game.teams[0][1].last_motion.length() > 0, "blue teammates support formation")
	var attacker = game.teams[1][4]
	attacker.translation = Vector3(0, 1, 43.5)
	game.ball.translation = Vector3(0, 0.4, 44.5)
	game._handle_ball(attacker)
	check(game.ball.linear_velocity.z > 10, "CPU shoots at user goal")
	var blue_attacker = game.teams[0][1]
	blue_attacker.translation = Vector3(0, 1, -43.5)
	game._handle_ball(blue_attacker)
	check(game.ball.linear_velocity.z < -10, "blue AI shoots at CPU goal")
	game._handle_ball(game.teams[0][0])
	check(game.ball.linear_velocity.z < 0, "blue keeper clears away from own goal")
	game._handle_ball(game.teams[1][0])
	check(game.ball.linear_velocity.z > 0, "CPU keeper clears away from own goal")
	ready_play()
	game.previous_ball = Vector3(0, 0.4, -52.5)
	game.ball.translation = Vector3(0, 0.4, -53.5)
	game._tick_game(0.01)
	check(game.score == [1, 0] and game.replay.active, "user goal updates correct score")
	game._apply_reset()
	check(game.teams[1][0].translation == game.teams[1][0].home, "all players return to formation")
	game.kickoff = 0
	game.previous_ball = Vector3(0, 0.4, 52.5)
	game.ball.translation = Vector3(0, 0.4, 53.5)
	game._tick_game(0.01)
	check(game.score == [1, 1], "CPU goal updates correct score")
	game._apply_reset()
	game.kickoff = 0
	game.remaining = 0.001
	game._physics_process(0.02)
	check(game.finished and game.ball.mode == RigidBody.MODE_STATIC, "full time freezes ball")
	ready_play()
	check(game.score == [0, 0] and game.remaining == 180 and not game.finished, "restart clears both scores and timer")
	game.ball.linear_velocity = Vector3(1, 0, -4)
	game._notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
	check(game.paused and game.ball.mode == RigidBody.MODE_STATIC, "focus loss pauses match")
	game._notification(MainLoop.NOTIFICATION_WM_FOCUS_IN)
	check(not game.paused and game.ball.mode == RigidBody.MODE_RIGID and game.ball.linear_velocity.z == -4, "focus return resumes ball")
	ready_play()
	game.ball.translation=game.player.translation+Vector3(0,-0.88,-2)
	game.shoot()
	check(game.buffered_action=="shoot","early near-ball shot buffers input")
	game.ball.translation=game.player.translation+Vector3(0,-0.88,-0.8)
	game._physics_process(0.02)
	check(game.ball_lock>0 and game.buffered_action=="","buffered shot executes on first touch")
	ready_play()
	game.ball.translation=game.player.translation+Vector3(0,-0.88,3)
	game.shoot()
	game._physics_process(0.3)
	check(game.buffered_action=="" and game.ball_lock==0,"expired action cannot fire later")
	ready_play()
	game.player.translation=Vector3(-30,1,0)
	game.player.velocity=Vector3.ZERO
	var start: Vector3=game.player.translation
	for _step in range(90):game.player.run(Vector3(0,0,1),game.Config.NORMAL_SPEED,1.0/60.0)
	var walking: float=game.player.translation.distance_to(start)
	check(game.player.actual_speed<=game.Config.NORMAL_SPEED+0.01,"normal pace remains capped")
	game.player.translation=start
	game.player.velocity=Vector3.ZERO
	for _step in range(90):game.player.run(Vector3(0,0,1),game.Config.SPRINT_SPEED,1.0/60.0)
	check(walking>0 and game.player.translation.distance_to(start)>walking*1.25,"sprint increases sustained player displacement")
	game.player.run(Vector3.ZERO,game.Config.NORMAL_SPEED,1.0/60.0)
	check(game.player.actual_speed<game.Config.SPRINT_SPEED,"release starts braking")
	for _step in range(30):game.player.run(Vector3.ZERO,game.Config.NORMAL_SPEED,1.0/60.0)
	check(game.player.actual_speed<0.01,"release brakes to rest without drifting")
	game.controls.clear_touches()
	if failures == 0:
		print("ELEVEN_V_ELEVEN_CHECKS_PASS: teams, keepers, AI, controls, passing, scoring, timer, lifecycle")
	quit(failures)




