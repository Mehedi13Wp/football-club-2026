extends SceneTree
const OUT="res://Builds/PlayStore/Football-Club-2026-0.14.7/"
var root_control: Control
var render_view: Viewport
var capture_scene: Node
func _init():call_deferred("make_assets")
func resolution(size: Vector2,logical: Vector2):
 if not is_instance_valid(render_view):
  render_view=Viewport.new()
  render_view.own_world=true
  render_view.render_target_clear_mode=Viewport.CLEAR_MODE_ALWAYS
  render_view.render_target_update_mode=Viewport.UPDATE_ALWAYS
  render_view.render_target_v_flip=true
  get_root().add_child(render_view)
 render_view.size=size
 render_view.set_size_override(true,logical)
 render_view.size_override_stretch=true
func replace_scene(scene: Node):
 if is_instance_valid(capture_scene):
  var previous=capture_scene
  previous.get_parent().remove_child(previous)
  previous.queue_free()
 render_view.add_child(scene)
 capture_scene=scene
func capture(name: String,size: Vector2,rgba:=false):
 for i in range(5):yield(self,"idle_frame")
 var picture=render_view.get_texture().get_data()
 # Offscreen render_target_v_flip produces upright output.
 print("CAPTURE ",name," render=",picture.get_size()," root=",render_view.size)
 assert(picture.get_width()==int(size.x) and picture.get_height()==int(size.y))
 picture.convert(Image.FORMAT_RGBA8 if rgba else Image.FORMAT_RGB8)
 assert(picture.save_png(OUT+name)==OK)
func text(value: String,position: Vector2,size: int,color:=Color.white):
 var label=Label.new()
 label.text=value
 label.rect_position=position
 var font=DynamicFont.new()
 font.font_data=load("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
 font.size=size
 label.add_font_override("font",font)
 label.add_color_override("font_color",color)
 root_control.add_child(label)
func make_assets():
 var club=get_root().get_node("Club")
 club.save_path="D:/football-club-2026/Logs/play-prep/store-screenshot-fixture.json"
 club.profile=club.defaults()
 club.profile.name="NFC"
 club.profile.sound=false
 # Render actual non-development Home and match scenes in an isolated Full HD viewport.
 resolution(Vector2(1920,1080),Vector2(1280,720))
 var home=load("res://scenes/home.tscn").instance()
 home.set_script(load("res://tests/release_home_fixture.gd"))
 replace_scene(home)
 yield(capture("01-home-1920x1080.png",Vector2(1920,1080)),"completed")
 # Actual game renderer, actors, controls and stadium; no generated gameplay image.
 club.begin_match("quick",1)
 var game=load("res://scenes/main.tscn").instance()
 replace_scene(game)
 game.skip_intro()
 for i in range(12):yield(self,"idle_frame")
 game.set_physics_process(false)
 game.camera.initialized=false
 game.follow_live_camera(0.1)
 yield(capture("02-match-1920x1080.png",Vector2(1920,1080)),"completed")
 # An attacking play state rendered by the same existing match scene.
 var attacker=game.player
 attacker.translation=Vector3(-2,1,-39)
 game.teams[1][0].translation=Vector3(0,1,-49)
 game.ball.translation=Vector3(-2,0.153,-39.7)
 game.ball.linear_velocity=Vector3.ZERO
 game.camera.initialized=false
 game.camera.follow(0.1,attacker.translation,game.ball.translation,false,attacker.translation,true)
 yield(capture("03-goal-area-1920x1080.png",Vector2(1920,1080)),"completed")
 club.active={}
 club.last_result={}
 home=load("res://scenes/home.tscn").instance()
 home.set_script(load("res://tests/release_home_fixture.gd"))
 replace_scene(home)
 club.start_league()
 home.show_league()
 yield(capture("04-league-1920x1080.png",Vector2(1920,1080)),"completed")
 # Original vector identity exported at the exact listing icon size.
 resolution(Vector2(512,512),Vector2(512,512))
 root_control=Control.new()
 replace_scene(root_control)
 var fill=ColorRect.new()
 fill.rect_size=Vector2(512,512)
 fill.color=Color("101018")
 root_control.add_child(fill)
 var icon=TextureRect.new()
 icon.texture=load("res://icon.svg")
 icon.rect_size=Vector2(512,512)
 root_control.add_child(icon)
 yield(capture("app-icon-512.png",Vector2(512,512),true),"completed")
 # Feature graphic uses approved original menu artwork and native typography.
 resolution(Vector2(1024,500),Vector2(1024,500))
 root_control=Control.new()
 replace_scene(root_control)
 var background=TextureRect.new()
 background.texture=load("res://assets/ui/home/cinematic-home-v2.png")
 background.expand=true
 background.rect_size=Vector2(1024,576)
 background.rect_position=Vector2(0,-12)
 root_control.add_child(background)
 var shade=ColorRect.new()
 shade.rect_size=Vector2(495,500)
 shade.color=Color(0.01,0.02,0.035,0.76)
 root_control.add_child(shade)
 text("//",Vector2(38,53),54,Color("e81738"))
 text("FOOTBALL",Vector2(38,145),78)
 text("CLUB 2026",Vector2(38,229),78,Color("ef183d"))
 text("11 v 11  /  LEAGUE  /  CUP",Vector2(42,366),25,Color(0.8,0.85,0.91))
 text("OFFLINE FOOTBALL",Vector2(42,409),22,Color(0.8,0.85,0.91))
 yield(capture("feature-graphic-1024x500.png",Vector2(1024,500)),"completed")
 print("STORE_ASSETS_RENDERED: four native1920x1080 screenshots, icon512 and feature1024x500")
 quit()
