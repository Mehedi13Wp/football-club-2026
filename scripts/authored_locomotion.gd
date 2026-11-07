extends Reference
# Lower-body world-space rotation deltas sampled from CC0 authored clips.
const SHARED_CLIPS = {}
var active_bones := []
var clips := {}
var time := 0.0
var state := ""
var sprint_requested := false
var playback_rate := 1.0
var rotations := {}
func _init():
	if SHARED_CLIPS.has("clips"):
		clips = SHARED_CLIPS.clips
		return
	var file := File.new()
	if file.open("res://assets/animations/quaternius/locomotion.json",File.READ)==OK:
		clips = parse_json(file.get_as_text())
		SHARED_CLIPS["clips"] = clips
		file.close()
func apply(skeleton: Skeleton, rest_global: Array, delta: float, speed: float):
	var next := "Idle_Loop" if speed<0.05 else ("Sprint_Loop" if sprint_requested else "Jog_Fwd_Loop")
	if next!=state:
		state=next
		time=0
	if not clips.has(state):
		return
	var clip: Dictionary=clips[state]
	time=fmod(time+delta*playback_rate,float(clip.duration))
	var phase: float=time/float(clip.duration)*clip.frames.size()
	var index: int=int(phase)%clip.frames.size()
	var next_index: int=(index+1)%clip.frames.size()
	var frame: Dictionary=clip.frames[index]
	var following: Dictionary=clip.frames[next_index]
	if active_bones.empty():
		for bone_name in frame.keys():
			var bone: int=skeleton.find_bone(bone_name)
			while bone>=0:
				if not active_bones.has(bone):active_bones.append(bone)
				bone=skeleton.get_bone_parent(bone)
		active_bones.sort()
	var world := {}
	for i in active_bones:
		var rest: Transform=skeleton.get_bone_rest(i)
		var parent:=skeleton.get_bone_parent(i)
		var parent_basis: Basis=world[parent] if parent>=0 else Basis.IDENTITY
		var pose: Transform=skeleton.get_bone_pose(i)
		var name:=skeleton.get_bone_name(i)
		if frame.has(name):
			var a: Array=frame[name]
			var b: Array=following[name]
			var q:=Quat(a[0],a[1],a[2],a[3]).slerp(Quat(b[0],b[1],b[2],b[3]),phase-floor(phase))
			var previous: Quat=rotations.get(name,q)
			q=previous.slerp(q,1.0-exp(-delta*14.0))
			rotations[name]=q
			var desired: Basis=Basis(q)*rest_global[i].basis
			pose.basis=rest.basis.inverse()*parent_basis.inverse()*desired
			skeleton.set_bone_pose(i,pose)
		world[i]=parent_basis*rest.basis*pose.basis
