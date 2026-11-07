extends "res://scripts/authored_locomotion.gd"
# Review only: preserves the match's production animation until approval.
var actual_speed:=0.0
var phase:=0.0
var hip_drop:=0.0
var travel_direction:=Vector3(0,0,1)
var ready_weight:=0.0
func apply(skeleton: Skeleton,rest_global: Array,delta: float,movement: float):
 playback_rate=clamp(actual_speed/(6.4 if sprint_requested else 4.4),0.35,1.15)
 .apply(skeleton,rest_global,delta,movement)
 if clips.has(state):phase=time/float(clips[state].duration)
