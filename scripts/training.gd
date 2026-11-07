extends Spatial
const Config = preload("res://scripts/match_config.gd")
const MATCH_SECONDS := 180.0
const Actor = preload("res://scripts/footballer.gd")
var restarts = preload("res://scripts/match_restarts.gd").new()
var ball_touch_revision := 0
var last_touch_team := 0
var buffered_power := 0.5
var club_context := false
var result_panel: Panel
var ai_speed_scale := 1.0
var teams := [[], []]
var selected_index := Config.STARTER
var player: KinematicBody
var camera: Camera
var ball: RigidBody
var controls: Control
var intro: Reference
var replay: Reference
var broadcast: Control
var replay_skip: Button
var match_menu := []
var hud: Label
var message: Label
var score := [0, 0]
var remaining := MATCH_SECONDS
var finished := false
var paused := false
const Actions = preload("res://scripts/football_actions.gd")
var keepers: Reference
var match_time := 0.0
var tactics: Reference
var press_seconds := 0.0
var tackle_cooldown := 0.0
var ball_lock := 0.0
const IDLE_ASSIST_DELAY := 1.5
var idle_seconds := 0.0
var auto_play := false
var input_revision := 0
var pass_receiver = null
var buffered_action := ""
var action_seconds := 0.0
var ball_owner = null
var possession_state := "free"
var challenge_time := 0.0
var challenger = null
var reset_pending := false
var kickoff := 0.8
var previous_ball := Vector3.ZERO
var resume_velocity := Vector3.ZERO
var resume_spin := Vector3.ZERO
var resume_ball_mode := RigidBody.MODE_RIGID
var camera_focus := Vector3.ZERO
var close_camera := true
var match_audio: Node
var played_cues := {}
var control_status: Label
var commentary_caption: Label
var sound_button: Button
var presentation_tick := 0
var perf_seconds := 0.0
var perf_logged := false
var leave_dialog: ConfirmationDialog
var leaving_match := false
var previous_auto_quit := true
var previous_back_quit := true
var quit_policy_set := false

func _ready():
	previous_auto_quit=get_tree().is_auto_accept_quit()
	previous_back_quit=get_tree().is_quit_on_go_back()
	get_tree().set_auto_accept_quit(false)
	get_tree().set_quit_on_go_back(false)
	quit_policy_set=true
	club_context = not Club.active.empty()
	if club_context:ai_speed_scale=[0.84,1.0,1.08][Club.profile.difficulty]
	tactics = load("res://scripts/team_tactics.gd").new()
	keepers = load("res://scripts/goalkeeper_ai.gd").new()
	replay = load("res://scripts/goal_replay.gd").new()
	intro = load("res://scripts/match_intro.gd").new()
	_box("Pitch", Vector3(0, -0.15, 0), Vector3(68, 0.3, 105), Color(0.08, 0.36, 0.16))
	_box("Halfway", Vector3(0, 0.02, 0), Vector3(68, 0.02, 0.08), Color.white, false)
	for x in [-34, 34]:
		_box("Touchline", Vector3(x, 0.02, 0), Vector3(0.08, 0.02, 105), Color.white, false)
	for z in [-52.5, 52.5]:
		_box("Goal line", Vector3(0, 0.02, z), Vector3(68, 0.02, 0.08), Color.white, false)
		for x in [-3.66, 3.66]:
			_box("Post", Vector3(x, 1.22, z), Vector3(0.12, 2.44, 0.12), Color.white)
		_box("Crossbar", Vector3(0, 2.44, z), Vector3(7.32, 0.12, 0.12), Color.white)
		_build_goal_net(z)
	var formation = Config.FORMATION
	for side in range(2):
		for index in range(Config.TEAM_SIZE):
			var actor = Actor.new()
			add_child(actor)
			var home: Vector3 = formation[index]
			if side == 1:
				home = Vector3(-home.x, 1, -home.z)
			actor.setup(side, index + 1, home, index == 0)
			teams[side].append(actor)
	select_player(Config.STARTER)
	ball = load("res://scripts/match_ball.gd").new()
	ball.mass = 0.43
	ball.contacts_reported = 8
	ball.continuous_cd = true
	ball.collision_layer = 2
	ball.collision_mask = 1
	ball.linear_damp = 0.12
	var ball_surface := PhysicsMaterial.new()
	ball_surface.friction = 0.12
	ball_surface.bounce = 0.2
	ball.physics_material_override = ball_surface
	add_child(ball)
	ball.translation = Vector3(0, Config.BALL_RADIUS, 1.0)
	var visual := MeshInstance.new()
	var sphere := SphereMesh.new()
	sphere.radius = Config.BALL_RADIUS
	sphere.height = Config.BALL_RADIUS * 2
	visual.mesh = sphere
	var ball_material := ShaderMaterial.new()
	var ball_shader := Shader.new()
	ball_shader.code = "shader_type spatial; void fragment(){vec2 p=fract(UV*vec2(6.0,3.0))-vec2(0.5);p.x*=1.25;float a=atan(p.x,p.y)+3.14159;float r=6.28318/5.0;float d=cos(floor(0.5+a/r)*r-a)*length(p);ALBEDO=mix(vec3(0.025),vec3(0.94),smoothstep(0.2,0.22,d));ROUGHNESS=0.7;}"
	ball_material.shader = ball_shader
	visual.material_override = ball_material
	ball.add_child(visual)
	var collision := CollisionShape.new()
	var shape := SphereShape.new()
	shape.radius = Config.BALL_RADIUS
	collision.shape = shape
	ball.add_child(collision)
	camera = load("res://scripts/broadcast_camera.gd").new()
	add_child(camera)
	camera.current = true
	camera.fov = 42
	var light := DirectionalLight.new()
	add_child(light)
	light.rotation_degrees = Vector3(-55, -25, 0)
	light.light_energy = 1.20
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.12,0.17,0.23)
	environment.ambient_light_color = Color(0.90,0.94,1)
	environment.ambient_light_energy = 0.78
	world.environment = environment
	add_child(world)
	_build_ui()
	previous_ball = ball.translation
	OS.keep_screen_on = true
	_build_stadium()
	match_audio = load("res://scripts/match_audio.gd").new()
	add_child(match_audio)
	match_audio.restart(false)
	intro.start(self)
	if club_context:
		if not Club.profile.sound:match_audio.toggle_mute()
		sound_button.text="SOUND: OFF" if match_audio.muted else "SOUND: ON"
		message.text=Club.profile.name+" vs "+Club.name_for(int(Club.active.opponent))+" | Attack RIGHT"

