extends Spatial
const SHARED_MESHES = {}
const ATHLETE_SCENE=preload("res://assets/players/adult/athlete-mobile.glb")
const ART=preload("res://scripts/player_art.gd")
var face_detail: MeshInstance
var body_materials:=[]
var detail_clock:=0.0
var arms = preload("res://scripts/football_arms.gd").new()
var bone_cache := {}
var pose_axes := {}
var finger_joints := []
var finger_curl := -1.0
var rig: Spatial
var skeleton: Skeleton
var rest_global := []
var locomotion: Reference
var phase := 0.0
var gait_weight := 0.0
var breath_phase := 0.0
var throwing := 0.0
var keeper_focus:=Vector3.ZERO
var keeper_ready:=0.0
var keeper_reaching:=false
var keeper_holding:=false
var keeper_ball_target:=Vector3.ZERO
var keeper_jump_height:=0.0
var keeper_release_left:=0.0
var keeper_release_target:=Vector3.ZERO
var turn_lean:=0.0
var moving := 0.0
var save_left := 0.0
var save_side := 0.0
var save_height := 0.0
var kick_left := 0.0
var animation_state := "idle"
var shirt_number := 10
var skin_color := Color(0.66,0.43,0.28)
var shirt_color := Color(0.1, 0.5, 1)

func setup(color: Color, number := 10):
	shirt_color = color
	shirt_number = number
	var skins := [Color(0.72,0.49,0.34),Color(0.43,0.25,0.16),Color(0.85,0.64,0.47),Color(0.57,0.36,0.23)]
	skin_color = skins[number % skins.size()]
	rig = ATHLETE_SCENE.instance()
	add_child(rig)
	rig.translation.y = -1.0
	skeleton = rig.get_node("base_male_bodyrig/Skeleton")
	for i in range(skeleton.get_bone_count()):
		var transform: Transform = skeleton.get_bone_rest(i)
		var parent := skeleton.get_bone_parent(i)
		if parent >= 0:
			transform = rest_global[parent] * transform
		rest_global.append(transform)
	for side in ["L","R"]:
		for digit in range(2,6):
			for joint in range(1,4):
				var index := skeleton.find_bone("finger%d-%d.%s" % [digit,joint,side])
				if index < 0:continue
				var axis := Vector3(0,-1 if side=="L" else 1,0)
				finger_joints.append({"index":index,"axis":rest_global[index].basis.inverse().xform(axis).normalized()})
	for child in skeleton.get_children():
		if child is MeshInstance:
			_apply_kit(child)
	_add_boot("foot.L", 0.095)
	_add_boot("foot.R", -0.095)
	_add_face_detail()
	_add_hair(number)
	animate(0, Vector3.ZERO)

func _apply_kit(instance: MeshInstance):
	var source: Mesh = instance.mesh
	var key := "kit/"+str(instance.name)
	if SHARED_MESHES.has(key):
		instance.mesh = SHARED_MESHES[key]
	else:
		var coloured := ArrayMesh.new()
		for surface in range(source.get_surface_count()):
			var arrays := source.surface_get_arrays(surface)
			if instance.name.find("high-poly")<0:arrays=ART.weld_body(arrays)
			var positions: PoolVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PoolVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var vertex_index := 0
			var regions := PoolVector2Array()
			var rest_colors:=PoolColorArray()
			for point in positions:
				rest_colors.append(Color((point.x+0.65)/1.3,point.y/1.9,(point.z+0.2)/0.7,1))
				var region := 1
				var arm=Vector2(abs(point.x)-0.203573,point.y-1.428956)
				var sleeve: float=arm.dot(Vector2(0.170015,-0.197051))/0.06772
				if point.y>1.0 and point.y<1.515 and abs(point.x)<0.42 and (abs(point.x)<0.21 or sleeve<0.65):region=0
				if point.y>1.485 and abs(point.x)<0.065:region=1
				if point.y>0.7 and point.y<=1.0 and abs(point.x)<0.3:region=3
				if point.y>0.16 and point.y<0.49:region=4
				if point.y<=0.16:region=2
				if instance.name.find("high-poly")>=0:region=5
				if region==0 or region==3:
					var edge: float=min(clamp((point.y-(1.0 if region==0 else 0.7))/0.05,0,1),clamp(((1.515 if region==0 else 1.0)-point.y)/0.05,0,1))
					if region==0 and abs(point.x)>0.21:edge*=clamp((0.65-sleeve)/0.09,0,1)
					positions[vertex_index]=point+normals[vertex_index]*(0.018 if region==0 else 0.026)*edge
				regions.append(Vector2(region,sleeve))
				vertex_index+=1
			arrays[Mesh.ARRAY_COLOR]=rest_colors
			arrays[Mesh.ARRAY_VERTEX] = positions
			arrays[Mesh.ARRAY_TEX_UV2] = regions
			coloured.add_surface_from_arrays(source.surface_get_primitive_type(surface), arrays, [], 0)
		SHARED_MESHES[key] = coloured
		instance.mesh = coloured

	var material := ShaderMaterial.new()
	material.shader=load("res://assets/players/athlete_kit.shader")
	material.set_shader_param("shirt", shirt_color)
	material.set_shader_param("skin",skin_color)
	material.set_shader_param("shirt_number",float(shirt_number))
	material.set_shader_param("number_atlas",load("res://assets/players/jersey-numbers.png"))
	body_materials.append(material)
	instance.material_override = material

