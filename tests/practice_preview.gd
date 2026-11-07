extends SceneTree
var frames := 0
func _init():
	get_root().add_child(load("res://scenes/player_practice.tscn").instance())
func _idle(_delta):
	frames += 1
	if frames == 5:
		var picture=get_root().get_texture().get_data()
		picture.flip_y()
		picture.save_png("res://Logs/player-lab.png")
		print("PLAYER_LAB_PREVIEW_SAVED")
		quit()
