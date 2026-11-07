extends SceneTree
var frames:=0
func _init():
 var world:=Spatial.new()
 get_root().add_child(world)
 var env:=WorldEnvironment.new()
 var settings:=Environment.new()
 settings.background_mode=Environment.BG_COLOR
 settings.background_color=Color(0.13,0.19,0.24)
 settings.ambient_light_color=Color(0.85,0.9,1)
 settings.ambient_light_energy=0.65
 env.environment=settings
 world.add_child(env)
 var light:=DirectionalLight.new()
 light.rotation_degrees=Vector3(-50,-25,0)
 world.add_child(light)
 var ground:=MeshInstance.new()
 var plane:=PlaneMesh.new()
 plane.size=Vector2(40,40)
 ground.mesh=plane
 var grass:=ShaderMaterial.new()
 grass.shader=load("res://assets/stadium/grass.shader")
 ground.material_override=grass
 world.add_child(ground)
 for i in range(3):
  var visual=load("res://tests/natural_player_preview_visual.gd").new()
  world.add_child(visual)
  visual.translation=Vector3((i-1)*1.8,1.35,0.15 if i==1 else 0)
  visual.scale=Vector3.ONE*1.35
  visual.setup(Color(0.12,0.5,1) if i!=1 else Color(0.07,0.1,0.16),7+i)
  visual.locomotion=load("res://scripts/authored_locomotion.gd").new()
  visual.locomotion.playback_rate=0.71
  for _step in range(12+i*28):visual.animate(1.0/60.0,Vector3(0,0,1))
  var left: float=visual.skeleton.get_bone_global_pose(visual.skeleton.find_bone("foot.L")).origin.y
  var right: float=visual.skeleton.get_bone_global_pose(visual.skeleton.find_bone("foot.R")).origin.y
  visual.translation.y-=(min(left,right)-0.074)*1.35
 var ball:=MeshInstance.new()
 var sphere:=SphereMesh.new()
 sphere.radius=0.18
 sphere.height=0.36
 ball.mesh=sphere
 ball.translation=Vector3(0.45,0.18,0.8)
 var material:=ShaderMaterial.new()
 var shader:=Shader.new()
 shader.code="shader_type spatial; void fragment(){vec2 p=fract(UV*vec2(6.0,3.0))-vec2(0.5);p.x*=1.25;float a=atan(p.x,p.y)+3.14159;float r=6.28318/5.0;float d=cos(floor(0.5+a/r)*r-a)*length(p);ALBEDO=mix(vec3(0.025),vec3(0.94),smoothstep(0.2,0.22,d));ROUGHNESS=0.7;}"
 material.shader=shader
 ball.material_override=material
 world.add_child(ball)
 var camera:=Camera.new()
 world.add_child(camera)
 camera.translation=Vector3(2.5,2.2,6.8)
 camera.fov=36
 camera.look_at(Vector3(0,1.1,0),Vector3.UP)
 camera.current=true
func _idle(_delta):
 frames+=1
 if frames==6:
  var picture=get_root().get_texture().get_data()
  picture.flip_y()
  picture.save_png("res://Logs/natural-players-ball-preview.png")
  print("NATURAL_GROUP_PREVIEW_SAVED")
  quit()
