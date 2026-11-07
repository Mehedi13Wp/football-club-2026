extends SceneTree
var camera
var frames:=0
func _init():
 var world:=Spatial.new()
 get_root().add_child(world)
 var visual=load("res://tests/boots_preview_visual.gd").new()
 world.add_child(visual)
 visual.translation.y=1
 visual.setup(Color(0.12,0.5,1),10)
 var env:=WorldEnvironment.new()
 var setting:=Environment.new()
 setting.background_mode=Environment.BG_COLOR
 setting.background_color=Color(0.08,0.12,0.17)
 setting.ambient_light_color=Color(0.85,0.9,1)
 setting.ambient_light_energy=0.65
 env.environment=setting
 world.add_child(env)
 var light:=DirectionalLight.new()
 light.rotation_degrees=Vector3(-50,-25,0)
 world.add_child(light)
 var floor_mesh:=MeshInstance.new()
 var plane:=PlaneMesh.new()
 plane.size=Vector2(20,20)
 floor_mesh.mesh=plane
 var grass:=SpatialMaterial.new()
 grass.albedo_color=Color(0.08,0.28,0.14)
 floor_mesh.material_override=grass
 world.add_child(floor_mesh)
 camera=Camera.new()
 world.add_child(camera)
 camera.translation=Vector3(2.4,1.8,4)
 camera.fov=38
 camera.look_at(Vector3(0,1,0),Vector3.UP)
 camera.current=true
func shot(name: String):
 var picture=get_root().get_texture().get_data()
 picture.flip_y()
 picture.save_png("res://Logs/"+name+".png")
func _idle(_delta):
 frames+=1
 if frames==5:shot("boots-option-player")
 if frames==6:
  camera.translation=Vector3(0.5,0.5,0.8)
  camera.fov=40
  camera.look_at(Vector3(0,0.12,0.05),Vector3.UP)
 if frames==10:
  shot("boots-option-detail")
  print("BOOTS_STUDIO_PREVIEW_SAVED")
  quit()
