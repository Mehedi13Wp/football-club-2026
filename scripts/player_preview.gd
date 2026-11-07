extends Spatial
# Isolated presentation scene. No actor physics, match scene or input-map changes.
const Visual = preload("res://scripts/player_visual.gd")
const Gait = preload("res://scripts/football_gait.gd")
const Config = preload("res://scripts/match_config.gd")
const VIEWS = ["front", "side", "back"]
const MOTIONS = ["idle", "jog", "sprint", "turn"]
const PLACEHOLDER = "PROCEDURAL PLACEHOLDER - NOT CAPTURED ANIMATION"
const MATCH_SCALE = Config.PLAYER_VISUAL_SCALE
var visual: Spatial
var camera: Camera
var current_view := "front"
var current_motion := "idle"
var paused := false
var elapsed := 0.0
var view_buttons := {}
var motion_buttons := {}
var status_label: Label
var pause_button: Button
var placeholder_label: Label
var home_button: Button
var returning_home:=false

func _ready():
 visual = Visual.new()
 visual.name = "PreviewPlayer"
 add_child(visual)
 # Uniform approved match scale: keep the original bone rest poses/proportions.
 visual.scale = Vector3.ONE * MATCH_SCALE
 visual.translation.y = MATCH_SCALE
 visual.setup(Color(0.12, 0.5, 1.0), 10)
 visual.locomotion = Gait.new()
 visual.locomotion.model_scale = MATCH_SCALE
 camera = $PreviewCamera
 _build_ui()
 set_view("front")
 set_motion("idle")

func set_view(value: String) -> bool:
 if not VIEWS.has(value):return false
 current_view = value
 var offsets = {"front":Vector3(0,1.42,8.0), "side":Vector3(8.0,1.42,0), "back":Vector3(0,1.42,-8.0)}
 camera.translation = offsets[value]
 camera.look_at(Vector3(0,1.22,0), Vector3.UP)
 _update_ui()
 return true

func set_motion(value: String) -> bool:
 if not MOTIONS.has(value):return false
 current_motion = value
 elapsed = 0.0
 paused = false
 visual.rotation.y = 0.0
 _update_ui()
 return true

func toggle_pause():
 paused = not paused
 _update_ui()

func return_home():
 if returning_home:return
 returning_home=true
 paused=true
 set_process(false)
 get_tree().call_deferred("change_scene","res://scenes/home.tscn")

func step_preview(delta: float):
 if paused:return
 elapsed += delta
 var speed := 0.0
 if current_motion == "jog" or current_motion == "turn":speed = Config.NORMAL_SPEED
 elif current_motion == "sprint":speed = Config.SPRINT_SPEED
 var heading := elapsed * 0.7 if current_motion == "turn" else 0.0
 var direction := Vector3(sin(heading),0,cos(heading)) if speed > 0 else Vector3.ZERO
 visual.locomotion.actual_speed = speed
 visual.locomotion.sprint_requested = current_motion == "sprint"
 # Existing gait/arm/torso implementation, played in place on a visual node only.
 visual.animate(delta, direction)

func _process(delta: float):
 step_preview(delta)

func _unhandled_key_input(event):
 if not event is InputEventKey or not event.pressed or event.echo:return
 match event.scancode:
  KEY_1:set_view("front")
  KEY_2:set_view("side")
  KEY_3:set_view("back")
  KEY_I:set_motion("idle")
  KEY_J:set_motion("jog")
  KEY_S:set_motion("sprint")
  KEY_T:set_motion("turn")
  KEY_SPACE:toggle_pause()
  _:
   return
 get_tree().set_input_as_handled()

