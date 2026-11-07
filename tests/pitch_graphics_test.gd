extends SceneTree
var failures:=0
func check(ok: bool,title: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+title)
func _init():
 get_root().size=Vector2(640,360)
 call_deferred("review")
func frame_image():
 for i in range(3):yield(self,"idle_frame")
 var img=get_root().get_texture().get_data()
 img.flip_y()
 return img
func review():
 var world=Spatial.new()
 get_root().add_child(world)
 var pitch=MeshInstance.new()
 var plane=PlaneMesh.new()
 plane.size=Vector2(68,105)
 pitch.mesh=plane
 world.add_child(pitch)
 var light=DirectionalLight.new()
 light.rotation_degrees=Vector3(-90,0,0)
 world.add_child(light)
 var camera=Camera.new()
 camera.projection=Camera.PROJECTION_ORTHOGONAL
 camera.size=24
 world.add_child(camera)
 camera.current=true
 var metrics:=[]
 for path in ["res://tests/fixtures/grass_unfiltered.shader","res://assets/stadium/grass.shader"]:
  var file=File.new()
  check(file.open(path,File.READ)==OK,"shader file readable")
  var shader=Shader.new()
  shader.code=file.get_as_text()
  file.close()
  var material=ShaderMaterial.new()
  material.shader=shader
  pitch.material_override=material
  camera.translation=Vector3(10,28,15)
  camera.look_at(Vector3(10,0,15),Vector3(0,0,-1))
  var first: Image=yield(frame_image(),"completed")
  camera.translation.x+=0.008
  var second: Image=yield(frame_image(),"completed")
  first.lock()
  second.lock()
  var total:=0.0
  var samples:=0
  for x in range(130,510,2):
   for y in range(60,300,2):
    var a: Color=first.get_pixel(x,y)
    var b: Color=second.get_pixel(x,y)
    total+=abs(a.r-b.r)+abs(a.g-b.g)+abs(a.b-b.b)
    samples+=1
  first.unlock()
  second.unlock()
  metrics.append(total/samples)
 print("PITCH_TEMPORAL_CHANGE before=",metrics[0]," after=",metrics[1])
 check(metrics[0]>0.001,"baseline captures visible high-frequency noise")
 check(metrics[1]<metrics[0]*0.6,"small camera move produces substantially less pitch shimmer")
 world.free()
 get_root().size=Vector2(1280,720)
 var game=load("res://scenes/main.tscn").instance()
 get_root().add_child(game)
 game.skip_intro()
 game.set_physics_process(false)
 game.camera.initialized=false
 game.camera.follow(1,Vector3(0,1,-6),Vector3(0,0.153,-8),false)
 game.message.text="PITCH UPDATE | Smooth grass and filtered field markings"
 var image: Image=yield(frame_image(),"completed")
 image.save_png("D:/football-club-2026/Logs/pitch-smooth-preview.png")
 for child in game.get_children():
  if child is StaticBody and str(child.name)=="Halfway":check(not child.get_child(0).visible,"overlapping old field paint hidden")
 game.free()
 if failures==0:print("PITCH_GRAPHICS_PASS")
 quit(failures)
