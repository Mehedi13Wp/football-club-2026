extends Control
var kit_color:=Color(0.12,0.5,1)
var viewport: Viewport
var athlete
var clock:=0.0
func _ready():
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 viewport=Viewport.new()
 viewport.size=Vector2(460,520)
 viewport.own_world=true
 viewport.transparent_bg=true
 viewport.render_target_v_flip=true
 viewport.render_target_update_mode=Viewport.UPDATE_ONCE
 add_child(viewport)
 var world=Spatial.new()
 viewport.add_child(world)
 var environment=WorldEnvironment.new()
 environment.environment=Environment.new()
 environment.environment.background_mode=Environment.BG_COLOR
 environment.environment.background_color=Color(0,0,0,0)
 environment.environment.ambient_light_color=Color(0.86,0.93,1)
 environment.environment.ambient_light_energy=0.85
 world.add_child(environment)
 var light=DirectionalLight.new()
 light.rotation_degrees=Vector3(-35,-30,0)
 light.light_energy=1.15
 world.add_child(light)
 athlete=load("res://scripts/player_visual.gd").new()
 world.add_child(athlete)
 athlete.translation=Vector3(0,1.35,0)
 athlete.scale=Vector3.ONE*1.35
 athlete.setup(kit_color,10)
 athlete.locomotion=load("res://scripts/football_gait.gd").new()
 athlete.rotation.y=-0.3
 athlete.animate(0,Vector3.ZERO)
 var ball=MeshInstance.new()
 var mesh=SphereMesh.new()
 mesh.radius=0.153
 mesh.height=0.306
 mesh.radial_segments=24
 mesh.rings=12
 ball.mesh=mesh
 ball.translation=Vector3(0.55,0.153,0.35)
 var material=ShaderMaterial.new()
 var shader=Shader.new()
 shader.code="shader_type spatial;void fragment(){vec2 p=fract(UV*vec2(6.0,3.0))-vec2(0.5);ALBEDO=mix(vec3(0.035),vec3(0.93),smoothstep(0.21,0.24,length(p)));ROUGHNESS=1.0;}"
 material.shader=shader
 ball.material_override=material
 world.add_child(ball)
 var camera=Camera.new()
 world.add_child(camera)
 camera.translation=Vector3(3.2,1.8,5.2)
 camera.fov=30
 camera.look_at(Vector3(0,1.18,0),Vector3.UP)
 camera.current=true
 var picture=TextureRect.new()
 picture.rect_size=rect_size
 picture.expand=true
 picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 picture.texture=viewport.get_texture()
 picture.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(picture)
func _process(delta):
 clock+=delta
 if clock<1.0/30:return
 if is_instance_valid(athlete):athlete.animate(min(clock,0.1),Vector3.ZERO)
 if is_instance_valid(viewport):viewport.render_target_update_mode=Viewport.UPDATE_ONCE
 clock=0
func stop():
 set_process(false)
 if is_instance_valid(viewport):viewport.render_target_update_mode=Viewport.UPDATE_DISABLED
func _exit_tree():stop()
