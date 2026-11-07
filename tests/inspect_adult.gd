extends SceneTree
func _init():
	var model = load("res://assets/players/adult/athlete.glb").instance()
	get_root().add_child(model)
	inspect(model)
	quit()
func inspect(node):
	if node is Skeleton:
		print("SKELETON: ", node.get_path(), " bones ", node.get_bone_count())
		for i in range(node.get_bone_count()):
			print(i, " ", node.get_bone_name(i), " parent ", node.get_bone_parent(i), " rest ", node.get_bone_rest(i))
	if node is MeshInstance:
		print("MESH: ", node.get_path(), " AABB ", node.get_aabb(), " transform ", node.global_transform, " surfaces ", node.mesh.get_surface_count())
		var vertices = node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var low := Vector3(INF, INF, INF)
		var high := Vector3(-INF, -INF, -INF)
		for point in vertices:
			low.x = min(low.x, point.x)
			low.y = min(low.y, point.y)
			low.z = min(low.z, point.z)
			high.x = max(high.x, point.x)
			high.y = max(high.y, point.y)
			high.z = max(high.z, point.z)
		print("RAW VERTEX BOUNDS ", low, " ", high)
	for child in node.get_children():
		inspect(child)



