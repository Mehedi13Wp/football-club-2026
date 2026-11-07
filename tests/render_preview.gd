extends SceneTree
var frames := 0
func _init():
	get_root().add_child(load("res://scenes/main.tscn").instance())
func _idle(_delta):
	frames += 1
	if frames == 12:
		var image = get_root().get_texture().get_data()
		image.flip_y()
		image.save_png("res://Logs/mobile-preview.png")
		print("PREVIEW_SAVED")
		quit()

