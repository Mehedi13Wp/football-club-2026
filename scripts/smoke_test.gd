extends SceneTree
var frames := 0
func _init():
	var scene = load("res://scenes/main.tscn")
	if scene == null:
		quit(1)
		return
	get_root().add_child(scene.instance())
func _idle(_delta):
	frames += 1
	if frames > 30:
		print("FRESH_PROJECT_SMOKE_PASS")
		quit(0)