func _add_face_detail():
	face_detail=MeshInstance.new()
	face_detail.name="FaceDetail"
	face_detail.mesh=ART.head_mesh(skeleton)
	face_detail.skeleton=NodePath("..")
	var material=body_materials[0].duplicate()
	material.set_shader_param("head_only",true)
	face_detail.material_override=material
	skeleton.add_child(face_detail)
	face_detail.visible=false
func _add_hair(number: int):
	var hair=MeshInstance.new()
	hair.mesh=ART.hair_mesh(number%3,skeleton.get_node("base_male_body").mesh)
	var material=ShaderMaterial.new()
	var shader=Shader.new()
	shader.code="shader_type spatial;uniform vec4 skin:hint_color;uniform vec4 tint:hint_color;varying vec3 p;void vertex(){p=VERTEX;}void fragment(){float front=smoothstep(0.065,0.135,p.z);float line=1.69+front*0.045-0.02*smoothstep(0.04,0.08,abs(p.x));if(p.y<line){discard;}float fade=smoothstep(line,line+0.025,p.y);ALBEDO=mix(skin.rgb*0.42,tint.rgb,fade);ROUGHNESS=0.93;SPECULAR=0.12;}"
	material.shader=shader
	material.set_shader_param("skin",skin_color)
	material.set_shader_param("tint",Color(0.028,0.022,0.018) if number%4!=0 else Color(0.12,0.065,0.031))
	hair.material_override=material
	var attachment=BoneAttachment.new()
	attachment.bone_name="head"
	skeleton.add_child(attachment)
	hair.transform=rest_global[skeleton.find_bone("head")].affine_inverse()
	attachment.add_child(hair)
func _update_face_detail(delta: float):
	detail_clock-=delta
	if detail_clock>0 or not is_instance_valid(face_detail) or not is_inside_tree():return
	var camera=get_viewport().get_camera()
	if camera==null:return
	detail_clock=0.2
	var distance: float=global_transform.origin.distance_to(camera.global_transform.origin)
	var enabled: bool=distance<(15.0 if face_detail.visible else 13.0)
	face_detail.visible=enabled
	for material in body_materials:material.set_shader_param("high_detail",enabled)