func _build_ui():
	var layer := CanvasLayer.new()
	add_child(layer)
	controls = load("res://scripts/touch_controls.gd").new()
	layer.add_child(controls)
	controls.connect("shoot_requested", self, "shoot")
	controls.connect("charged_shot_requested", self, "shoot")
	controls.connect("pass_requested", self, "pass_ball")
	controls.connect("switch_requested", self, "switch_player")
	controls.match_game = self
	hud = Label.new()
	hud.rect_position = Vector2(28, 20)
	hud.add_font_override("font", _font(26))
	layer.add_child(hud)
	hud.visible = false
	broadcast = load("res://scripts/broadcast_hud.gd").new()
	broadcast.game = self
	layer.add_child(broadcast)
	replay_skip = Button.new()
	replay_skip.text = "SKIP REPLAY  >"
	replay_skip.rect_position = Vector2(1050,645)
	replay_skip.rect_size = Vector2(190,52)
	replay_skip.focus_mode = Control.FOCUS_NONE
	replay_skip.connect("pressed",self,"skip_replay")
	layer.add_child(replay_skip)
	replay_skip.visible = false
	message = Label.new()
	message.rect_position = Vector2(28, 90)
	message.add_font_override("font", _font(18))
	message.text = "BLUE: YOUR TEAM | BLACK: CPU | Attack the RIGHT goal"
	layer.add_child(message)
	control_status = Label.new()
	control_status.rect_position = Vector2(330, 645)
	control_status.add_font_override("font", _font(18))
	layer.add_child(control_status)
	var restart := Button.new()
	restart.text = "RESTART"
	restart.focus_mode = Control.FOCUS_NONE
	restart.rect_position = Vector2(1110, 20)
	restart.rect_size = Vector2(140, 50)
	restart.connect("pressed", self, "restart_match")
	layer.add_child(restart)
	var zoom := Button.new()
	zoom.text = "CAMERA"
	zoom.focus_mode = Control.FOCUS_NONE
	zoom.rect_position = Vector2(930, 20)
	zoom.rect_size = Vector2(150, 50)
	zoom.connect("pressed", self, "toggle_camera")
	layer.add_child(zoom)
	var sound := Button.new()
	sound.text = "SOUND: ON"
	sound_button = sound
	sound.focus_mode = Control.FOCUS_NONE
	sound.rect_position = Vector2(930, 80)
	sound.rect_size = Vector2(150, 38)
	sound.connect("pressed", self, "toggle_sound")
	layer.add_child(sound)
	commentary_caption = Label.new()
	commentary_caption.rect_position = Vector2(330, 683)
	commentary_caption.rect_size = Vector2(420, 32)
	commentary_caption.align = Label.ALIGN_CENTER
	commentary_caption.autowrap = true
	commentary_caption.add_font_override("font", _font(18))
	layer.add_child(commentary_caption)
	var lab_button := Button.new()
	lab_button.text = "PLAYER LAB"
	lab_button.rect_position = Vector2(160,125)
	lab_button.rect_size = Vector2(150,35)
	lab_button.focus_mode = Control.FOCUS_NONE
	lab_button.connect("pressed",self,"open_player_lab")
	layer.add_child(lab_button)
	var credits := AcceptDialog.new()
	credits.window_title = "Credits"
	credits.dialog_text = "Adult base: Innerscene / MakeHuman (CC0)\nCrowd recordings: Gregor Quendel, CC BY 4.0\nopengameart.org/content/free-crowd-cheering-sounds\ncreativecommons.org/licenses/by/4.0/\nCrowd clips renamed and mixed for this game.\nFont: Barlow Condensed (SIL OFL).\nGoal call: Aimee Smith / WinterWalrus (CC BY 4.0)\nopengameart.org/content/announcer-voice-pack-sports-female\nOther English lines: original synthetic preview narration.\nMenu music: Energetic Electro Tune / TinyWorlds (CC0)\nopengameart.org/content/energetic-electro-tune"
	layer.add_child(credits)
	var credit_button := Button.new()
	credit_button.text = "CREDITS"
	credit_button.focus_mode = Control.FOCUS_NONE
	credit_button.rect_position = Vector2(28, 125)
	credit_button.rect_size = Vector2(110, 35)
	credit_button.connect("pressed", credits, "popup_centered", [Vector2(650, 350)])
	layer.add_child(credit_button)
	var home_button:=Button.new()
	home_button.text="HOME"
	home_button.rect_position=Vector2(330,125)
	home_button.rect_size=Vector2(120,35)
	home_button.focus_mode=Control.FOCUS_NONE
	layer.add_child(home_button)
	leave_dialog=ConfirmationDialog.new()
	leave_dialog.window_title="Leave Match"
	leave_dialog.get_ok().text="LEAVE MATCH"
	leave_dialog.get_cancel().text="KEEP PLAYING"
	leave_dialog.connect("confirmed",self,"confirm_leave_match")
	layer.add_child(leave_dialog)
	home_button.connect("pressed",self,"show_home_prompt")
	leave_dialog.connect("popup_hide",self,"close_home_prompt")
	result_panel=Panel.new()
	result_panel.rect_position=Vector2(330,240)
	result_panel.rect_size=Vector2(620,200)
	layer.add_child(result_panel)
	var result_title:=Label.new()
	result_title.text="FULL TIME"
	result_title.rect_position=Vector2(35,20)
	result_title.add_font_override("font",_font(34))
	result_panel.add_child(result_title)
	var continue_button:=Button.new()
	continue_button.text="CONTINUE TO RESULT"
	continue_button.rect_position=Vector2(35,95)
	continue_button.rect_size=Vector2(550,70)
	continue_button.add_font_override("font",_font(26))
	continue_button.connect("pressed",self,"return_home")
	result_panel.add_child(continue_button)
	result_panel.visible=false
	match_menu = [restart,zoom,sound,lab_button,credit_button,home_button]
	_update_hud()

