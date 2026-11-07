extends SceneTree
var athlete
var camera
var ball
var caption
var frame:=0
const FPS:=24.0
const TOTAL:=192
func _init():
 get_root().size=Vector2(960,540)
 var world=Spatial.new()
 get_root().add_child(world)
 athlete=load("res://scripts/player_visual.gd").new()
 world.add_child(athlete)
 athlete.setup(Color(0.12,0.5,1),10)
 athlete.locomotion=load("res://tests/reference_dribble_gait.gd").new()
 athlete.translation.y=1.0
 # Hair follows the head in this preview rather than remaining attached to the rig root.
 for child in athlete.rig.get_children():
  if child is MeshInstance:
   var original: Transform=child.transform
   athlete.rig.remove_child(child)
   var attachment=BoneAttachment.new()
   attachment.bone_name="head"
   athlete.skeleton.add_child(attachment)
   attachment.add_child(child)
   child.transform=athlete.rest_global[athlete.skeleton.find_bone("head")].affine_inverse()*original
 ball=MeshInstance.new()
 var sphere=SphereMesh.new()
 sphere.radius=0.18
 sphere.height=0.36
 ball.mesh=sphere
 var ball_material=ShaderMaterial.new()
 var shader=Shader.new()
 shader.code="shader_type spatial; void fragment(){vec2 p=fract(UV*vec2(6.0,3.0))-vec2(0.5);float d=length(p);ALBEDO=mix(vec3(0.025),vec3(0.94),smoothstep(0.22,0.25,d));ROUGHNESS=0.7;}"
 ball_material.shader=shader
 ball.material_override=ball_material
 world.add_child(ball)
 var environment=WorldEnvironment.new()
 environment.environment=Environment.new()
 environment.environment.background_mode=Environment.BG_COLOR
 environment.environment.background_color=Color(0.24,0.35,0.44)
 environment.environment.ambient_light_color=Color(0.9,0.94,1)
 environment.environment.ambient_light_energy=0.7
 world.add_child(environment)
 var light=DirectionalLight.new()
 world.add_child(light)
 light.rotation_degrees=Vector3(-45,-30,0)
 light.light_energy=1.0
 light.shadow_enabled=true
 var ground=MeshInstance.new()
 var plane=PlaneMesh.new()
 plane.size=Vector2(60,100)
 ground.mesh=plane
 var mat=SpatialMaterial.new()
 mat.albedo_color=Color(0.09,0.32,0.13)
 ground.material_override=mat
 world.add_child(ground)
 for i in range(16):
  var stripe=MeshInstance.new()
  var mesh=CubeMesh.new()
  mesh.size=Vector3(60,0.006,0.055)
  stripe.mesh=mesh
  stripe.translation=Vector3(0,0.004,i*4-8)
  var white=SpatialMaterial.new()
  white.albedo_color=Color(0.65,0.78,0.63)
  stripe.material_override=white
  world.add_child(stripe)
 camera=Camera.new()
 camera.fov=38
 world.add_child(camera)
 camera.current=true
 var layer=CanvasLayer.new()
 get_root().add_child(layer)
 caption=Label.new()
 caption.rect_position=Vector2(24,24)
 var font=DynamicFont.new()
 font.font_data=load("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
 font.size=26
 caption.add_font_override("font",font)
 layer.add_child(caption)
 var directory=Directory.new()
 directory.make_dir_recursive("res://Logs/reference-match-frames")
func _idle(_delta):
 if frame>0:
  var picture=get_root().get_texture().get_data()
  picture.flip_y()
  picture.save_png("res://Logs/reference-match-frames/frame-%03d.png"%(frame-1))
 if frame>=TOTAL:
  print("REFERENCE_MATCH_PREVIEW_READY")
  quit()
  return
 var t: float=frame/FPS
 var speed: float=4.4
 athlete.locomotion.actual_speed=speed
 athlete.locomotion.sprint_requested=false
 athlete.animate(1.0/FPS,Vector3(0,0,1))
 var cycle: float=athlete.locomotion.phase*TAU
 # Weight transfer through pelvis, counter-rotating rib cage, stable gaze.
 athlete._pose("spine05",Vector3(0.01,cos(cycle)*0.075,sin(cycle)*0.025))
 athlete._pose("spine03",Vector3(-0.035,-cos(cycle)*0.07,-sin(cycle)*0.018))
 athlete._pose("spine02",Vector3(-0.04,-cos(cycle)*0.07,-sin(cycle)*0.012))
 athlete._pose("neck01",Vector3(0.035,cos(cycle)*0.035,0))
 athlete._pose("head",Vector3(0.025,cos(cycle)*0.025,0))
 athlete.rig.rotation.x=0.23
 athlete.rig.translation.x=sin(cycle)*0.018
 athlete.rig.translation.y=-1.0-athlete.locomotion.hip_drop+0.018*cos(cycle*2)
 athlete.translation.z=t*speed
 # Keep the lower planted boot on the ground while the other foot swings.
 athlete.translation.y=1.0
 var floor_y:=100.0
 for side in ["L","R"]:
  var leg_cycle: float=fposmod(athlete.locomotion.phase+(0.5 if side=="R" else 0.0),1.0)
  if leg_cycle>=athlete.locomotion.stance_fraction:continue
  var foot: Transform=athlete.skeleton.get_bone_global_pose(athlete.skeleton.find_bone("foot."+side))
  var rest: Transform=athlete.rest_global[athlete.skeleton.find_bone("foot."+side)]
  var sole: Vector3=foot.xform(rest.affine_inverse().xform(Vector3(rest.origin.x,0.0,0.02)))
  floor_y=min(floor_y,athlete.skeleton.global_transform.xform(sole).y)
 if floor_y<99.0:athlete.translation.y-=floor_y
 # Place the right-foot touch at late swing; between touches the ball rolls
 # forward with a decelerating offset. This is an authored visual study.
 var right_cycle: float=fposmod(athlete.locomotion.phase+0.5,1.0)
 var since_touch: float=fposmod(right_cycle-0.96,1.0)
 var toe_rest: Transform=athlete.rest_global[athlete.skeleton.find_bone("foot.R")]
 var contact_x: float=toe_rest.origin.x
 ball.translation=Vector3(contact_x,0.18,athlete.translation.z+0.66+0.30*since_touch*(1.0-since_touch))
 ball.rotation.x=ball.translation.z/0.18
 var side_view: bool=frame<96
 var offset:=Vector3(4.5,2.2,1.0) if side_view else Vector3(3.3,2.1,3.4)
 camera.translation=Vector3(0,0,athlete.translation.z)+offset
 camera.look_at(Vector3(0,1.0,athlete.translation.z),Vector3.UP)
 caption.text="REFERENCE DRIBBLE STUDY | "+("SIDE" if side_view else "THREE-QUARTER")
 frame+=1