func _add_boot(bone_name: String, side: float):
	var index:=skeleton.find_bone(bone_name)
	var attachment:=BoneAttachment.new()
	attachment.bone_name=bone_name
	skeleton.add_child(attachment)
	var boot:=Spatial.new()
	attachment.add_child(boot)
	boot.transform=rest_global[index].affine_inverse()*Transform(Basis.IDENTITY,Vector3(rest_global[index].origin.x,0.05,0.065))
	if SHARED_MESHES.has("boot"):
		_combined_boot(boot)
		return
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings:=[[-0.12,0.035,0.11],[-0.08,0.048,0.11],[0.0,0.054,0.075],[0.08,0.055,0.038],[0.14,0.041,0.025],[0.155,0.008,0.008]]
	for row in range(rings.size()-1):
		for col in range(16):
			var points:=[]
			for pair in [[row,col],[row+1,col],[row+1,col+1],[row,col+1]]:
				var ring: Array=rings[pair[0]]
				var angle: float=pair[1]*TAU/16.0
				var y: float=sin(angle)*float(ring[2]) if sin(angle)>0 else sin(angle)*0.032
				points.append(Vector3(cos(angle)*float(ring[1]),y,float(ring[0])))
			for vertex in [points[0],points[2],points[1],points[0],points[3],points[2]]:tool.add_vertex(vertex)
	tool.generate_normals()
	tool.index()
	var shell:=MeshInstance.new()
	shell.mesh=tool.commit()
	var material:=SpatialMaterial.new()
	material.albedo_color=Color(0.025,0.03,0.04)
	material.roughness=0.52
	material.params_cull_mode=SpatialMaterial.CULL_DISABLED
	shell.material_override=material
	boot.add_child(shell)
	var collar:=MeshInstance.new()
	var cuff:=CylinderMesh.new()
	cuff.radial_segments=12
	cuff.top_radius=0.032
	cuff.bottom_radius=0.041
	cuff.height=0.06
	collar.mesh=cuff
	collar.translation=Vector3(0,0.085,-0.05)
	collar.material_override=material
	boot.add_child(collar)
	_boot_part(boot,Vector3(0.054,0.008,0.137),Vector3(0,-0.033,0.018),Color(0.12,0.14,0.17))
	for row in range(5):
		_boot_part(boot,Vector3(0.026,0.0025,0.002),Vector3(0,0.095-row*0.0075,-0.035+row*0.016),Color(0.85,0.88,0.92))
	for x in [-0.036,0.036]:
		for z in [-0.075,0.035,0.105]:
			var stud:=MeshInstance.new()
			var cylinder:=CylinderMesh.new()
			cylinder.radial_segments=6
			cylinder.top_radius=0.007
			cylinder.bottom_radius=0.006
			cylinder.height=0.012
			stud.mesh=cylinder
			stud.translation=Vector3(x,-0.043,z)
			stud.material_override=material
			boot.add_child(stud)
	_boot_part(boot,Vector3(0.003,0.012,0.055),Vector3(-0.05,0.004,0.035),Color(0.1,0.5,0.9))
	_combined_boot(boot)

func _boot_part(parent: Spatial, size: Vector3, position: Vector3, color: Color):
	var part := MeshInstance.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	part.mesh = mesh
	part.scale = size
	part.translation = position
	var material := SpatialMaterial.new()
	material.albedo_color = color
	material.roughness = 0.55
	part.material_override = material
	parent.add_child(part)

func _combined_boot(boot: Spatial):
	if not SHARED_MESHES.has("boot"):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part in boot.get_children():
			var arrays: Array = part.mesh.surface_get_arrays(0)
			var vertices: PoolVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PoolVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var indices: PoolIntArray = arrays[Mesh.ARRAY_INDEX]
			for index in indices:
				tool.add_color(part.material_override.albedo_color)
				tool.add_normal((part.transform.basis.inverse().transposed().xform(normals[index])).normalized())
				tool.add_vertex(part.transform.xform(vertices[index]))
			part.free()
		tool.index()
		SHARED_MESHES["boot"] = tool.commit()
	var merged := MeshInstance.new()
	merged.mesh = SHARED_MESHES["boot"]
	var material := SpatialMaterial.new()
	material.vertex_color_use_as_albedo = true
	material.params_cull_mode = SpatialMaterial.CULL_DISABLED
	material.roughness = 0.55
	merged.material_override = material
	boot.add_child(merged)

func save_pose(side: float, height: float):
	save_left = 1.05
	save_side = side
	save_height = height