func _box(title: String, position: Vector3, size: Vector3, color: Color, solid := true):
	var body := StaticBody.new()
	body.name = title
	add_child(body)
	body.translation = position
	var mesh := MeshInstance.new()
	var cube := CubeMesh.new()
	cube.size = size
	mesh.mesh = cube
	var material := SpatialMaterial.new()
	material.albedo_color = color
	mesh.material_override = material
	# Ground paint is filtered in the pitch shader; retain body/physics setup.
	if title in ["Halfway","Touchline","Goal line","Penalty box"]:mesh.visible=false
	body.add_child(mesh)
	if solid:
		var collision := CollisionShape.new()
		var shape := BoxShape.new()
		shape.extents = size / 2
		collision.shape = shape
		body.add_child(collision)

func select_player(index: int):
	selected_index = int(clamp(index, 1, Config.TEAM_SIZE - 1))
	for i in range(Config.TEAM_SIZE):
		teams[0][i].selected(i == selected_index)
	player = teams[0][selected_index]

func manual_control():
	if is_instance_valid(controls):
		input_revision = controls.activity_revision
	idle_seconds = 0
	auto_play = false

func _update_assist(delta: float, movement: Vector2):
	if controls.activity_revision != input_revision or movement.length() > 0.05 or controls.finger != -1 or not controls.action_fingers.empty():
		manual_control()
		input_revision = controls.activity_revision
	else:
		idle_seconds += delta
		auto_play = idle_seconds >= IDLE_ASSIST_DELAY

func switch_player():
	manual_control()
	if finished or paused or replay.active or intro.active or restarts.active:
		return
	var best := -1
	var distance := INF
	for i in range(1, Config.TEAM_SIZE):
		if i == selected_index:
			continue
		var d: float = teams[0][i].translation.distance_squared_to(ball.translation)
		if d < distance:
			distance = d
			best = i
	if best != -1:
		select_player(best)

func _unhandled_key_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.scancode == KEY_ESCAPE:
			show_home_prompt()
			get_tree().set_input_as_handled()
			return
		if event.scancode == KEY_TAB:
			switch_player()
		elif event.scancode == KEY_X:
			pass_ball()
		elif event.scancode == KEY_SPACE:
			shoot()

