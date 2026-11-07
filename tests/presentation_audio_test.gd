extends SceneTree
var game
var failures := 0
var frames := 0
func check(value: bool, title: String):
	if not value:
		failures += 1
		printerr("FAIL: " + title)
func _init():call_deferred("setup")
func setup():
	var club=get_root().get_node("Club")
	club.profile=club.defaults()
	club.active={}
	game = load("res://scenes/main.tscn").instance()
	get_root().add_child(game)
	game.skip_intro()
func _idle(_delta):
	frames += 1
	if frames == 3:
		run_checks()
func run_checks():
	game.match_audio.toggle_mute()
	check(game.match_audio.muted and game.match_audio.voice.volume_db < -70, "mute affects commentary")
	for name in game.match_audio.clips:
		check(game.match_audio.clips[name] != null and game.match_audio.clips[name].get_length() > 0, "valid speech clip " + name)
	game.paused = false
	game.kickoff = 0
	game.close_camera = true
	game._physics_process(0.01)
	var top: Vector2 = game.camera.unproject_position(game.player.translation + Vector3(0, 0.8, 0))
	var foot: Vector2 = game.camera.unproject_position(game.player.translation - Vector3.UP)
	check(top.distance_to(foot) > 25, "broadcast camera keeps player readable with pitch context")
	var ball_ground: Vector3 = game.ball.translation
	ball_ground.y = 0.18
	check(game.camera.unproject_position(ball_ground).distance_to(foot) > 10, "ball is distinguishable from selected player feet")
	var close_distance: float = game.camera.translation.distance_to(game.camera_focus)
	game.toggle_camera()
	var first_zoom: float=game.camera.translation.distance_to(game.camera_focus)
	for i in range(120):game.follow_live_camera(1.0/60.0)
	check(first_zoom<=close_distance*1.1 and game.camera.translation.distance_to(game.camera.focus)>close_distance*1.5, "tactical camera zooms out smoothly")
	game.match_audio.goal(0)
	check(game.match_audio.history.back() == "goal_blue", "goal triggers correct commentary")
	game.match_audio.cue("minute_one", 2)
	check(game.match_audio.history.back() == "goal_blue" and game.match_audio.pending.size() == 1, "clock cue does not interrupt goal call")
	game.match_audio._voice_finished()
	check(game.match_audio.history.back() == "minute_one", "queued clock cue follows goal")
	game.played_cues.clear()
	game.remaining = 120
	game.match_audio.voice.stop()
	game._clock_audio()
	check(game.played_cues.has("minute_one"), "one minute clock trigger")
	var count: int = game.match_audio.history.size()
	game._clock_audio()
	check(game.match_audio.history.size() == count, "minute trigger occurs once")
	game.paused = true
	game.remaining = 30
	game._clock_audio()
	check(not game.played_cues.has("thirty_left"), "paused clock emits no new commentary")
	game.paused = false
	game._notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
	check(game.match_audio.suspended and game.match_audio.crowd.stream_paused, "focus loss pauses all audio")
	game._notification(MainLoop.NOTIFICATION_WM_FOCUS_IN)
	check(not game.match_audio.suspended and not game.match_audio.crowd.stream_paused, "focus return resumes audio")
	game.score = [2, 1]
	game.finish_match()
	check(game.match_audio.history.back() == "full_time" and game.match_audio.pending[0].name == "win_blue", "full time announces correct result")
	game.restart_match()
	game.skip_intro()
	check(game.match_audio.history == ["kickoff"] and game.match_audio.pending.empty(), "restart discards stale commentary")
	if failures == 0:
		print("PRESENTATION_AUDIO_PASS: readable camera, clips, clock sync, priorities, mute, lifecycle, result")
	quit(failures)


