extends "res://tests/boots_preview_visual.gd"
# Approval-only variant; no production scene uses this script.
func animate(delta: float, direction: Vector3):
 .animate(delta,direction)
 var cycle:=phase
 if locomotion!=null and locomotion.clips.has(locomotion.state):
  cycle=locomotion.time/float(locomotion.clips[locomotion.state].duration)*TAU
 var stride:=sin(cycle)*min(1.0,direction.length())
 # Relax shoulders, bend elbows, counter-swing arms and use a small torso lean.
 _pose("upperarm01.L",Vector3(stride*0.42,0,-0.68))
 _pose("upperarm01.R",Vector3(-stride*0.42,0,0.68))
 _pose("lowerarm01.L",Vector3(-0.72+stride*0.12,0,0))
 _pose("lowerarm01.R",Vector3(-0.72-stride*0.12,0,0))
 _pose("spine02",Vector3(-0.09*direction.length(),stride*0.035,0))
