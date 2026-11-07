extends Spatial
# Original stadium and batched low-poly spectators; no licensed stadium art.
var materials:={}
var spectator_count:=0
func box(position: Vector3,size: Vector3,color: Color,emission:=false):
 var node:=MeshInstance.new()
 var cube:=CubeMesh.new()
 cube.size=size
 node.mesh=cube
 node.translation=position
 var key:=color.to_html()+str(emission)
 if not materials.has(key):
  var material:=SpatialMaterial.new()
  material.albedo_color=color
  material.roughness=0.85
  if emission:
   material.emission_enabled=true
   material.emission=color
   material.emission_energy=0.7
  materials[key]=material
 node.material_override=materials[key]
 add_child(node)
 return node
# Two tiers separated by an open concourse; same crowd budget as the old bowl.
func row_position(row: int) -> Vector2:
 return Vector2(40+row*1.45,0.4+row*0.95) if row<4 else Vector2(49+(row-4)*1.45,8.0+(row-4)*0.95)
func _ready():
 var concrete:=Color(0.38,0.43,0.49)
 var seats:=Color(0.12,0.20,0.31)
 var fascia:=Color(0.035,0.055,0.09)
 var led:=Color(0.85,0.08,0.17)
 for side in [-1,1]:
  # Terraces, gangways and contrasting seat bands.
  for row in range(8):
   var at:=row_position(row)
   var end: float=at.x+19
   box(Vector3(side*at.x,at.y,0),Vector3(1.45,0.7,116),concrete)
   box(Vector3(0,at.y,side*end),Vector3(102,0.7,1.45),concrete)
   box(Vector3(side*at.x,at.y+0.43,0),Vector3(0.5,0.24,116),seats)
   box(Vector3(0,at.y+0.43,side*end),Vector3(102,0.24,0.5),seats)
   for z in [-48,-24,0,24,48]:
    box(Vector3(side*at.x,at.y+0.58,z),Vector3(1.45,0.12,1.65),Color(0.75,0.78,0.81))
   for x in [-40,-20,0,20,40]:
    box(Vector3(x,at.y+0.58,side*end),Vector3(1.65,0.12,1.45),Color(0.75,0.78,0.81))
  # Open concourse, VIP glazing strip and upper-tier fascia.
  box(Vector3(side*46.5,4.1,0),Vector3(4.3,0.4,117),concrete)
  box(Vector3(side*48.1,6.2,0),Vector3(0.25,2.6,116),Color(0.08,0.16,0.23))
  box(Vector3(side*48.0,7.65,0),Vector3(0.28,0.65,116),fascia)
  box(Vector3(side*47.8,7.65,0),Vector3(0.035,0.16,115),led,true)
  box(Vector3(0,4.1,side*65.5),Vector3(103,0.4,4.3),concrete)
  box(Vector3(0,6.2,side*67.1),Vector3(102,2.6,0.25),Color(0.08,0.16,0.23))
  box(Vector3(0,7.65,side*67),Vector3(102,0.65,0.28),fascia)
  box(Vector3(0,7.65,side*66.8),Vector3(101,0.16,0.035),led,true)
  # Roof and trusses use the existing roof layer, hidden by live broadcast cameras.
  box(Vector3(side*49,17.6,0),Vector3(27,0.35,124),Color(0.32,0.40,0.48)).layers=2
  box(Vector3(0,17.6,side*68),Vector3(106,0.35,26),Color(0.32,0.40,0.48)).layers=2
  for z in [-55,-28,0,28,55]:
   box(Vector3(side*60,8.8,z),Vector3(0.35,17.6,0.35),Color(0.64,0.70,0.76)).layers=2
   box(Vector3(side*48,17,z),Vector3(24,0.18,0.18),Color(0.64,0.70,0.76)).layers=2
   var diagonal=box(Vector3(side*49,15.8,z),Vector3(23,0.15,0.15),Color(0.64,0.70,0.76))
   diagonal.rotation.z=side*0.10
   diagonal.layers=2
   box(Vector3(side*37,16.8,z),Vector3(0.22,0.65,4.0),Color(0.9,0.95,1),true).layers=2
  # Low pitch-side advertising strips and safety rails, outside the touchlines.
  for z in range(-48,49,8):
   if side==-1 and abs(z)<5:continue
   box(Vector3(side*35.6,0.6,z),Vector3(0.16,1.2,7.8),fascia)
   box(Vector3(side*35.49,0.65,z),Vector3(0.03,0.22,6),led,true)
  box(Vector3(0,0.6,side*55.5),Vector3(71,1.2,0.16),fascia)
  box(Vector3(0,0.65,side*55.38),Vector3(66,0.22,0.03),led,true)
  for z in [-31,31]:
   box(Vector3(side*38.6,0.55,z),Vector3(0.16,1.1,54),concrete)
   box(Vector3(side*38.6,1.23,z),Vector3(0.09,0.09,54),Color(0.7,0.75,0.8))
  # Original geometric panel pattern, with no club/sponsor trademarks.
  for z in range(-48,49,16):
   box(Vector3(side*35.48,0.63,z),Vector3(0.035,0.5,0.35),Color.white,true)
 # Tunnel, benches and technical areas.
 box(Vector3(-38,0.025,0),Vector3(8,0.05,6),Color(0.15,0.19,0.23))
 box(Vector3(-40,3,0),Vector3(8,0.3,6),fascia)
 for z in [-3,3]:box(Vector3(-40,1.5,z),Vector3(8,3,0.3),Color(0.1,0.17,0.25))
 for z in [-13,13]:
  box(Vector3(-37.3,0.45,z),Vector3(0.8,0.55,8),seats)
  box(Vector3(-38.0,1.35,z),Vector3(0.14,1.7,8),Color(0.1,0.17,0.25))
  box(Vector3(-37.5,2.25,z),Vector3(1.5,0.12,8.5),Color(0.3,0.4,0.48))
 build_crowd()
 batch_architecture()