func _physics_process(delta):
	if is_instance_valid(intro) and intro.active:
		ball.mode=RigidBody.MODE_STATIC
		_update_hud()
		return
	if is_instance_valid(replay) and replay.active:
		ball.mode = RigidBody.MODE_STATIC
		_update_hud()
		return
	if restarts.active:
		if not paused:restarts.step(self,delta)
		_update_hud()
		follow_live_camera(delta)
		return
	if not paused:
		action_seconds = max(0,action_seconds-delta)
		if action_seconds <= 0:
			buffered_action = ""
	if reset_pending:
		_apply_reset()
	if not finished and not paused:
		if kickoff > 0:
			kickoff = max(0, kickoff - delta)
		else:
			remaining = max(0, remaining - delta)
			if remaining <= 0:
				finish_match()
			else:
				_tick_game(delta)
	_update_hud()
	_clock_audio()
	follow_live_camera(delta)
	camera_focus = camera.focus

func nearest_field(side: int):
	var best = teams[side][1]
	for i in range(2, Config.TEAM_SIZE):
		if teams[side][i].translation.distance_squared_to(ball.translation) < best.translation.distance_squared_to(ball.translation):
			best = teams[side][i]
	return best

func _tick_game(delta):
	if replay.active:
		return
	if ball.touch_revision!=ball_touch_revision:
		ball_touch_revision=ball.touch_revision
		last_touch_team=ball.touch_team
	if _check_out():return
	restarts.tick_live(delta)
	match_time += delta
	ball_lock = max(0, ball_lock - delta)
	var keyboard := Vector2(Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"), Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up"))
	var movement: Vector2 = (keyboard + controls.movement).limit_length(1)
	press_seconds = max(0, press_seconds - delta)
	tackle_cooldown = max(0, tackle_cooldown - delta)
	var user_direction: Vector3 = camera.input_direction(movement)
	if press_seconds > 0 and ball_owner != null and ball_owner.team == 1 and movement.length() < 0.2:
		user_direction = (ball.translation - player.translation) * Vector3(1, 0, 1)
		user_direction = user_direction.limit_length(1)
	_update_assist(delta, movement)
	if not auto_play:
		player.run(user_direction, Config.SPRINT_SPEED if controls.sprinting else Config.NORMAL_SPEED,delta)
	for side in range(2):
		var chaser = tactics.choose_chaser(self,side)
		for actor in teams[side]:
			if actor == player and not auto_play:
				continue
			actor.decision_cooldown = max(0, actor.decision_cooldown - delta)
			var target: Vector3 = tactics.target(self, actor, chaser)
			if actor.keeper:
				target = keepers.target(self,actor,target)
			actor.run(tactics.steer(self, actor, target), Config.AI_SPEED*(ai_speed_scale if actor.team==1 else 1.0) if not actor.keeper else keepers.speed(self,actor),delta)
	keepers.update(self,delta)
	_update_possession(delta)
	if action_seconds > 0 and _can_kick():
		var action := buffered_action
		buffered_action = ""
		action_seconds = 0
		if action == "shoot":
			shoot(buffered_power)
		elif action == "pass":
			pass_ball()
	elif action_seconds <= 0:
		buffered_action = ""
	replay.record(self,delta)
	var current := ball.translation
	var scorer := scoring_team(previous_ball, current)
	if scorer >= 0:
		score[scorer] += 1
		match_audio.goal(scorer)
		message.text = "YOUR TEAM SCORES!" if scorer == 0 else "CPU SCORES! Win it back!"
		replay.begin(self,scorer)
	elif _check_out():
		return
	previous_ball = current

func _release_controlled_ball():
	if ball.mode == RigidBody.MODE_KINEMATIC:
		ball.mode = RigidBody.MODE_RIGID
	ball_owner = null

func _handle_ball(actor):
	var goal := Vector3(0, 0.4, -52.5 if actor.team == 0 else 52.5)
	if actor.keeper:
		_kick(actor, (goal - actor.translation).normalized() * 13 + Vector3.UP * 2)
	elif (actor != player or auto_play) and abs(goal.z - actor.translation.z) < 18 and abs(actor.translation.x) < 16:
		var keeper = teams[1 - actor.team][0]
		goal.x = -1.8 if keeper.translation.x >= 0 else 1.8
		_kick(actor, Actions.shot(ball.translation,goal.z,goal.x/2.65))
	elif (actor != player or auto_play) and actor.decision_cooldown <= 0:
		var receiver = tactics.receiver(self, actor)
		actor.decision_cooldown = 1.1
		var attack := -1.0 if actor.team == 0 else 1.0
		if receiver != null and (_under_pressure(actor) or (receiver.translation.z - actor.translation.z) * attack > 3):
			var target: Vector3 = Actions.pass_target(ball.translation,receiver.translation,receiver.last_motion)
			_kick(actor, Actions.ground_pass(ball.translation,target))
			pass_receiver = receiver
		else:
			_dribble(actor)
	else:
		_dribble(actor)

