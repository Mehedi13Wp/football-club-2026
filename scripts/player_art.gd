extends Reference
const CACHE={}
static func head_mesh(target: Skeleton,path: String="res://assets/players/adult/athlete.glb") -> ArrayMesh:
 var key="head/"+path
 if CACHE.has(key):return CACHE[key]
 var scene
 var skeleton: Skeleton=target
 if ResourceLoader.exists(path):
  var packed=load(path)
  if packed!=null:
   scene=packed.instance()
   skeleton=scene.get_node("base_male_bodyrig/Skeleton")
 var out=[]
 out.resize(Mesh.ARRAY_MAX)
 var positions=PoolVector3Array()
 var normals=PoolVector3Array()
 var uv=PoolVector2Array()
 var bones=PoolIntArray()
 var weights=PoolRealArray()
 var indices=PoolIntArray()
 for part in skeleton.get_children():
  if not part is MeshInstance or part.name!="base_male_body":continue
  for surface in range(part.mesh.get_surface_count()):
   var arrays=part.mesh.surface_get_arrays(surface)
   var remap={}
   var points: PoolVector3Array=arrays[Mesh.ARRAY_VERTEX]
   var source_indices: PoolIntArray=arrays[Mesh.ARRAY_INDEX]
   for triangle in range(0,source_indices.size(),3):
    var a=source_indices[triangle]
    var b=source_indices[triangle+1]
    var c=source_indices[triangle+2]
    if max(points[a].y,max(points[b].y,points[c].y))<1.52:continue
    for index in [a,b,c]:
     if not remap.has(index):
      remap[index]=positions.size()
      positions.append(points[index])
      normals.append(arrays[Mesh.ARRAY_NORMAL][index])
      uv.append(arrays[Mesh.ARRAY_TEX_UV][index])
      for joint in range(4):
       var original_index: int=arrays[Mesh.ARRAY_BONES][index*4+joint]
       var mapped: int=target.find_bone(skeleton.get_bone_name(original_index))
       bones.append(max(0,mapped))
       weights.append(arrays[Mesh.ARRAY_WEIGHTS][index*4+joint])
     indices.append(remap[index])
 var colors=PoolColorArray()
 for point in positions:colors.append(Color((point.x+0.65)/1.3,point.y/1.9,(point.z+0.2)/0.7,1))
 out[Mesh.ARRAY_COLOR]=colors
 out[Mesh.ARRAY_VERTEX]=positions
 out[Mesh.ARRAY_NORMAL]=normals
 out[Mesh.ARRAY_TEX_UV]=uv
 var regions=PoolVector2Array()
 regions.resize(positions.size())
 for i in range(regions.size()):regions[i]=Vector2(1,0)
 out[Mesh.ARRAY_TEX_UV2]=regions
 out[Mesh.ARRAY_BONES]=bones
 out[Mesh.ARRAY_WEIGHTS]=weights
 out[Mesh.ARRAY_INDEX]=indices
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,out,[],0)
 if is_instance_valid(scene):scene.free()
 CACHE[key]=mesh
 return mesh
static func hair_mesh(style: int,source: ArrayMesh) -> ArrayMesh:
 var key="hair%d"%style
 if CACHE.has(key):return CACHE[key]
 var arrays=source.surface_get_arrays(0)
 var vertices: PoolVector3Array=arrays[Mesh.ARRAY_VERTEX]
 var normals: PoolVector3Array=arrays[Mesh.ARRAY_NORMAL]
 var indices: PoolIntArray=arrays[Mesh.ARRAY_INDEX]
 var tool=SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for triangle in range(0,indices.size(),3):
  if max(vertices[indices[triangle]].y,max(vertices[indices[triangle+1]].y,vertices[indices[triangle+2]].y))<1.67:continue
  for index in [indices[triangle],indices[triangle+1],indices[triangle+2]]:
   var point: Vector3=vertices[index]
   var normal: Vector3=normals[index]
   var lift: float=(0.003 if style==0 else (0.009 if style==1 else 0.018))*clamp((point.y-1.73)/0.055,0.0,1.0)
   point+=normal*0.007
   point.y+=lift
   if style==2:point.x+=lift*0.45
   tool.add_normal(normal.normalized() if normal.length()>0.01 else Vector3.UP)
   tool.add_vertex(point)
 tool.index()
 CACHE[key]=tool.commit()
 return CACHE[key]

static func weld_body(arrays: Array) -> Array:
 # Collapse normal/skin splits back to the same decimation cell to close seams.
 var points: PoolVector3Array=arrays[Mesh.ARRAY_VERTEX]
 var normals: PoolVector3Array=arrays[Mesh.ARRAY_NORMAL]
 var bones: PoolIntArray=arrays[Mesh.ARRAY_BONES]
 var weights: PoolRealArray=arrays[Mesh.ARRAY_WEIGHTS]
 var groups={}
 for i in range(points.size()):
  var point: Vector3=points[i]
  var grid: float=0.008 if point.y>1.55 or abs(point.x)>0.43 else 0.022
  var key: Vector3=point.snapped(Vector3.ONE*grid)
  if not groups.has(key):groups[key]=[]
  groups[key].append(i)
 for key in groups:
  var ids: Array=groups[key]
  var normal=Vector3.ZERO
  var center=Vector3.ZERO
  var blend={}
  for index in ids:
   normal+=normals[index]
   center+=points[index]
   for slot in range(4):
    var joint: int=bones[index*4+slot]
    blend[joint]=blend.get(joint,0.0)+weights[index*4+slot]
  center/=ids.size()
  normal=normal.normalized() if normal.length()>0.01 else Vector3.UP
  var joints=[]
  var totals=[]
  var total:=0.0
  for _slot in range(4):
   var best: int=-1
   var amount: float=-1.0
   for joint in blend:
    if blend[joint]>amount:
     best=joint
     amount=blend[joint]
   joints.append(max(0,best))
   totals.append(max(0.0,amount))
   total+=max(0.0,amount)
   blend.erase(best)
  for index in ids:
   points[index]=center
   normals[index]=normal
   for slot in range(4):
    bones[index*4+slot]=joints[slot]
    weights[index*4+slot]=totals[slot]/max(0.001,total)
 arrays[Mesh.ARRAY_VERTEX]=points
 arrays[Mesh.ARRAY_NORMAL]=normals
 arrays[Mesh.ARRAY_BONES]=bones
 arrays[Mesh.ARRAY_WEIGHTS]=weights
 return arrays
