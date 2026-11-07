extends SceneTree
var frames:=0
var camera
var athletes:=[]
func _init():call_deferred("setup")
func setup():
 var world=Spatial.new()
 get_root().add_child(world)
 var env=WorldEnvironment.new()
 env.environment=Environment.new()
 env.environment.background_mode=Environment.BG_COLOR
 env.environment.background_color=Color(0.055,0.07,0.09)
 env.environment.ambient_light_color=Color(0.82,0.89,1)
 env.environment.ambient_light_energy=0.62
 world.add_child(env)
 var key=DirectionalLight.new()
 key.rotation_degrees=Vector3(-42,-28,0)
 key.light_energy=0.85
 world.add_child(key)
 var fill=DirectionalLight.new()
 fill.rotation_degrees=Vector3(-22,145,0)
 fill.light_color=Color(0.72,0.82,1)
 fill.light_energy=0.32
 world.add_child(fill)
 var ground=MeshInstance.new()
 var plane=PlaneMesh.new()
 plane.size=Vector2(30,30)
 ground.mesh=plane
 var material=SpatialMaterial.new()
 material.albedo_color=Color(0.10,0.26,0.15)
 material.roughness=1
 ground.material_override=material
 world.add_child(ground)
 for i in range(3):
  var visual=load("res://scripts/player_visual.gd").new()
  world.add_child(visual)
  visual.translation=Vector3((i-1)*1.6,1.35,0)
  visual.scale=Vector3.ONE*1.35
  visual.setup([Color(0.12,0.5,1),Color(0.07,0.1,0.16),Color(0.12,0.7,0.4)][i],[7,10,9][i])
  visual.locomotion=load("res://scripts/football_gait.gd").new()
  visual.animate(0,Vector3.ZERO)
  athletes.append(visual)
 var first=athletes[1]
 for name in ["head","neck01","upperarm01.L","upperarm02.L","lowerarm01.L","hand.L","upperleg01.L","lowerleg01.L","foot.L"]:
  var index=first.skeleton.find_bone(name)
  if index>=0:print(name," ",first.rest_global[index].origin)
 for mesh in first.skeleton.get_children():
  if mesh is MeshInstance:print("MESH ",mesh.name," ",mesh.mesh.get_aabb())
 camera=Camera.new()
 world.add_child(camera)
 camera.translation=Vector3(2.0,1.7,5.4)
 camera.fov=34
 camera.look_at(Vector3(0,1.25,0),Vector3.UP)
 camera.current=true
func shot(name):
 var picture=get_root().get_texture().get_data()
 picture.flip_y()
 picture.save_png("res://Logs/"+name+".png")
func _idle(_delta):
 if camera==null:return
 for visual in athletes:visual.animate(_delta,Vector3.ZERO)
 frames+=1
 if frames==6:
  shot("players-detail-front")
  camera.translation=Vector3(-2.0,1.7,-5.4)
  camera.look_at(Vector3(0,1.25,0),Vector3.UP)
 if frames==10:
  shot("players-detail-back")
  camera.translation=Vector3(0.32,2.36,1.05)
  camera.fov=35
  camera.look_at(Vector3(0,2.20,0.04),Vector3.UP)
 if frames==14:
  shot("players-detail-face")
  print("PLAYER_ART_PREVIEW_PASS")
  quit()