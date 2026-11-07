extends Spatial
# Original stadium geometry; no third-party stadium artwork embedded.
var materials := {}
func box(position: Vector3, size: Vector3, color: Color):
	var mesh := MeshInstance.new()
	var shape := CubeMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.translation = position
	var key := color.to_html()
	if not materials.has(key):
		var material := SpatialMaterial.new()
		material.albedo_color = color
		material.roughness = 0.9
		materials[key] = material
	mesh.material_override = materials[key]
	add_child(mesh)
	return mesh
func _ready():
	var environment := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode = Environment.BG_COLOR
	settings.background_color = Color(0.38, 0.56, 0.72)
	settings.ambient_light_color = Color(0.86, 0.91, 1)
	settings.ambient_light_energy = 0.75
	environment.environment = settings
	add_child(environment)
	var sunlight := DirectionalLight.new()
	sunlight.rotation_degrees = Vector3(-55, -32, 0)
	sunlight.light_color = Color(1, 0.94, 0.83)
	sunlight.light_energy = 1.10
	add_child(sunlight)
	var ground := StaticBody.new()
	add_child(ground)
	var collision := CollisionShape.new()
	var shape := BoxShape.new()
	shape.extents = Vector3(35, 0.15, 53.5)
	collision.shape = shape
	collision.translation.y = -0.15
	ground.add_child(collision)
	var pitch = box(Vector3(0,-0.06,0),Vector3(68,0.12,105),Color(0.1,0.35,0.12))
	var grass := ShaderMaterial.new()
	grass.shader = load("res://assets/stadium/grass.shader")
	pitch.material_override = grass
	# All ground markings are filtered in grass.shader.
	for side in [-1,1]:
		for tier in range(10):
			box(Vector3(side*(39+tier*1.1),0.4+tier*0.8,0),Vector3(1.2,0.65,118),Color(0.19,0.25,0.32))
			box(Vector3(0,0.4+tier*0.8,side*(58+tier*1.1)),Vector3(98,0.65,1.2),Color(0.19,0.25,0.32))
		for z in [-44,-22,0,22,44]:
			for tier in range(10):
				box(Vector3(side*(39+tier*1.1),0.79+tier*0.8,z),Vector3(1.12,0.1,2),Color(0.72,0.76,0.79))
		box(Vector3(side*48,12,0),Vector3(22,0.45,125),Color(0.35,0.41,0.47))
		box(Vector3(0,12,side*67),Vector3(100,0.45,18),Color(0.35,0.41,0.47))
		for z in [-52,-26,0,26,52]:
			box(Vector3(side*54,6,z),Vector3(0.4,12,0.4),Color(0.66,0.7,0.73))
		box(Vector3(side*36,0.5,0),Vector3(0.18,1,108),Color(0.04,0.13,0.28))
		box(Vector3(0,0.5,side*55),Vector3(70,1,0.18),Color(0.04,0.13,0.28))
		for z in range(-48,49,12):
			box(Vector3(side*35.88,0.55,z),Vector3(0.03,0.35,5),Color(0.1,0.8,0.75))
	_build_crowd()
func _build_crowd():
	var transforms := []
	var colors := []
	var palette := [Color(0.15,0.3,0.65),Color(0.8,0.85,0.9),Color(0.6,0.15,0.17),Color(0.18,0.2,0.25),Color(0.78,0.6,0.35)]
	for side in [-1,1]:
		for row in range(10):
			for seat in range(140):
				var z := -57.0+seat*0.82
				if abs(fposmod(z+55,22)-11)<1.2:
					continue
				transforms.append(Transform(Basis.IDENTITY,Vector3(side*(39+row*1.1),1.1+row*0.8,z)))
				colors.append(palette[(seat*13+row*7)%palette.size()])
			for seat in range(112):
				transforms.append(Transform(Basis.IDENTITY,Vector3(-46+seat*0.82,1.1+row*0.8,side*(58+row*1.1))))
				colors.append(palette[(seat*11+row*3)%palette.size()])
	var crowd := MultiMeshInstance.new()
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.color_format = MultiMesh.COLOR_8BIT
	var person := CubeMesh.new()
	person.size = Vector3(0.35,0.65,0.28)
	batch.mesh = person
	batch.instance_count = transforms.size()
	for i in range(transforms.size()):
		batch.set_instance_transform(i,transforms[i])
		batch.set_instance_color(i,colors[i])
	crowd.multimesh = batch
	var material := SpatialMaterial.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 1
	crowd.material_override = material
	add_child(crowd)
