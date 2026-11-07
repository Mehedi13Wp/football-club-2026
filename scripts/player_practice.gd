extends Spatial
const Config = preload("res://scripts/match_config.gd")
const Actions = preload("res://scripts/football_actions.gd")
var practice_time := 0.0
var paused := false
var finished := false
var teams := [[],[]]
var ball_owner = null
var possession_state := "free"
var player
var ball: RigidBody
var camera
var controls
var release_seconds := 0.0
var saved_velocity := Vector3.ZERO
var saved_mode := RigidBody.MODE_RIGID
var status: Label
func _ready():
	var stadium = load("res://scripts/stadium_environment.gd").new()
	add_child(stadium)
	player = load("res://scripts/footballer.gd").new()
	add_child(player)
	player.setup(0,10,Vector3(0,1,-40),false)
	player.selected(true)
	player.visual.locomotion = load("res://scripts/football_gait.gd").new()
	player.visual.rotation.y = PI
	teams[0].append(player)
	ball = RigidBody.new()
	ball.mass = 0.43
	ball.linear_damp = 0.12
	var surface := PhysicsMaterial.new()
	surface.friction = 0.12
	surface.bounce = 0.2
	ball.physics_material_override = surface
	add_child(ball)
	var sphere := SphereMesh.new()
	sphere.radius = Config.BALL_RADIUS
	sphere.height = Config.BALL_RADIUS * 2
	var visual := MeshInstance.new()
	visual.mesh = sphere
	var material := SpatialMaterial.new()
	material.albedo_color = Color.white
	visual.material_override = material
	ball.add_child(visual)
	var collision := CollisionShape.new()
	var shape := SphereShape.new()
	shape.radius = Config.BALL_RADIUS
	collision.shape = shape
	ball.add_child(collision)
	reset_ball()
	camera = load("res://scripts/broadcast_camera.gd").new()
	add_child(camera)
	camera.current = true
	camera.follow(0.1,player.translation,ball.translation,false)
	var layer := CanvasLayer.new()
	add_child(layer)
	controls = load("res://scripts/touch_controls.gd").new()
	layer.add_child(controls)
	controls.match_game = self
	controls.connect("shoot_requested",self,"shoot")
	controls.connect("charged_shot_requested",self,"shoot")
	controls.connect("pass_requested",self,"pass_ball")
	controls.connect("switch_requested",self,"reset_ball")
	status = Label.new()
	status.rect_position = Vector2(28,20)
	var font := DynamicFont.new()
	font.font_data = load("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
	font.size = 26
	status.add_font_override("font",font)
	status.text = "PLAYER LAB | Free locomotion study | SWITCH resets ball"
	layer.add_child(status)
	var back := Button.new()
	back.text = "HOME"
	back.rect_position = Vector2(1090,20)
	back.rect_size = Vector2(160,45)
	back.connect("pressed",self,"back_to_match")
	layer.add_child(back)
	_build_goal()
func _physics_process(delta):
	if paused:
		return
	practice_time += delta
	var stick: Vector2 = controls.movement + Vector2(Input.get_action_strength("ui_right")-Input.get_action_strength("ui_left"),Input.get_action_strength("ui_down")-Input.get_action_strength("ui_up"))
	player.visual.locomotion.sprint_requested = controls.sprinting
	player.run(camera.input_direction(stick.limit_length(1)),Config.SPRINT_SPEED if controls.sprinting else Config.NORMAL_SPEED,delta)
	release_seconds = max(0,release_seconds-delta)
	if release_seconds <= 0 and Vector2(player.translation.x-ball.translation.x,player.translation.z-ball.translation.z).length()<1.5 and ball.translation.y<1:
		ball_owner = player
	if ball_owner != null:
		ball.mode = RigidBody.MODE_KINEMATIC
		ball.translation = Actions.dribble_position(player.translation,player.facing,player.last_motion,practice_time)
		ball.translation.y = Config.BALL_RADIUS
		possession_state = "controlled"
	camera.follow(delta,player.translation,ball.translation,false)
	if abs(ball.translation.x)>35 or abs(ball.translation.z)>56 or ball.translation.y < -3:
		reset_ball()
func reset_ball():
	if not is_instance_valid(ball):
		return
	ball_owner = player
	ball.mode = RigidBody.MODE_KINEMATIC
	ball.translation = Actions.dribble_position(player.translation,player.facing,player.last_motion,practice_time)
	ball.translation.y = Config.BALL_RADIUS
	release_seconds = 0
func kick(speed: float):
	if ball_owner != player:
		return
	ball_owner = null
	possession_state = "released"
	ball.mode = RigidBody.MODE_RIGID
	var direction := Vector3(0,0,-52.5)-ball.translation
	direction.y = 0
	ball.translation = player.translation + direction.normalized()*0.95
	ball.translation.y = Config.BALL_RADIUS + 0.04
	ball.linear_velocity = Actions.shot(ball.translation,-52.5,0.0,clamp((speed-22.0)/12.0,0,1))
	player.play_kick()
	release_seconds = 0.7
func shoot(power := 0.5):
	kick(lerp(22.0,34.0,clamp(power,0,1)))
func pass_ball():
	if ball_owner != player:
		return
	var direction: Vector3 = player.facing
	if controls.movement.length() > 0.2:
		direction = camera.input_direction(controls.movement)
	ball_owner = null
	possession_state = "released"
	ball.mode = RigidBody.MODE_RIGID
	ball.translation = player.translation + direction.normalized()*0.95
	ball.translation.y = Config.BALL_RADIUS + 0.04
	ball.linear_velocity = direction.normalized()*11 + Vector3.UP*0.25
	player.play_kick()
	release_seconds = 0.7
func _build_goal():
	var mesh := ImmediateGeometry.new()
	var material := SpatialMaterial.new()
	material.albedo_color = Color.white
	material.flags_unshaded = true
	mesh.material_override = material
	add_child(mesh)
	mesh.begin(Mesh.PRIMITIVE_LINES)
	for i in range(31):
		var x := -3.66+i*7.32/30.0
		mesh.add_vertex(Vector3(x,0,-54.5));mesh.add_vertex(Vector3(x,2.44,-54.5))
		mesh.add_vertex(Vector3(x,2.44,-54.5));mesh.add_vertex(Vector3(x,2.44,-52.5))
	for i in range(11):
		var y := i*0.244
		mesh.add_vertex(Vector3(-3.66,y,-54.5));mesh.add_vertex(Vector3(3.66,y,-54.5))
	mesh.end()
	var builder = get_child(0)
	for x in [-3.66,3.66]:
		builder.box(Vector3(x,1.22,-52.5),Vector3(0.12,2.44,0.12),Color.white)
	builder.box(Vector3(0,2.44,-52.5),Vector3(7.32,0.12,0.12),Color.white)

func back_to_match():
	get_tree().change_scene("res://scenes/home.tscn")

func _notification(what):
	if not is_instance_valid(ball) or not is_instance_valid(controls):
		return
	if what==MainLoop.NOTIFICATION_WM_FOCUS_OUT and not paused:
		paused=true
		controls.clear_touches()
		saved_velocity=ball.linear_velocity
		saved_mode=ball.mode
		ball.mode=RigidBody.MODE_STATIC
	elif what==MainLoop.NOTIFICATION_WM_FOCUS_IN and paused:
		paused=false
		ball.mode=saved_mode
		ball.linear_velocity=saved_velocity