func animate(delta: float, direction: Vector3):
	_update_face_detail(delta)
	throwing = max(0,throwing-delta)
	keeper_release_left=max(0.0,keeper_release_left-delta)
	save_left = max(0,save_left-delta)
	moving = direction.length()
	gait_weight = lerp(gait_weight, min(1.0, moving), min(1.0, delta * 9.0))
	breath_phase += delta * 2.0
	if moving > 0.05:
		phase += delta * (7.5 + gait_weight * 3.0)
		var heading: Vector3=keeper_focus if keeper_focus.length()>0.1 else direction
		var turn: float=wrapf(atan2(heading.x,heading.z)-rotation.y,-PI,PI)
		rotation.y += clamp(turn,-delta*5.0,delta*5.0)
		turn_lean=lerp(turn_lean,clamp(turn,-0.18,0.18)*gait_weight,1.0-exp(-delta*8.0))
	elif keeper_focus.length()>0.1:
		rotation.y=lerp_angle(rotation.y,atan2(keeper_focus.x,keeper_focus.z),1.0-exp(-delta*6.0))
	else:
		turn_lean=lerp(turn_lean,0.0,1.0-exp(-delta*8.0))
	if locomotion!=null:
		locomotion.travel_direction=Basis(Vector3.UP,-rotation.y).xform(direction.normalized()) if moving>0.025 else Vector3(0,0,1)
		locomotion.ready_weight=keeper_ready
	arms.ready_weight=keeper_ready
	arms.save_weight=0.0
	arms.hand_targets.clear()
	keeper_jump_height=0.0
	rig.rotation.x = 0.0
	rig.translation.x = 0.0
	rig.translation.z = 0.0
	_pose("spine05",Vector3.ZERO)
	_pose("spine03",Vector3.ZERO)
	_pose("neck01",Vector3.ZERO)
	_pose("head",Vector3.ZERO)
	kick_left = max(0, kick_left - delta)
	var stride := sin(phase) * gait_weight
	rig.translation.y = -1.0 + abs(sin(phase)) * gait_weight * 0.025
	_pose("spine02", Vector3(-gait_weight * 0.07, stride * 0.025, sin(breath_phase) * 0.008))
	var kick := sin((1.0 - kick_left / 0.4) * PI) if kick_left > 0 else 0.0
	animation_state = "kick" if kick_left > 0 else ("run" if moving > 0.05 else "idle")
	if locomotion == null or kick_left > 0:
		_pose("upperarm01.L", Vector3(stride * 0.4, 0, -0.32))
		_pose("upperarm01.R", Vector3(-stride * 0.4, 0, 0.32))
		_pose("lowerarm01.L", Vector3(-0.18, 0, 0))
		_pose("lowerarm01.R", Vector3(-0.18, 0, 0))
		_pose("upperleg01.L", Vector3(-stride * 0.55, 0, 0))
		_pose("upperleg01.R", Vector3(stride * 0.55 - kick * 1.0, 0, 0))
		_pose("lowerleg01.L", Vector3(max(0, stride) * 0.75, 0, 0))
		_pose("lowerleg01.R", Vector3(max(0, -stride) * 0.75 + kick * 0.2, 0, 0))

	if locomotion != null and kick_left <= 0:
		locomotion.apply(skeleton, rest_global, delta, moving)

	if kick_left <= 0:
		var cycle := phase
		if locomotion != null:
			cycle = locomotion.phase * TAU
		var walk_weight: float=clamp((locomotion.actual_speed-1.8)/2.6,0,1) if locomotion!=null else gait_weight
		var arm_stride: float = cos(cycle) * gait_weight
		_pose("spine02",Vector3(-lerp(0.025,0.09,walk_weight)*gait_weight,arm_stride*0.045+sin(breath_phase)*0.006,-turn_lean))
		var pace: float=locomotion.actual_speed if locomotion!=null else moving*4.4
		var sprint: bool=locomotion.sprint_requested if locomotion!=null else false
		var body_weight: float=gait_weight*walk_weight*(1.0-keeper_ready)
		if save_left>0 or throwing>0:body_weight=0.0
		_pose("spine05",Vector3(0.01,cos(cycle)*0.075,sin(cycle)*0.025)*body_weight)
		_pose("spine03",Vector3(-0.035,-cos(cycle)*0.07,-sin(cycle)*0.018)*body_weight)
		_pose("spine02",Vector3(-0.04*body_weight,-cos(cycle)*0.07*body_weight,-turn_lean-sin(cycle)*0.012*body_weight))
		_pose("neck01",Vector3(0.035,cos(cycle)*0.035,0)*body_weight)
		_pose("head",Vector3(0.025,cos(cycle)*0.025,0)*body_weight)
		rig.rotation.x=0.23*body_weight
		rig.translation.x=sin(cycle)*0.018*body_weight
		arms.apply(skeleton,rest_global,cycle/TAU,gait_weight,pace,sprint)
		var curl := 0.55 + gait_weight*0.10
		if abs(curl-finger_curl)>0.015:
			finger_curl=curl
			for joint in finger_joints:
				skeleton.set_bone_pose(joint.index,Transform(Basis(joint.axis,curl),Vector3.ZERO))
		if locomotion != null:
			rig.translation.y = -1.0 - locomotion.hip_drop
			if body_weight>0.05:
				var floor_y:=100.0
				for side in ["L","R"]:
					var leg_cycle: float=fposmod(locomotion.phase+(0.5 if side=="R" else 0.0),1.0)
					if leg_cycle>=locomotion.stance_fraction:continue
					var foot_index:=skeleton.find_bone("foot."+side)
					var foot: Transform=skeleton.get_bone_global_pose(foot_index)
					var rest: Transform=rest_global[foot_index]
					var sole: Vector3=foot.xform(rest.affine_inverse().xform(Vector3(rest.origin.x,0,0.02)))
					floor_y=min(floor_y,rig.transform.xform(skeleton.transform.xform(sole)).y)
				if floor_y<99.0:rig.translation.y+=(-1.0-floor_y)*body_weight

	if kick_left > 0 and save_left <= 0:
		arms.apply(skeleton,rest_global,phase/TAU,0.5,2.5,false)
	if save_left > 0:
		var elapsed: float=1.05-save_left
		var reach: float=smoothstep(0.0,0.16,elapsed)*(1.0-smoothstep(0.50,1.05,elapsed))
		var low: float=clamp((1.8-save_height)/1.2,0,1)
		var smother: float=clamp((0.8-save_height)/0.65,0,1)
		var jump: float=sin(PI*clamp((elapsed-0.06)/0.60,0,1))
		keeper_jump_height=max(0.0,jump)*clamp((save_height-1.65)*0.65,0,0.50)
		var dive: float=abs(save_side)*reach
		rig.rotation.z=-save_side*reach*0.85
		rig.rotation.x=reach*(0.12+low*0.26+smother*0.35)
		var pivot:=Vector3(0,0.92,0)
		rig.translation+=pivot-rig.transform.basis.xform(pivot)
		rig.translation.x+=save_side*reach*0.45
		rig.translation.y+=keeper_jump_height-low*reach*0.45-smother*reach*0.30
		rig.translation.z+=reach*(0.12+smother*0.45)
		_pose("spine02",Vector3((0.12+smother*0.30)*reach,0,-save_side*reach*0.12))
		_pose("upperleg01.L",Vector3(-jump*0.25-low*reach*0.45-smother*reach*0.50,0,-dive*0.1))
		_pose("upperleg01.R",Vector3(-jump*0.40-low*reach*0.60-smother*reach*0.55,0,dive*0.12))
		_pose("lowerleg01.L",Vector3(jump*0.52+low*reach*0.85+smother*reach*0.80,0,0))
		_pose("lowerleg01.R",Vector3(jump*0.72+low*reach*1.05+smother*reach*0.85,0,0))
		# Feet never pass through the pitch during landing/recovery.
		var minimum:=100.0
		for side in ["L","R"]:
			minimum=min(minimum,skeleton.to_global(skeleton.get_bone_global_pose(skeleton.find_bone("foot."+side)).origin).y)
		if minimum<0.045:rig.translation.y+=(0.045-minimum)/max(global_transform.basis.y.length(),0.01)
		arms.save_weight=reach
		arms.save_side=save_side
		arms.save_height=save_height
		arms.apply(skeleton,rest_global,phase/TAU,gait_weight,0,false)
		animation_state="save"
	else:
		rig.rotation.z=lerp(rig.rotation.z,0.0,1.0-exp(-delta*10.0))

	if keeper_reaching or keeper_holding:
		# Both wrist targets surround the ball; solve elbows independently.
		var right: Vector3=global_transform.basis.x.normalized()
		for side in ["L","R"]:
			var palm: Vector3=keeper_ball_target+right*(0.13 if side=="L" else -0.13)
			arms.hand_targets[side]=skeleton.to_local(palm)
		arms.apply(skeleton,rest_global,phase/TAU,0,0,false)
		finger_curl=0.28 if keeper_holding else 0.05
		for joint in finger_joints:
			skeleton.set_bone_pose(joint.index,Transform(Basis(joint.axis,finger_curl),Vector3.ZERO))
		if keeper_holding:animation_state="keeper_hold"

	if keeper_release_left>0:
		var weight: float=keeper_release_left/0.45
		var right: Vector3=global_transform.basis.x.normalized()
		for side in ["L","R"]:
			var wrist:=skeleton.find_bone("wrist."+side)
			var current: Vector3=skeleton.to_global(skeleton.get_bone_global_pose(wrist).origin)
			var palm: Vector3=keeper_release_target+right*(0.13 if side=="L" else -0.13)
			arms.hand_targets[side]=skeleton.to_local(current.linear_interpolate(palm,weight))
		arms.apply(skeleton,rest_global,0,0,0,false)
		animation_state="keeper_release"

	if throwing>0:
		kick_left=0
		arms.save_weight=smoothstep(0.0,0.25,throwing)
		arms.save_side=0
		arms.save_height=2.8
		arms.apply(skeleton,rest_global,0,0,0,false)
		animation_state="throw"

