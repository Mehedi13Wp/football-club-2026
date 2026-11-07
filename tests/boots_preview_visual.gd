extends "res://scripts/player_visual.gd"
# Preview only: no production actor references this variant.
func _add_boot(bone_name: String, side: float):
 var index:=skeleton.find_bone(bone_name)
 var attachment:=BoneAttachment.new()
 attachment.bone_name=bone_name
 skeleton.add_child(attachment)
 var boot:=Spatial.new()
 attachment.add_child(boot)
 boot.transform=rest_global[index].affine_inverse()*Transform(Basis.IDENTITY,Vector3(rest_global[index].origin.x,0.05,0.065))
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
 var shell:=MeshInstance.new()
 shell.mesh=tool.commit()
 var material:=SpatialMaterial.new()
 material.albedo_color=Color(0.025,0.03,0.04)
 material.roughness=0.62
 material.params_cull_mode=SpatialMaterial.CULL_DISABLED
 shell.material_override=material
 boot.add_child(shell)
 var collar:=MeshInstance.new()
 var cuff:=CylinderMesh.new()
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
   cylinder.top_radius=0.007
   cylinder.bottom_radius=0.006
   cylinder.height=0.012
   stud.mesh=cylinder
   stud.translation=Vector3(x,-0.043,z)
   stud.material_override=material
   boot.add_child(stud)
 _boot_part(boot,Vector3(0.003,0.012,0.055),Vector3(-0.05,0.004,0.035),Color(0.1,0.5,0.9))

