extends Control
signal shoot_requested
signal charged_shot_requested(power)
signal pass_requested
signal switch_requested
var match_game: Node
var activity_revision := 0
var action_font: DynamicFont
var movement := Vector2.ZERO
var finger := -1
var pointer := Vector2.ZERO
var stick_center := Vector2(175, 610)
var sprinting := false
var sprint_finger := -1
var action_fingers := {}
var shot_finger := -1
var shot_seconds := 0.0
var shot_power := 0.0
const CENTER := Vector2(175, 610)
const RADIUS := 80.0
const SPRINT := Vector2(840, 640)
const SHOOT := Vector2(1160, 635)
const PASS := Vector2(990, 640)
const SWITCH := Vector2(1160, 500)

func _ready():
	action_font = DynamicFont.new()
	action_font.font_data = load("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
	action_font.size = 24
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(true)

func _input(event):
	if event is InputEventScreenTouch or event is InputEventScreenDrag or event is InputEventMouse:
		event = make_input_local(event)
	if event is InputEventScreenTouch:
		if event.pressed:
			_press(event.position, event.index)
		elif event.index == finger:
			_release_stick()
		else:
			_release_action(event.index)
	elif event is InputEventScreenDrag:
		if event.index == finger:
			_set_pointer(event.position)
		elif event.index == shot_finger:
			# Capture the shooting finger despite normal thumb drift.
			if event.position.distance_to(SHOOT)>150:
				_release_action(event.index,false)
		elif action_fingers.has(event.index):
			var zone := _action_at(event.position)
			if zone != action_fingers[event.index]:
				_release_action(event.index,false)
				if zone != "":
					_press(event.position,event.index)
				else:
					action_fingers[event.index] = ""
	elif event is InputEventMouseButton and event.button_index == BUTTON_LEFT and not OS.has_touchscreen_ui_hint():
		if event.pressed:
			_press(event.position, -2)
		else:
			_release_action(-2)
			if finger == -2:_release_stick()
	elif event is InputEventMouseMotion and finger == -2:
		_set_pointer(event.position)

func _action_at(position: Vector2) -> String:
	if position.distance_to(SPRINT)<54:
		return "sprint"
	if position.distance_to(SHOOT)<76:
		return "shoot"
	if position.distance_to(PASS)<62:
		return "pass"
	if position.distance_to(SWITCH)<55:
		return "switch"
	return ""

func _release_action(index: int, commit := true):
	if index == shot_finger:
		shot_finger = -1
		if commit:emit_signal("charged_shot_requested",shot_power)
		shot_seconds = 0.0
		shot_power = 0.0
	action_fingers.erase(index)
	if index == sprint_finger:
		sprinting = false
		sprint_finger = -1

func _press(position: Vector2, index: int):
	activity_revision += 1
	if is_instance_valid(match_game) and match_game.has_method("manual_control"):
		match_game.manual_control()
	var action := _action_at(position)
	if action != "":
		action_fingers[index] = action
	if action == "sprint":
		sprinting = true
		sprint_finger = index
	elif action == "shoot":
		var defending: bool=is_instance_valid(match_game) and match_game.ball_owner!=null and match_game.ball_owner.team==1
		if defending:emit_signal("shoot_requested")
		elif shot_finger == -1:
			shot_finger=index
			shot_seconds=0.0
			shot_power=0.0
	elif action == "pass":
		emit_signal("pass_requested")
	elif action == "switch":
		emit_signal("switch_requested")
	elif position.x < 530 and position.y > 300 and finger == -1:
		finger = index
		# Keep the visible fixed pad usable, and allow a thumb starting elsewhere.
		stick_center = CENTER if position.distance_to(CENTER) <= RADIUS * 1.25 else position
		_set_pointer(position)

func _set_pointer(position: Vector2):
	activity_revision += 1
	pointer = (position - stick_center).limit_length(RADIUS)
	var strength := pointer.length() / RADIUS
	movement = Vector2.ZERO if strength <= 0.1 else pointer.normalized() * clamp((strength - 0.1) / 0.9, 0, 1)
	update()

func clear_touches():
	shot_finger = -1
	shot_seconds = 0.0
	shot_power = 0.0
	action_fingers.clear()
	sprinting = false
	sprint_finger = -1
	_release_stick()

func _release_stick():
	movement = Vector2.ZERO
	pointer = Vector2.ZERO
	finger = -1
	stick_center = CENTER
	update()

func _process(delta):
	if shot_finger != -1:
		shot_seconds += delta
		shot_power = clamp(shot_seconds/0.65,0,1)
	update()

func _draw():
	draw_circle(stick_center, RADIUS, Color(0.025, 0.05, 0.08, 0.28))
	draw_arc(stick_center, RADIUS, 0, TAU, 64, Color(0.3, 0.7, 1, 0.9), 3)
	draw_circle(stick_center + pointer, 29, Color(0.65, 0.85, 1, 0.7))
	var defending: bool = is_instance_valid(match_game) and match_game.ball_owner != null and match_game.ball_owner.team == 1
	_button(SHOOT, 66, Color(0.95, 0.6, 0.1, 0.85), "TACKLE" if defending else "SHOOT")
	_button(PASS, 52, Color(0.3, 0.8, 0.55, 0.85), "PRESS" if defending else "PASS")
	_button(SWITCH, 45, Color(0.55, 0.7, 1, 0.85), "SWITCH")
	_button(SPRINT, 45, Color(0.2, 0.85, 0.85, 0.95 if sprinting else 0.6), "SPRINT")
	if shot_finger != -1:
		draw_arc(SHOOT,72,-PI/2,-PI/2+TAU*max(shot_power,0.01),64,Color(1,0.8-0.5*shot_power,0.1),6)
		draw_rect(Rect2(1094,548,132,12),Color(0,0,0,0.75))
		draw_rect(Rect2(1094,548,132*shot_power,12),Color(1,0.8-0.5*shot_power,0.1))
	draw_string(get_font("font"), Vector2(152, 707), "MOVE", Color.white)

func _button(center: Vector2, radius: float, color: Color, title: String):
	draw_circle(center + Vector2(0,3), radius+2, Color(0,0,0,0.2))
	draw_circle(center, radius, Color(0.025,0.05,0.08,0.5))
	draw_arc(center,radius,0,TAU,64,Color(color.r,color.g,color.b,0.85),2)
	draw_arc(center,radius-5,-PI*0.85,-PI*0.15,32,Color(1,1,1,0.2),1)
	var action := "shoot" if title in ["SHOOT","TACKLE"] else ("pass" if title in ["PASS","PRESS"] else title.to_lower())
	if action_fingers.values().has(action):
		draw_arc(center,radius-3,0,TAU,48,Color.white,4)
	draw_string(action_font, center + Vector2(-action_font.get_string_size(title).x / 2, 8), title, Color.white)