func throw_ball():
	throwing=0.6
	kick_left=0

func _pose(bone_name: String, angles: Vector3):
	var index: int
	if bone_cache.has(bone_name):index=bone_cache[bone_name]
	else:
		index=skeleton.find_bone(bone_name)
		bone_cache[bone_name]=index
	if index < 0:
		return
	if not pose_axes.has(index):
		var inverse: Basis=rest_global[index].basis.inverse()
		pose_axes[index]=[inverse.xform(Vector3.RIGHT).normalized(),inverse.xform(Vector3.UP).normalized(),inverse.xform(Vector3(0,0,1)).normalized()]
	var basis := Basis.IDENTITY
	for axis in range(3):
		basis = basis * Basis(pose_axes[index][axis], angles[axis])
	skeleton.set_bone_pose(index, Transform(basis, Vector3.ZERO))

func kick():
	save_left = 0.0
	kick_left = 0.4



func keeper_hand_positions() -> Array:
 var hands:=[]
 for side in ["L","R"]:
  hands.append(skeleton.to_global(skeleton.get_bone_global_pose(skeleton.find_bone("wrist."+side)).origin))
 return hands
func keeper_hand_center() -> Vector3:
 var hands:=keeper_hand_positions()
 return (hands[0]+hands[1])*0.5

func setup_keeper():
 for side in ["L","R"]:
  var wrist:=skeleton.find_bone("wrist."+side)
  var finger:=skeleton.find_bone("finger3-1."+side)
  if wrist<0 or finger<0:continue
  var attachment:=BoneAttachment.new()
  attachment.bone_name="wrist."+side
  skeleton.add_child(attachment)
  var glove:=MeshInstance.new()
  var mesh:=SphereMesh.new()
  mesh.radius=0.055
  mesh.height=0.16
  mesh.radial_segments=10
  mesh.rings=4
  glove.mesh=mesh
  var material:=SpatialMaterial.new()
  material.albedo_color=Color(0.92,0.96,1)
  material.roughness=0.9
  glove.material_override=material
  attachment.add_child(glove)
  var center: Vector3=rest_global[wrist].origin.linear_interpolate(rest_global[finger].origin,0.7)
  glove.transform=rest_global[wrist].affine_inverse()*Transform(Basis.IDENTITY,center)

func release_keeper_ball(target: Vector3):
 keeper_release_target=target
 keeper_release_left=0.45
 keeper_holding=false
 keeper_reaching=false
 save_left=0.0
 kick_left=0.0
