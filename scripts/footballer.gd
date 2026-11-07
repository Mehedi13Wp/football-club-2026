extends KinematicBody
var team := 0
var ai_role := "hold"
var decision_cooldown := 0.0
var number := 1
var keeper := false
var home := Vector3.ZERO
var facing := Vector3(0, 0, -1)
var marker: MeshInstance
var selection_arrow: MeshInstance
var velocity := Vector3.ZERO
var actual_speed := 0.0
var last_motion := Vector3.ZERO
var visual: Spatial

func setup(side: int, shirt: int, start: Vector3, goalie: bool):
	team = side
	number = shirt
	keeper = goalie
	home = start
	translation = home
	facing = Vector3(0, 0, -1 if team == 0 else 1)
	collision_layer = 1
	collision_mask = 1
	var shape := CapsuleShape.new()
	shape.radius = 0.35
	shape.height = 1.8
	var collision := CollisionShape.new()
	collision.shape = shape
	add_child(collision)
	var color := Color(0.12, 0.5, 1) if team == 0 else Color(0.07, 0.10, 0.16)
	if side==0 and Club.profile.get("name","")!="":color=Club.KITS[Club.profile.kit]
	if keeper:
		color = Color(1, 0.82, 0.1) if team == 0 else Color(0.7, 0.25, 0.95)
	visual = load("res://scripts/player_visual.gd").new()
	add_child(visual)
	visual.setup(color, number)
	if keeper:visual.setup_keeper()
	# Slight readability boost; keep boots on the pitch and physics dimensions stable.
	visual.scale = Vector3.ONE * preload("res://scripts/match_config.gd").PLAYER_VISUAL_SCALE
	visual.translation.y = visual.scale.y - 1.0
	visual.locomotion = load("res://scripts/football_gait.gd").new()
	visual.locomotion.model_scale = visual.scale.x
	# Each athlete keeps an independent step phase, including the entrance.
	visual.locomotion.phase = fposmod(number*0.381966+team*0.23,1.0)
	var outline := SurfaceTool.new()
	outline.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(48):
		var a := i * TAU / 48
		var b := (i + 1) * TAU / 48
		var inner_a := Vector3(cos(a) * 0.55, 0, sin(a) * 0.55)
		var outer_a := Vector3(cos(a) * 0.62, 0, sin(a) * 0.62)
		var inner_b := Vector3(cos(b) * 0.55, 0, sin(b) * 0.55)
		var outer_b := Vector3(cos(b) * 0.62, 0, sin(b) * 0.62)
		for point in [inner_a, outer_a, outer_b, inner_a, outer_b, inner_b]:
			outline.add_normal(Vector3.UP)
			outline.add_vertex(point)
	marker = _mesh(outline.commit(), Vector3(0, -0.94, 0), Color(1, 0.9, 0.1))
	marker.material_override.params_cull_mode = SpatialMaterial.CULL_DISABLED
	marker.material_override.flags_unshaded = true
	marker.visible = false
	var arrow := CylinderMesh.new()
	arrow.top_radius = 0.2
	arrow.bottom_radius = 0
	arrow.height = 0.3
	selection_arrow = _mesh(arrow, Vector3(0, 1.9, 0), Color(0.1, 1, 0.65))
	selection_arrow.material_override.flags_unshaded = true
	selection_arrow.visible = false

func _mesh(mesh: Mesh, position: Vector3, color: Color) -> MeshInstance:
	var visual := MeshInstance.new()
	visual.mesh = mesh
	visual.translation = position
	var material := SpatialMaterial.new()
	material.albedo_color = color
	visual.material_override = material
	add_child(visual)
	return visual

func run(direction: Vector3, speed: float, delta := 1.0/60.0):
 var desired: Vector3=direction.limit_length(1)*speed
 var acceleration:=28.0 if desired.length()<0.1 else 14.0
 velocity=velocity.move_toward(desired,acceleration*delta)
 velocity=move_and_slide(velocity,Vector3.UP)
 actual_speed=velocity.length()
 last_motion=velocity/max(speed,0.01)
 if visual.locomotion!=null:
  visual.locomotion.sprint_requested=speed>=6.0 and actual_speed>4.8
  visual.locomotion.actual_speed=actual_speed
 if actual_speed>0.15:facing=velocity.normalized()
 translation.x=clamp(translation.x,-33.3,33.3)
 translation.z=clamp(translation.z,-51.8,51.8)
 translation.y=1

func selected(value: bool):
	marker.visible = value
	selection_arrow.visible = value

func _process(delta):
	if (get_parent().get("intro") != null and get_parent().intro.active) or get_parent().paused or (get_parent().get("replay") != null and get_parent().replay.active):
		return
	if is_instance_valid(visual):
		if keeper:
			var game=get_parent()
			var offset: Vector3=game.ball.translation-translation
			offset.y=0
			visual.keeper_focus=offset.normalized()
			var alert: float=1.0 if offset.length()<28.0 and game.ball_owner!=self else 0.0
			visual.keeper_ready=lerp(visual.keeper_ready,alert,1.0-exp(-delta*6.0))
		visual.animate(delta, last_motion)

func play_kick():
	visual.kick()


