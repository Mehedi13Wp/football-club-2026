extends SceneTree
func _init():
 var failed:=false
 for name in ["kickoff","shot_red","goal_red","win_red"]:
  var clip=load("res://assets/audio/commentary/%s.wav" % name)
  print("VOICE ",name," rate=",clip.mix_rate," seconds=",clip.get_length())
  if clip.mix_rate!=16000 or clip.get_length()<1:failed=true
 var audio=load("res://scripts/match_audio.gd").new()
 if audio.lines.kickoff.find("Black")<0 or not audio.lines.shot_red.begins_with("Black") or not audio.lines.win_red.begins_with("Black"):failed=true
 audio.free()
 if failed:
  printerr("FAIL: updated Black commentary not imported")
  quit(1)
 else:
  print("COMMENTARY_BUILD_PASS")
  quit()