func make_body() -> ArrayMesh:
 var tool:=SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for spec in [[Vector3(0,0,0),Vector3(0.32,0.44,0.22)],[Vector3(-0.22,0.02,0),Vector3(0.1,0.34,0.1)],[Vector3(0.22,0.02,0),Vector3(0.1,0.34,0.1)],[Vector3(-0.09,-0.3,0.06),Vector3(0.12,0.22,0.23)],[Vector3(0.09,-0.3,0.06),Vector3(0.12,0.22,0.23)]]:
  var cube:=CubeMesh.new()
  cube.size=spec[1]
  tool.append_from(cube,0,Transform(Basis.IDENTITY,spec[0]))
 tool.index()
 return tool.commit()
func build_crowd():
 var places:=[]
 for side in [-1,1]:
  for row in range(8):
   for seat in range(128):
    var z: float=-56+seat*0.88
    if abs(fposmod(z+60,24)-12)<1.4 or (side==-1 and abs(z)<4):continue
    var at:=row_position(row)
    places.append(Vector3(side*at.x,at.y+0.85,z))
   for seat in range(108):
    var x: float=-47+seat*0.88
    if abs(fposmod(x+50,20)-10)<1.2:continue
    var at:=row_position(row)
    places.append(Vector3(x,at.y+0.85,side*(at.x+19)))
 spectator_count=places.size()
 var head:=SphereMesh.new()
 head.radius=0.105
 head.height=0.23
 head.radial_segments=8
 head.rings=2
 var shirts:=[Color(0.1,0.4,0.8),Color(0.8,0.85,0.9),Color(0.15,0.19,0.24),Color(0.65,0.2,0.18),Color(0.9,0.65,0.15)]
 var skins:=[Color(0.75,0.52,0.37),Color(0.42,0.26,0.17),Color(0.87,0.67,0.5)]
 for part in range(2):
  var source: Mesh=make_body() if part==0 else head
  var data: Array=source.surface_get_arrays(0)
  var points: PoolVector3Array=data[Mesh.ARRAY_VERTEX]
  var normals: PoolVector3Array=data[Mesh.ARRAY_NORMAL]
  var source_indices: PoolIntArray=data[Mesh.ARRAY_INDEX]
  var vertices:=PoolVector3Array()
  var out_normals:=PoolVector3Array()
  var colors:=PoolColorArray()
  var indices:=PoolIntArray()
  vertices.resize(points.size()*places.size())
  out_normals.resize(vertices.size())
  colors.resize(vertices.size())
  indices.resize(source_indices.size()*places.size())
  for i in range(places.size()):
   var position: Vector3=places[i]+Vector3(0,0.35 if part==1 else 0,0)
   var yaw: float=atan2(-position.x,-position.z)
   var basis:=Basis(Vector3.UP,yaw)
   var color: Color=shirts[(i*13)%shirts.size()] if part==0 else skins[(i*7)%skins.size()]
   var offset: int=i*points.size()
   for vertex in range(points.size()):
    vertices[offset+vertex]=basis.xform(points[vertex])+position
    out_normals[offset+vertex]=basis.xform(normals[vertex])
    colors[offset+vertex]=color
   for index in range(source_indices.size()):indices[i*source_indices.size()+index]=offset+source_indices[index]
  var arrays:=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=vertices
  arrays[Mesh.ARRAY_NORMAL]=out_normals
  arrays[Mesh.ARRAY_COLOR]=colors
  arrays[Mesh.ARRAY_INDEX]=indices
  var mesh:=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  var node:=MeshInstance.new()
  node.mesh=mesh
  var material:=SpatialMaterial.new()
  material.vertex_color_use_as_albedo=true
  material.roughness=1
  node.material_override=material
  add_child(node)

func batch_architecture():
 # Static stands/aisles/boards share a handful of draw calls instead of hundreds.
 var groups:={}
 for node in get_children():
  if not node is MeshInstance or not node.mesh is CubeMesh:continue
  var material: Material=node.material_override
  var key: String=str(material.get_instance_id())+":"+str(node.layers)
  if not groups.has(key):
   var tool:=SurfaceTool.new()
   tool.begin(Mesh.PRIMITIVE_TRIANGLES)
   groups[key]={"tool":tool,"material":material,"layers":node.layers}
  groups[key].tool.append_from(node.mesh,0,node.transform)
  remove_child(node)
  node.queue_free()
 for group in groups.values():
  var node:=MeshInstance.new()
  node.mesh=group.tool.commit()
  node.material_override=group.material
  node.layers=group.layers
  add_child(node)