func _dribble(actor):
	# Arcade possession keeps the ball at the feet instead of pushing it away.
	# Only explicit releases and successful challenges end this control state.
	var direction: Vector3 = actor.facing
	direction.y = 0
	var target: Vector3 = Actions.dribble_position(actor.translation,direction,actor.last_motion,match_time)
	ball.mode = RigidBody.MODE_KINEMATIC
	ball.translation = target
	ball.linear_velocity = Vector3.ZERO
	ball.angular_velocity = Vector3.ZERO

func _can_kick() -> bool:
	return not intro.active and not replay.active and not finished and not paused and kickoff <= 0 and ball_lock <= 0 and _flat_distance(player.translation,ball.translation) < 1.65 and ball.translation.y < 1.15 and (ball_owner == null or ball_owner == player)

func _kick(actor, velocity: Vector3):
	ball_touch_revision = ball.touch_revision
	last_touch_team = actor.team
	_release_controlled_ball()
	possession_state = "released"
	challenge_time = 0
	challenger = null
	pass_receiver = null
	var release_direction := Vector3(velocity.x,0,velocity.z).normalized()
	ball.translation = actor.translation + release_direction * 0.95
	ball.translation.y = Config.BALL_RADIUS + 0.04
	actor.facing = release_direction
	ball.sleeping = false
	ball.linear_velocity = velocity
	actor.play_kick()
	match_audio.fx("kick")
	if actor.keeper:
		match_audio.cue("keeper")
	elif actor != player:
		match_audio.cue("shot_blue" if actor.team == 0 else "shot_red")
	ball_lock = 0.45
	actor.last_motion = Vector3.ZERO

func shoot(power := 0.5):
	manual_control()
	if paused or finished or replay.active or intro.active:
		return
	if restarts.active:
		if restarts.team==0:restarts.take(self,true,power)
		return
	if ball_owner != null and ball_owner.team == 1:
		buffered_action = ""
		action_seconds = 0
		tackle()
		return
	if not _can_kick():
		buffered_action = "shoot"
		buffered_power = power
		action_seconds = 0.25
		message.text = "Shot queued briefly - get within ball reach"
		return
	var aim := -0.65 if teams[1][0].translation.x >= 0 else 0.65
	if controls.movement.length() > 0.2:
		aim = camera.input_direction(controls.movement).x
	_kick(player, Actions.shot(ball.translation,-52.5,aim,power))
	message.text = "Shot!"
	match_audio.cue("shot_blue")

func pass_ball():
	manual_control()
	if paused or finished or replay.active or intro.active:
		return
	if restarts.active:
		if restarts.team==0:restarts.take(self,false,0.35)
		return
	if ball_owner != null and ball_owner.team == 1:
		buffered_action = ""
		action_seconds = 0
		press_seconds = 0.8
		message.text = "Pressing the ball carrier - steer to override"
		return
	if not _can_kick():
		buffered_action = "pass"
		action_seconds = 0.25
		message.text = "Pass queued briefly - get within ball reach"
		return
	var teammate = null
	var best := INF
	for actor in teams[0]:
		if actor == player or actor.keeper:
			continue
		var distance: float = player.translation.distance_to(actor.translation)
		if distance > 28:
			continue
		var cost: float = distance + max(0, actor.translation.z - player.translation.z) * 0.6
		if controls.movement.length() > 0.2:
			var aimed: Vector3 = camera.input_direction(controls.movement).normalized()
			cost -= aimed.dot((actor.translation - player.translation).normalized()) * 12
		if not tactics.lane_clear(self, 0, player.translation, actor.translation):
			cost += 8
		if cost < best:
			best = cost
			teammate = actor
	if teammate != null:
		var target: Vector3 = Actions.pass_target(ball.translation,teammate.translation,teammate.last_motion)
		_kick(player, Actions.ground_pass(ball.translation,target))
		pass_receiver = teammate
		message.text = "Pass played - receiver will collect"
		match_audio.cue("pass_blue" if selected_index % 2 == 0 else "pass_blue_2")

func scoring_team(before: Vector3, after: Vector3) -> int:
	for side in range(2):
		var sign_z := -1 if side == 0 else 1
		var whole_ball_line: float = Config.HALF_LENGTH + Config.BALL_RADIUS
		var plane := whole_ball_line * sign_z
		if before.z * sign_z >= whole_ball_line or after.z * sign_z < whole_ball_line:
			continue
		var amount: float = (plane - before.z) / (after.z - before.z)
		var crossing := before.linear_interpolate(after, amount)
		if abs(crossing.x) < Config.GOAL_HALF_WIDTH - 0.06 - Config.BALL_RADIUS and crossing.y >= 0 and crossing.y < Config.GOAL_HEIGHT - 0.06 - Config.BALL_RADIUS:
			return side
	return -1

