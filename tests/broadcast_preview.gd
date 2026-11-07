extends SceneTree
var game
var frames := 0
func _init():
	game = load("res://scenes/main.tscn").instance()
	get_root().add_child(game)
	game.skip_intro()
func _idle(_delta):
	frames += 1
	game.paused = true
	if frames == 2 or frames == 4:
		var side := -1 if frames == 2 else 1
		game.player.translation = Vector3(-2, 1, side * 43)
		game.ball.translation = Vector3(-2, 0.15, side * 44)
		game.camera.initialized = false
		game.camera.follow(0.1, game.player.translation, game.ball.translation, false)
	if frames == 3 or frames == 5:
		var picture = get_root().get_texture().get_data()
		picture.flip_y()
		picture.save_png("res://Logs/broadcast-%s.png" % ("north" if frames == 3 else "south"))
	if frames == 5:
		print("BROADCAST_PREVIEW_SAVED")
		quit()
