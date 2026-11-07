extends RigidBody
var touch_revision:=0
var touch_team:=0
func _integrate_forces(state):
 for i in range(state.get_contact_count()):
  var body=state.get_contact_collider_object(i)
  if body is KinematicBody and body.get("team")!=null:
   touch_team=body.team
   touch_revision+=1
