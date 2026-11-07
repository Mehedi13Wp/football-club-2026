extends SceneTree
var preview
var failures := 0
var captures := 0
func check(value: bool, title: String):
 if not value:
  failures += 1
  printerr("FAIL: "+title)
func _init():
 get_root().size = Vector2(1280,720)
 call_deferred("run_checks")
func rest_matches(a: Transform, b: Transform) -> bool:
 return a.origin.distance_to(b.origin)<0.00001 and a.basis.x.distance_to(b.basis.x)<0.00001 and a.basis.y.distance_to(b.basis.y)<0.00001 and a.basis.z.distance_to(b.basis.z)<0.00001
func framing_ok() -> bool:
 var skeleton = preview.visual.skeleton
 var points := []
 for bone in ["head","foot.L","foot.R","wrist.L","wrist.R"]:
  var point: Vector3 = skeleton.to_global(skeleton.get_bone_global_pose(skeleton.find_bone(bone)).origin)
  points.append(point)
  if bone == "head":points.append(point+Vector3.UP*0.25)
  if bone.begins_with("foot"):
   points.append(point+Vector3.DOWN*0.14)
   points.append(point+preview.camera.global_transform.basis.x*0.18)
   points.append(point-preview.camera.global_transform.basis.x*0.18)
 for point in points:
  if preview.camera.is_position_behind(point):return false
  if not Rect2(310,115,715,475).has_point(preview.camera.unproject_position(point)):return false
 return true
func save_frame(view: String, motion: String):
 for i in range(3):yield(self,"idle_frame")
 var picture = get_root().get_texture().get_data()
 picture.flip_y()
 check(picture.get_width()==1280 and picture.get_height()==720,"native preview frame exists")
 check(picture.save_png("res://Logs/player-preview-"+view+"-"+motion+".png")==OK,"preview capture saved")
 captures += 1
func run_checks():
 preview = load("res://scenes/PlayerPreview.tscn").instance()
 get_root().add_child(preview)
 preview.set_process(false)
 var visual = preview.visual
 var skeleton = visual.skeleton
 var source = load("res://assets/players/adult/athlete-mobile.glb").instance()
 var original = source.get_node("base_male_bodyrig/Skeleton")
 check(skeleton.get_bone_count()==163,"existing 163-bone rig retained")
 for i in range(original.get_bone_count()):
  check(skeleton.get_bone_name(i)==original.get_bone_name(i),"bone names unchanged")
  check(skeleton.get_bone_parent(i)==original.get_bone_parent(i),"bone hierarchy unchanged")
  check(rest_matches(skeleton.get_bone_rest(i),original.get_bone_rest(i)),"bone rest transforms unchanged")
 source.free()
 check(visual.scale.distance_to(Vector3.ONE*preview.MATCH_SCALE)<0.00001,"uniform approved proportions")
 var boots := 0
 for child in skeleton.get_children():
  if child is BoneAttachment and child.bone_name in ["foot.L","foot.R"] and child.get_child_count()>0:boots+=1
 check(boots==2,"both existing boots attached")
 var material = skeleton.get_node("base_male_body").material_override
 check(material.shader.resource_path=="res://assets/players/athlete_kit.shader","existing jersey shader reused")
 check(material.get_shader_param("shirt_number")==10.0,"existing jersey number present")
 check(preview.placeholder_label.text.find("PROCEDURAL PLACEHOLDER")>=0,"placeholder label always explicit")
 var stack := [preview]
 while not stack.empty():
  var node: Node = stack.pop_back()
  check(not node is PhysicsBody,"preview introduces no actor or ball physics")
  for child in node.get_children():stack.append(child)
 for motion in ["idle","jog","sprint","turn"]:
  preview.motion_buttons[motion].emit_signal("pressed")
  check(preview.current_motion==motion,"real motion button selects "+motion)
  var phase: float = visual.locomotion.phase
  var foot: Vector3 = skeleton.get_bone_global_pose(skeleton.find_bone("foot.L")).origin
  for i in range(36):preview.step_preview(1.0/60.0)
  var speed: float = 0.0 if motion=="idle" else (6.4 if motion=="sprint" else 4.4)
  check(is_equal_approx(visual.locomotion.actual_speed,speed),"existing gait speed "+motion)
  check(visual.locomotion.state==("idle" if motion=="idle" else ("sprint" if motion=="sprint" else "jog")),"existing motion state "+motion)
  if motion!="idle":
   check(abs(visual.locomotion.phase-phase)>0.001,"gait advances "+motion)
   check(skeleton.get_bone_global_pose(skeleton.find_bone("foot.L")).origin.distance_to(foot)>0.01,"leg pose changes "+motion)
  if motion=="turn":check(abs(visual.rotation.y)>0.2,"existing facing method turns player")
  check(visual.translation.distance_to(Vector3(0,preview.MATCH_SCALE,0))<0.00001,"preview remains in place")
  for view in ["front","side","back"]:
   preview.view_buttons[view].emit_signal("pressed")
   check(preview.current_view==view,"real camera button selects "+view)
   check(framing_ok(),"full body/boots framed outside controls: "+view+" "+motion)
   yield(save_frame(view,motion),"completed")
 preview.pause_button.emit_signal("pressed")
 var elapsed: float = preview.elapsed
 var yaw: float = visual.rotation.y
 var paused_phase: float = visual.locomotion.phase
 preview.step_preview(0.5)
 check(preview.elapsed==elapsed and visual.rotation.y==yaw and visual.locomotion.phase==paused_phase,"pause freezes pose/time")
 preview.view_buttons.front.emit_signal("pressed")
 check(preview.paused and preview.current_view=="front","camera changes work while paused")
 preview.pause_button.emit_signal("pressed")
 preview.step_preview(0.1)
 check(preview.elapsed>elapsed,"resume advances preview")
 check(not preview.set_motion("invalid") and not preview.set_view("invalid"),"unknown selections safely ignored")
 check(captures==12,"all three views and four modes rendered")
 print("PLAYER_PREVIEW_RENDERED frames=",captures," bones=",skeleton.get_bone_count())
 preview.free()
 if failures==0:print("PLAYER_PREVIEW_PASS")
 quit(failures)