func _font(size: int) -> DynamicFont:
 var font = DynamicFont.new()
 font.font_data = load("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
 font.size = size
 return font

func _label(parent: Control, text: String, position: Vector2, size: int, color := Color.white) -> Label:
 var label = Label.new()
 label.text = text
 label.rect_position = position
 label.add_font_override("font", _font(size))
 label.add_color_override("font_color", color)
 label.mouse_filter = Control.MOUSE_FILTER_IGNORE
 parent.add_child(label)
 return label

func _style(color: Color) -> StyleBoxFlat:
 var style = StyleBoxFlat.new()
 style.bg_color = color
 style.corner_radius_top_left = 8
 style.corner_radius_top_right = 8
 style.corner_radius_bottom_left = 8
 style.corner_radius_bottom_right = 8
 return style

func _button(parent: Control, text: String, rect: Rect2, method: String, args := []) -> Button:
 var button = Button.new()
 button.text = text
 button.rect_position = rect.position
 button.rect_size = rect.size
 button.focus_mode = Control.FOCUS_NONE
 button.add_font_override("font", _font(23))
 button.add_stylebox_override("normal", _style(Color(0.11,0.15,0.20)))
 button.add_stylebox_override("hover", _style(Color(0.18,0.23,0.30)))
 button.add_stylebox_override("pressed", _style(Color(0.05,0.40,0.54)))
 button.connect("pressed", self, method, args)
 parent.add_child(button)
 return button

func _build_ui():
 var layer = CanvasLayer.new()
 layer.name = "PreviewUI"
 add_child(layer)
 var ui = Control.new()
 ui.set_anchors_and_margins_preset(Control.PRESET_WIDE)
 ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
 layer.add_child(ui)
 _label(ui, "PLAYER PREVIEW", Vector2(36,22), 34)
 home_button = _button(ui,"BACK TO HOME",Rect2(1040,28,200,52),"return_home")
 placeholder_label = _label(ui, PLACEHOLDER, Vector2(36,68), 23, Color(1.0,0.72,0.34))
 _label(ui, "EXISTING GLB / 163 BONES", Vector2(36,135), 20, Color(0.60,0.72,0.82))
 _label(ui, "Original rig, jersey and boots\nUniform match scale: 1.35\nVisual preview only / in-place", Vector2(36,166), 20, Color(0.65,0.74,0.82))
 _label(ui, "CAMERA VIEW", Vector2(1040,164), 20, Color(0.60,0.72,0.82))
 for i in range(VIEWS.size()):
  var view: String = VIEWS[i]
  var button = _button(ui, str(i+1)+"  "+view.to_upper(), Rect2(1040,198+i*64,200,50), "set_view", [view])
  button.toggle_mode = true
  view_buttons[view] = button
 var bottom = Panel.new()
 bottom.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_WIDE)
 bottom.margin_left = 24
 bottom.margin_right = -24
 bottom.margin_top = -120
 bottom.margin_bottom = -20
 bottom.add_stylebox_override("panel", _style(Color(0.045,0.065,0.09,0.97)))
 ui.add_child(bottom)
 status_label = _label(bottom, "", Vector2(18,8), 22, Color(0.80,0.90,0.96))
 for i in range(MOTIONS.size()):
  var motion: String = MOTIONS[i]
  var text: String = ["I  IDLE", "J  JOG", "S  SPRINT", "T  TURN"][i]
  var button = _button(bottom, text, Rect2(18+i*174,43,158,43), "set_motion", [motion])
  button.toggle_mode = true
  motion_buttons[motion] = button
 pause_button = _button(bottom, "SPACE  PAUSE", Rect2(938,43,260,43), "toggle_pause")

func _update_ui():
 for value in view_buttons:view_buttons[value].pressed = value == current_view
 for value in motion_buttons:motion_buttons[value].pressed = value == current_motion
 if not is_instance_valid(status_label):return
 var description: String = {"idle":"Idle / breathing", "jog":"Jog / 4.4 m/s gait", "sprint":"Sprint / 6.4 m/s gait", "turn":"Turn / jogging with changing heading"}[current_motion]
 status_label.text = description+"   |   "+current_view.capitalize()+" view   |   "+("PAUSED" if paused else "IN-PLACE PREVIEW")
 pause_button.text = "SPACE  RESUME" if paused else "SPACE  PAUSE"