func reset_positions():
	reset_pending = true
	kickoff = 0.8
	controls.clear_touches()

func _apply_reset():
	restarts.reset()
	if intro.active:
		intro.cancel(self)
	if replay.active:
		replay.finish(self)
	replay.clear()
	manual_control()
	keepers.reset()
	tactics.reset()
	pass_receiver = null
	buffered_action = ""
	action_seconds = 0
	_release_controlled_ball()
	possession_state = "free"
	challenge_time = 0
	challenger = null
	for team in teams:
		for actor in team:
			actor.translation = actor.home
			actor.last_motion = Vector3.ZERO
			actor.velocity = Vector3.ZERO
			actor.actual_speed = 0
	select_player(Config.STARTER)
	ball.translation = Vector3(0, Config.BALL_RADIUS, 1.0)
	ball.linear_velocity = Vector3.ZERO
	ball.angular_velocity = Vector3.ZERO
	ball_lock = 0
	press_seconds = 0
	tackle_cooldown = 0
	previous_ball = ball.translation
	reset_pending = false

func finish_match():
	if finished:return
	finished = true
	match_audio.finish(score)
	for team in teams:
		for actor in team:
			actor.last_motion = Vector3.ZERO
			actor.velocity = Vector3.ZERO
			actor.actual_speed = 0
	controls.clear_touches()
	ball.mode = RigidBody.MODE_STATIC
	var result := "DRAW"
	if score[0] > score[1]:
		result = "YOU WIN!"
	elif score[0] < score[1]:
		result = "CPU WINS"
	message.text = "FULL TIME — %s | Tap RESTART" % result
	if club_context:
		Club.finish_match(score)
		result_panel.visible=true
		controls.visible=false
		for item in match_menu:item.visible=false

func restart_match():
	if intro.active:
		intro.cancel(self)
	if replay.active:
		replay.finish(self)
	replay.clear()
	remaining = MATCH_SECONDS
	played_cues.clear()
	match_audio.restart(false)
	score = [0, 0]
	finished = false
	paused = false
	ball.mode = RigidBody.MODE_RIGID
	reset_positions()
	message.text = "BLUE: YOUR TEAM | BLACK: CPU | Attack the RIGHT goal"
	_apply_reset()
	intro.start(self)

func _update_hud():
	if is_instance_valid(control_status):
		var input_text := "AUTO PLAY | Touch to control" if auto_play else "MANUAL | Release for auto play"
		if controls.movement.length() > 0.1:
			input_text = "MOVING #%d" % (selected_index + 1)
		if paused:
			input_text = "PAUSED"
		control_status.text = input_text + " | " + possession_state.to_upper()
	if is_instance_valid(match_audio) and is_instance_valid(commentary_caption):
		commentary_caption.text = match_audio.caption
	hud.text = "11 v 11  |  YOU %d - %d CPU  |  %02d:%02d  |  Selected #%d" % [score[0], score[1], int(ceil(remaining)) / 60, int(ceil(remaining)) % 60, selected_index + 1]

func _notification(what):
	if what in [MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST,MainLoop.NOTIFICATION_WM_QUIT_REQUEST]:
		if is_instance_valid(leave_dialog):show_home_prompt()
		return
	if what==MainLoop.NOTIFICATION_WM_FOCUS_IN and (leaving_match or (is_instance_valid(leave_dialog) and leave_dialog.visible)):
		return
	if what==MainLoop.NOTIFICATION_WM_FOCUS_IN:presentation_tick=OS.get_ticks_msec()
	if what == MainLoop.NOTIFICATION_WM_FOCUS_OUT and is_instance_valid(controls):
		if paused:
			return
		manual_control()
		paused = true
		buffered_action = ""
		action_seconds = 0
		if is_instance_valid(match_audio):
			match_audio.set_suspended(true)
		controls.clear_touches()
		if is_instance_valid(ball) and not finished:
			resume_ball_mode = ball.mode
			resume_velocity = ball.linear_velocity
			resume_spin = ball.angular_velocity
			ball.mode = RigidBody.MODE_STATIC
	elif what == MainLoop.NOTIFICATION_WM_FOCUS_IN:
		if is_instance_valid(match_audio):
			match_audio.set_suspended(false)
		if paused and is_instance_valid(ball) and not finished:
			ball.mode = resume_ball_mode
			ball.linear_velocity = resume_velocity
			ball.angular_velocity = resume_spin
		paused = false


