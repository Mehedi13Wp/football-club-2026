extends SceneTree
var failures:=0
func check(ok: bool,title: String):
 if not ok:
  failures+=1
  printerr("FAIL: "+title)
func _init():call_deferred("checks")
func checks():
 var world=Spatial.new()
 get_root().add_child(world)
 var camera=Camera.new()
 world.add_child(camera)
 camera.current=true
 camera.translation=Vector3(0,2,5)
 var player=load("res://scripts/player_visual.gd").new()
 world.add_child(player)
 player.setup(Color(0.12,0.5,1),10)
 player.locomotion=load("res://scripts/football_gait.gd").new()
 player.detail_clock=0
 player.animate(0.1,Vector3.ZERO)
 check(player.face_detail.visible,"close camera uses detailed face")
 camera.translation=Vector3(0,20,20)
 player.detail_clock=0
 player.animate(0.1,Vector3.ZERO)
 check(not player.face_detail.visible,"match camera avoids detailed face draw cost")
 var body=player.skeleton.get_node("base_male_body")
 var arrays=body.mesh.surface_get_arrays(0)
 var weights: PoolRealArray=arrays[Mesh.ARRAY_WEIGHTS]
 var bones: PoolIntArray=arrays[Mesh.ARRAY_BONES]
 for i in range(0,weights.size(),4):
  var total:=0.0
  for slot in range(4):
   total+=weights[i+slot]
   if bones[i+slot]<0 or bones[i+slot]>=player.skeleton.get_bone_count():
    check(false,"welded mesh has valid bone indices")
    quit(1)
    return
  if abs(total-1.0)>0.01:
   check(false,"welded skin weights remain normalized")
   quit(1)
   return
 check(arrays[Mesh.ARRAY_COLOR].size()==arrays[Mesh.ARRAY_VERTEX].size(),"kit details have stable rest-coordinate attributes")
 check(body.material_override.get_shader_param("number_atlas")!=null,"real font numbers supplied")
 var fallback=load("res://scripts/player_art.gd").head_mesh(player.skeleton,"res://assets/players/optional-missing.glb")
 check(fallback!=null and fallback.get_surface_count()>0,"missing optional face resource falls back to mobile head")
 var second=load("res://scripts/player_visual.gd").new()
 world.add_child(second)
 second.setup(Color(0.12,0.7,0.4),7)
 check(player.face_detail.mesh==second.face_detail.mesh,"face geometry shared across players")
 check(body.mesh==second.skeleton.get_node("base_male_body").mesh,"mobile body geometry shared")
 print("PLAYER_ART_COUNTS body=",arrays[Mesh.ARRAY_INDEX].size()/3," close_head=",player.face_detail.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3)
 world.free()
 if failures==0:print("PLAYER_ART_PASS")
 quit(failures)