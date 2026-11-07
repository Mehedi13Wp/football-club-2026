extends SceneTree
var game
var frames := 0
func _init():
	Engine.target_fps = 60
	game = load("res://scenes/main.tscn").instance()
	get_root().add_child(game)
	game.skip_intro()
func _idle(_delta):
	game.paused = false
	frames += 1
	if frames >= 180:
		var moved := false
		for actor in game.teams[1]:
			if actor.translation.distance_to(actor.home) > 1:
				moved = true
		for team in game.teams:
			for actor in team:
				if abs(actor.translation.x) > 33.31 or abs(actor.translation.z) > 51.81:
					printerr("FAIL: player escaped field")
					quit(1)
					return
		if not moved or game.remaining >= game.MATCH_SECONDS:
			printerr("FAIL: live match/AI did not advance")
			quit(1)
		else:
			print("LIVE_MATCH_PASS: 22 actors in bounds; CPU moved; match timer advanced")
			quit(0)
