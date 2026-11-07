extends SceneTree
var frames := 0
var visual
func _init():
	var world := Spatial.new()
	get_root().add_child(world)
	visual = load("res://scripts/player_visual.gd").new()
	world.add_child(visual)
	visual.translation.y = 1
	visual.setup(Color(0.1, 0.5, 1))
	visual.locomotion = load("res://scripts/authored_locomotion.gd").new()
	var light := DirectionalLight.new()
	world.add_child(light)
	light.rotation_degrees = Vector3(-40, -30, 0)
	var camera := Camera.new()
	world.add_child(camera)
	camera.translation = Vector3(1.8, 1.25, 2.5)
	camera.look_at(Vector3(0, 0.9, 0), Vector3.UP)
	camera.current = true
func _idle(delta):
	frames += 1
	visual.animate(delta, Vector3(0, 0, 1))
	if frames == 10:
		var image = get_root().get_texture().get_data()
		image.flip_y()
		print("Image save ", image.save_png("res://Logs/free-locomotion.png"))
		quit()
