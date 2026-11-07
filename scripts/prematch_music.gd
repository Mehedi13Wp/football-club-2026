extends Node
# Selected CC0 excerpt: Energetic Electro Tune by TinyWorlds. Missing music stays silent.
const TRACK_PATH:="res://assets/audio/music/prematch.ogg"
const CLIP_DURATION:=12.0
const FADE_IN:=0.4
const LEVEL_DB:=-12.0
var player: AudioStreamPlayer
var active:=false
var elapsed:=0.0
var muted:=false
var suspended:=false
var started:=false
func _ready():
 player=AudioStreamPlayer.new()
 add_child(player)
 
func available() -> bool:
 return ResourceLoader.exists(TRACK_PATH)
func start_once(stream: AudioStream=null) -> bool:
 if started:return false
 if stream==null:
  if not available():return false
  stream=load(TRACK_PATH)
 if stream==null:return false
 # Repeat the selected excerpt while the user is in the pregame menu.
 if stream is AudioStreamOGGVorbis or stream is AudioStreamMP3:
  stream=stream.duplicate()
  stream.loop=true
 started=true
 elapsed=0.0
 active=true
 player.stream=stream
 player.volume_db=-80
 player.stream_paused=suspended
 player.play()
 player.stream_paused=suspended
 return true
func _process(delta):
 if not active or suspended:return
 elapsed+=delta
 var gain: float=min(1.0,elapsed/FADE_IN)
 player.volume_db=-80.0 if muted else LEVEL_DB+linear2db(max(0.0001,gain))
func set_muted(value: bool):
 muted=value
 if is_instance_valid(player):
  if muted:player.volume_db=-80
func set_suspended(value: bool):
 suspended=value
 if is_instance_valid(player):player.stream_paused=value
func stop():
 active=false
 if is_instance_valid(player):player.stop()
func _exit_tree():stop()