func _font(size: int) -> DynamicFont:
	var font := DynamicFont.new()
	font.font_data = load("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
	font.size = size
	return font

func toggle_camera():
	close_camera = not close_camera

func _build_stadium():
	var stadium=load("res://scripts/match_stadium.gd").new()
	add_child(stadium)
	var grass:=ShaderMaterial.new()
	grass.shader=load("res://assets/stadium/grass.shader")
	get_node("Pitch").get_child(0).material_override=grass
	for side in [-1,1]:
		for x in [-20.16,20.16]:
			_box("Penalty box",Vector3(x,0.025,side*44.25),Vector3(0.06,0.02,16.5),Color.white,false)
		_box("Penalty box",Vector3(0,0.025,side*36),Vector3(40.32,0.02,0.06),Color.white,false)
	# Center circle and field paint are drawn once by grass.shader.

func _clock_audio():
	if intro.active:return
	if replay.active:
		return
	if not is_instance_valid(match_audio) or paused or finished or kickoff > 0:
		return
	var played := MATCH_SECONDS - remaining
	for entry in [[60, "minute_one"], [120, "minute_two"], [150, "thirty_left"]]:
		if played >= entry[0] and not played_cues.has(entry[1]):
			played_cues[entry[1]] = true
			match_audio.cue(entry[1], 2)
	if played >= 45 and not played_cues.has("goalless"):
		played_cues["goalless"] = true
		if score == [0, 0]:
			match_audio.cue("goalless")

func toggle_sound():
	match_audio.toggle_mute()
	if club_context:
		Club.profile.sound=not match_audio.muted
		Club.save()
	sound_button.text = "SOUND: OFF" if match_audio.muted else "SOUND: ON"



func _presentation_step(delta: float):
	if paused:return
	if is_instance_valid(intro) and intro.active:intro.step(self,delta)
	elif is_instance_valid(replay) and replay.active:replay.step(self,delta)

func _process(delta):
	# Presentation duration follows visible wall time, independent of physics catch-up.
	var now := OS.get_ticks_msec()
	var elapsed: float=clamp((now-presentation_tick)/1000.0,0,1) if presentation_tick>0 else 0.0
	presentation_tick=now
	_presentation_step(elapsed)
	perf_seconds += delta
	if perf_seconds >= 10 and not perf_logged:
		perf_logged = true
		print("AF_PERF fps=", Engine.get_frames_per_second(), " memory_mb=", int(OS.get_static_memory_usage() / 1048576))




func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

func _update_possession(delta: float):
	if ball_owner != null and ball_owner.keeper and keepers.holding(ball_owner):
		return
	if ball_lock > 0 or ball.translation.y > 1.15:
		_release_controlled_ball()
		possession_state = "released" if ball_lock > 0 else "free"
		return
	if ball_owner != null and _flat_distance(ball_owner.translation, ball.translation) > 2.0:
		_release_controlled_ball()
	if ball_owner == null:
		var nearest = null
		var distance := 1.4
		for team in teams:
			for actor in team:
				if actor.keeper:continue
				var d := _flat_distance(actor.translation, ball.translation)
				if d < distance:
					distance = d
					nearest = actor
		ball_owner = nearest
		challenge_time = 0
		challenger = null
	if ball_owner == null:
		possession_state = "free"
		return
	last_touch_team = ball_owner.team
	possession_state = "controlled"
	var rival = null
	for actor in teams[1 - ball_owner.team]:
		if actor.keeper:continue
		if _flat_distance(actor.translation, ball.translation) < 0.65:
			rival = actor
			break
	if rival != null:
		possession_state = "contested"
		if challenger != rival:
			challenge_time = 0
			challenger = rival
		challenge_time += delta
		if challenge_time >= 0.3:
			ball_owner = rival
			challenge_time = 0
			challenger = null
	else:
		challenge_time = 0
		challenger = null
	if ball_owner.team == 0 and not ball_owner.keeper and ball_owner != player:
		select_player(teams[0].find(ball_owner))
	pass_receiver = null
	_handle_ball(ball_owner)

func _build_goal_net(z: float):
	var back := z + sign(z) * 2.2
	var net := ImmediateGeometry.new()
	net.name = "GoalNetNorth" if z < 0 else "GoalNetSouth"
	var material := SpatialMaterial.new()
	material.albedo_color = Color(0.82, 0.88, 0.94)
	material.flags_unshaded = true
	net.material_override = material
	add_child(net)
	net.begin(Mesh.PRIMITIVE_LINES)
	for i in range(31):
		var x := -3.66 + i * (7.32 / 30.0)
		net.add_vertex(Vector3(x, 0.05, back))
		net.add_vertex(Vector3(x, 2.44, back))
		net.add_vertex(Vector3(x, 2.44, back))
		net.add_vertex(Vector3(x, 2.44, z))
	for i in range(11):
		var y := i * 0.244
		net.add_vertex(Vector3(-3.66, y, back))
		net.add_vertex(Vector3(3.66, y, back))
		for x in [-3.66, 3.66]:
			net.add_vertex(Vector3(x, y, z))
			net.add_vertex(Vector3(x, y, back))
	for i in range(7):
		var depth := z + sign(z) * i * (2.2 / 6.0)
		for x in [-3.66, 3.66]:
			net.add_vertex(Vector3(x, 0, depth))
			net.add_vertex(Vector3(x, 2.44, depth))
		net.add_vertex(Vector3(-3.66, 2.44, depth))
		net.add_vertex(Vector3(3.66, 2.44, depth))
	net.end()
	# Invisible physical backing catches a ball after it crosses the score plane.
	var backing := StaticBody.new()
	add_child(backing)
	backing.translation = Vector3(0, 1.22, back)
	var collision := CollisionShape.new()
	var shape := BoxShape.new()
	shape.extents = Vector3(3.66, 1.22, 0.035)
	collision.shape = shape
	backing.add_child(collision)


func _under_pressure(actor) -> bool:
	for defender in teams[1 - actor.team]:
		if _flat_distance(defender.translation, actor.translation) < 3.0:
			return true
	return false

func tackle():
	if paused or finished or kickoff > 0 or tackle_cooldown > 0:
		return
	tackle_cooldown = 0.8
	press_seconds = 0.5
	if ball_owner != null and ball_owner.team == 1 and _flat_distance(player.translation, ball.translation) < 1.8:
		ball_owner = player
		challenge_time = 0
		challenger = null
		last_touch_team = ball_owner.team
		possession_state = "controlled"
		_dribble(player)
		message.text = "Ball won - attack RIGHT"
	else:
		message.text = "Get closer to tackle"

func open_player_lab():
	get_tree().change_scene("res://scenes/player_practice.tscn")

func distribute_keeper(actor,from_hands := false):
 var receiver=tactics.receiver(self,actor)
 var origin: Vector3=actor.visual.keeper_hand_center() if from_hands else ball.translation
 var target: Vector3=Actions.pass_target(origin,receiver.translation,receiver.last_motion) if receiver!=null else origin+Vector3(0,0,-1 if actor.team==0 else 1)*18
 var velocity: Vector3=Actions.ground_pass(origin,target)
 if from_hands:
  var flat: Vector3=target-origin
  flat.y=0
  var travel: float=clamp(flat.length()/16.0,0.45,1.6)
  velocity=flat/travel+Vector3.UP*((Config.BALL_RADIUS-origin.y)/travel+4.9*travel)
 _kick(actor,velocity)
 pass_receiver=receiver
 if from_hands:
  ball.translation=origin
  previous_ball=origin
  var front:=Vector3(velocity.x,0,velocity.z).normalized()
  actor.visual.release_keeper_ball(origin+front*0.45+Vector3.UP*0.1)


func skip_replay():
 replay.finish(self)

func skip_intro():
	intro.finish(self)

func _ball_contact(body):
 if body is KinematicBody and body.get("team") != null:last_touch_team=body.team

func _check_out() -> bool:
 if restarts.active:return true
 # Goal detection takes priority at the same crossing.
 if scoring_team(previous_ball,ball.translation)>=0:return false
 var result: Dictionary=restarts.classify(previous_ball,ball.translation,last_touch_team)
 if not result.empty():
  restarts.begin(self,result)
  return true
 if ball.translation.y < -3:reset_positions()
 return false

func follow_live_camera(delta: float):
 var controlled: bool=is_instance_valid(ball_owner)
 var holder: Vector3=ball_owner.translation if controlled else player.translation
 camera.follow(delta,player.translation,ball.translation,not close_camera,holder,controlled)
func return_home():
 if leaving_match:return
 if not finished:
  show_home_prompt()
  return
 leave_for_home()
func show_home_prompt(_dialog=null):
 if leaving_match:return
 if finished:
  leave_for_home()
  return
 if leave_dialog.visible:return
 _notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
 leave_dialog.dialog_text="Leave this match? 1M coins will be deducted once.\nYour balance cannot go below zero." if club_context else "Leave this practice match? No coins will be deducted."
 leave_dialog.popup_centered(Vector2(640,210))
func confirm_leave_match():
 if leaving_match:return
 if not finished and club_context:
  var result: Dictionary=Club.abandon_match()
  if not result.ok:
   leave_dialog.dialog_text=result.message+"\nMatch remains open. Keep playing or try again."
   leave_dialog.call_deferred("popup_centered",Vector2(640,210))
   return
 leave_for_home()
func leave_for_home():
 if leaving_match:return
 leaving_match=true
 paused=true
 controls.clear_touches()
 set_physics_process(false)
 set_process(false)
 get_tree().call_deferred("change_scene","res://scenes/home.tscn")
func close_home_prompt():
 if not leaving_match:call_deferred("resume_after_leave_prompt")
func resume_after_leave_prompt():
 if not leaving_match and not leave_dialog.visible:_notification(MainLoop.NOTIFICATION_WM_FOCUS_IN)
func _exit_tree():
 if quit_policy_set:
  get_tree().set_auto_accept_quit(previous_auto_quit)
  get_tree().set_quit_on_go_back(previous_back_quit)
